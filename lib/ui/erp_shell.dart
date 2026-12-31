import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/clients.dart';
import '../api/dashboard.dart';
import '../l10n/app_localizations.dart';
import '../state/providers.dart';
import 'account_screen.dart';
import 'client_detail_screen.dart';
import 'common.dart';
import 'erp_web_screen.dart';
import 'features.dart';
import 'support_screens.dart';
import 'theme.dart';

/// The header bell. Null while loading, for a login with nothing to approve
/// and with an ERP that has no such API yet: the bell then has no number.
final pendingProvider = FutureProvider<PendingWork?>((ref) async {
  final signedIn = ref.watch(authProvider.select((a) => a.user != null));
  final lang = ref.watch(localeProvider).languageCode;
  if (!signedIn) return null;
  try {
    return await ref.watch(apiProvider).pending(lang: lang);
  } catch (_) {
    return null;
  }
});

/// Which app page answers which waiting item. Anything else is web-only and
/// shows as a plain line.
String? _pendingPage(String key) => switch (key) {
  'handovers' || 'expenses' => 'approvals',
  'fund_requests' => 'fund_requests',
  _ => null,
};

const homePageId = 'dashboard';

/// Opens a menu page the way the web does: it replaces the page on screen,
/// so Back always returns to the dashboard.
void openPage(BuildContext context, Feature feature) {
  final navigator = Navigator.of(context);
  navigator.popUntil((route) => route.isFirst);
  if (feature.id == homePageId || feature.open == null) return;
  navigator.push(MaterialPageRoute<void>(builder: feature.open!));
}

/// The ERP's page frame: white header with menu, title, quick add, bell,
/// language and profile; the client search under it; the charcoal menu.
class ErpScaffold extends ConsumerWidget {
  const ErpScaffold({
    super.key,
    required this.pageId,
    this.title,
    required this.body,
    this.floatingActionButton,
  });

  /// A [Feature.id]: names the page and marks it in the menu.
  final String pageId;
  final String? title;
  final Widget body;
  final Widget? floatingActionButton;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final user = ref.watch(authProvider.select((a) => a.user));
    final search = user?.can('clients.view') ?? false;
    final page = featureById(pageId);
    final named = page != null && user != null && page.allowed(user);
    if (ref.watch(webModeProvider) && Navigator.of(context).canPop()) {
      // The ERP's own page is under this one, with its menu and header.
      return Scaffold(
        appBar: AppBar(title: Text(title ?? page?.label(l) ?? l.tabHome)),
        floatingActionButton: floatingActionButton,
        body: SafeArea(top: false, child: body),
      );
    }
    return Scaffold(
      drawer: ErpDrawer(current: pageId),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        systemOverlayStyle: SystemUiOverlayStyle.dark.copyWith(
          statusBarColor: Colors.transparent,
        ),
        toolbarHeight: 60,
        titleSpacing: 16,
        title: Row(
          children: [
            Builder(
              builder: (context) => _HeaderButton(
                key: const ValueKey('menu'),
                tooltip: l.navOpen,
                onTap: Scaffold.of(context).openDrawer,
                child: const Icon(Icons.menu, size: 20),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title ??
                    (named || pageId != homePageId ? page?.label(l) : null) ??
                    l.tabHome,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontSize: 16),
              ),
            ),
            const SizedBox(width: 6),
            if (user?.can('clients.create') ?? false) ...[
              _HeaderButton(
                key: const ValueKey('quick-add'),
                tooltip: l.supportNewClient,
                filled: true,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<bool>(
                    builder: (_) => const NewClientScreen(),
                  ),
                ),
                child: const Icon(Icons.add, size: 20, color: Colors.white),
              ),
              const SizedBox(width: 6),
            ],
            const _Bell(),
            const SizedBox(width: 6),
            const _LanguageSwitch(),
            const SizedBox(width: 6),
            const _Avatar(),
          ],
        ),
        bottom: search
            ? const PreferredSize(
                preferredSize: Size.fromHeight(53),
                child: _SearchRow(),
              )
            : null,
      ),
      floatingActionButton: floatingActionButton,
      body: SafeArea(top: false, child: body),
    );
  }
}

/// The tinted head of a menu page: section, title and help line, worded as
/// on the web. Sits first in the page and scrolls away with it.
class PageHead extends StatelessWidget {
  const PageHead(this.pageId, {super.key, this.help, this.children = const []});

  final String pageId;
  final String? help;

  /// Counts or buttons that belong to the head.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final f = featureById(pageId);
    if (f == null) return const SizedBox.shrink();
    return PageHero(
      title: f.label(l),
      eyebrow: sectionLabel(l, f.section),
      help: help ?? f.help?.call(l),
      icon: f.icon,
      section: f.section,
      children: children,
    );
  }
}

class _HeaderButton extends StatelessWidget {
  const _HeaderButton({
    super.key,
    required this.tooltip,
    required this.child,
    this.onTap,
    this.filled = false,
  });

  final String tooltip;
  final Widget child;
  final VoidCallback? onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final box = Container(
      width: 36,
      height: 36,
      alignment: Alignment.center,
      child: child,
    );
    return Tooltip(
      message: tooltip,
      child: Material(
        color: filled ? ErpColors.accent700 : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: filled
              ? BorderSide.none
              : const BorderSide(color: ErpColors.slate200),
        ),
        clipBehavior: Clip.antiAlias,
        child: onTap == null ? box : InkWell(onTap: onTap, child: box),
      ),
    );
  }
}

/// A red pill with a count, as on the web's bell and menu.
class CountPill extends StatelessWidget {
  const CountPill(this.count, {super.key});
  final int count;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minWidth: 18),
    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
    decoration: BoxDecoration(
      color: ErpColors.rose600,
      borderRadius: BorderRadius.circular(999),
    ),
    child: Text(
      count > 99 ? '99+' : '$count',
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.labelSmall
          ?.copyWith(color: Colors.white, fontSize: 11, height: 1.4),
    ),
  );
}

class _Bell extends ConsumerWidget {
  const _Bell();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final user = ref.watch(authProvider.select((a) => a.user));
    final work = ref.watch(pendingProvider).value ?? const PendingWork();
    return PopupMenuButton<Feature>(
      key: const ValueKey('bell'),
      tooltip: l.pendingTitle,
      padding: EdgeInsets.zero,
      position: PopupMenuPosition.under,
      constraints: const BoxConstraints(minWidth: 260, maxWidth: 300),
      onOpened: () => ref.invalidate(pendingProvider),
      onSelected: (f) => openPage(context, f),
      itemBuilder: (_) => [
        PopupMenuItem(
          enabled: false,
          height: 36,
          child: Text(l.pendingTitle, style: text.titleSmall),
        ),
        const PopupMenuDivider(height: 1),
        if (work.items.isEmpty)
          PopupMenuItem(
            enabled: false,
            child: Text(l.pendingNone, style: text.bodySmall),
          ),
        for (final item in work.items)
          () {
            final page = _pendingPage(item.key);
            final f = page == null ? null : featureById(page);
            final may = f != null && user != null && f.allowed(user);
            return PopupMenuItem<Feature>(
              key: ValueKey('pending-${item.key}'),
              value: may ? f : null,
              enabled: may,
              child: Row(
                children: [
                  Expanded(child: Text(item.label, style: text.bodyMedium)),
                  const SizedBox(width: 8),
                  CountPill(item.count),
                ],
              ),
            );
          }(),
      ],
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          IgnorePointer(
            child: _HeaderButton(
              tooltip: l.pendingTitle,
              child: const Icon(Icons.notifications_none, size: 20),
            ),
          ),
          if (work.total > 0)
            Positioned(right: -6, top: -6, child: CountPill(work.total)),
        ],
      ),
    );
  }
}

class _LanguageSwitch extends ConsumerWidget {
  const _LanguageSwitch();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final style = Theme.of(context).textTheme.labelMedium;
    final bn = ref.watch(localeProvider).languageCode == 'bn';
    Widget side(String word, bool on) => Container(
      height: 34,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      alignment: Alignment.center,
      color: on ? ErpColors.sidebarBg : Colors.white,
      child: Text(
        word,
        style: style?.copyWith(color: on ? Colors.white : ErpColors.slate600),
      ),
    );
    return Tooltip(
      message: l.language,
      child: Material(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: ErpColors.slate200),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: const ValueKey('language'),
          onTap: ref.read(localeProvider.notifier).toggle,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              side(l.languageShortEn, !bn),
              side(l.languageShortBn, bn),
            ],
          ),
        ),
      ),
    );
  }
}

class _Avatar extends ConsumerWidget {
  const _Avatar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final user = ref.watch(authProvider.select((a) => a.user));
    final name = user?.staff?.name ?? user?.name ?? '';
    return PopupMenuButton<String>(
      key: const ValueKey('profile'),
      tooltip: l.headerProfile,
      padding: EdgeInsets.zero,
      position: PopupMenuPosition.under,
      onSelected: (choice) {
        if (choice == 'logout') {
          confirmLogout(context, ref);
          return;
        }
        Navigator.of(
          context,
        ).push(MaterialPageRoute<void>(builder: (_) => const AccountScreen()));
      },
      itemBuilder: (_) => [
        PopupMenuItem(
          enabled: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: text.titleSmall),
              if (user?.email != null)
                Text(user!.email!, style: text.bodySmall),
            ],
          ),
        ),
        const PopupMenuDivider(height: 1),
        PopupMenuItem(
          key: const ValueKey('open-account'),
          value: 'account',
          child: Text(l.headerProfile, style: text.bodyMedium),
        ),
        PopupMenuItem(
          key: const ValueKey('menu-logout'),
          value: 'logout',
          child: Text(
            l.logout,
            style: text.bodyMedium?.copyWith(color: ErpColors.rose700),
          ),
        ),
      ],
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: ErpColors.slate200),
          color: Colors.white,
        ),
        padding: const EdgeInsets.all(3),
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: ErpColors.sidebarBg,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            name.isEmpty ? '' : name.characters.first.toUpperCase(),
            style: text.labelMedium?.copyWith(color: Colors.white),
          ),
        ),
      ),
    );
  }
}

/// Looks like the web's header search field; a tap opens the search page.
class _SearchRow extends StatelessWidget {
  const _SearchRow();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Container(
      height: 53,
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: ErpColors.slate200)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 7, 16, 7),
      child: Material(
        color: ErpColors.slate50,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
          side: const BorderSide(color: ErpColors.slate300),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: const ValueKey('header-search'),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const ClientFinderScreen()),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                const Icon(Icons.search, size: 18, color: ErpColors.slate500),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l.headerSearch,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: ErpColors.slate500),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The header search: suggestions while typing, an exact ID or PPPoE on
/// Enter opens that client. The ERP decides who may be found.
class ClientFinderScreen extends ConsumerStatefulWidget {
  const ClientFinderScreen({super.key});

  @override
  ConsumerState<ClientFinderScreen> createState() => _ClientFinderState();
}

class _ClientFinderState extends ConsumerState<ClientFinderScreen> {
  final _text = TextEditingController();
  Timer? _typing;
  int _asked = 0;
  bool _busy = false;
  Object? _error;
  ClientSuggestions? _found;

  @override
  void dispose() {
    _typing?.cancel();
    _text.dispose();
    super.dispose();
  }

  void _typed(String text) {
    _typing?.cancel();
    if (text.trim().length < 2) {
      _asked++;
      setState(() {
        _found = null;
        _error = null;
        _busy = false;
      });
      return;
    }
    _typing = Timer(const Duration(milliseconds: 300), _ask);
  }

  Future<ClientSuggestions?> _ask() async {
    final ask = ++_asked;
    setState(() => _busy = true);
    try {
      final found = await ref.read(apiProvider).clientSuggest(_text.text);
      if (!mounted || ask != _asked) return null;
      setState(() {
        _found = found;
        _error = null;
        _busy = false;
      });
      return found;
    } catch (e) {
      if (mounted && ask == _asked) {
        setState(() {
          _error = e;
          _busy = false;
        });
      }
      return null;
    }
  }

  Future<void> _submitted(String text) async {
    _typing?.cancel();
    if (text.trim().length < 2) return;
    final found = await _ask();
    if (found?.exactId != null && mounted) _open(found!.exactId!);
  }

  void _open(int id) => Navigator.of(context).pushReplacement(
    MaterialPageRoute<void>(builder: (_) => ClientDetailScreen(clientId: id)),
  );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final found = _found;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        toolbarHeight: 64,
        title: Padding(
          padding: const EdgeInsets.only(right: 16),
          child: TextField(
            key: const ValueKey('finder-search'),
            controller: _text,
            autofocus: true,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: l.headerSearch,
              prefixIcon: const Icon(Icons.search),
            ),
            onChanged: _typed,
            onSubmitted: _submitted,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (_busy) const LinearProgressIndicator(),
          if (_error != null)
            MessageBanner(
              errorText(l, _error!, l.errGeneric),
              tone: BannerTone.error,
            )
          else if (found == null)
            Text(
              l.headerSearchHint,
              style: Theme.of(context).textTheme.bodySmall,
            )
          else if (found.clients.isEmpty)
            MessageBanner(l.clientsEmpty)
          else
            Panel(
              children: [
                for (final c in found.clients)
                  PanelTile(
                    key: ValueKey('found-${c.id}'),
                    title: c.name ?? c.code ?? '—',
                    subtitle: [
                      c.code,
                      if (c.pppoe != c.code) c.pppoe,
                      c.phone,
                    ].whereType<String>().join(' · '),
                    mono: true,
                    trailing: const Icon(
                      Icons.chevron_right,
                      color: ErpColors.slate400,
                    ),
                    onTap: () => _open(c.id),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

/// The ERP's charcoal menu: company, menu search, one fold per section with
/// only the pages this login may open.
class ErpDrawer extends ConsumerStatefulWidget {
  const ErpDrawer({super.key, required this.current});
  final String current;

  @override
  ConsumerState<ErpDrawer> createState() => _ErpDrawerState();
}

class _ErpDrawerState extends ConsumerState<ErpDrawer> {
  String _query = '';
  late ErpSection? _open = featureById(widget.current)?.section;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final user = ref.watch(authProvider.select((a) => a.user));
    final work = ref.watch(pendingProvider).value ?? const PendingWork();
    final pages = user == null ? const <Feature>[] : featuresFor(user);
    final q = _query.trim().toLowerCase();
    final hits = [
      for (final f in pages)
        if (f.label(l).toLowerCase().contains(q) ||
            sectionLabel(l, f.section).toLowerCase().contains(q))
          f,
    ];
    int waiting(Feature f) => switch (f.id) {
      'approvals' => work.count(const ['handovers', 'expenses']),
      'fund_requests' => work.count(const ['fund_requests']),
      _ => 0,
    };

    Widget page(Feature f, {bool sub = true}) => _NavPage(
      key: ValueKey('nav-${f.id}'),
      feature: f,
      sub: sub,
      current: f.id == widget.current,
      count: waiting(f),
      onTap: () => openPage(context, f),
    );

    List<Widget> section(ErpSection s) {
      final items = [
        for (final f in pages)
          if (f.section == s) f,
      ];
      if (items.isEmpty) return const [];
      if (items.length == 1) return [page(items.single, sub: false)];
      final open = _open == s;
      return [
        _NavRow(
          key: ValueKey('nav-section-${s.name}'),
          icon: s.icon,
          label: sectionLabel(l, s),
          active: open,
          count: open ? 0 : items.fold(0, (n, f) => n + waiting(f)),
          trailing: Icon(
            open ? Icons.expand_more : Icons.chevron_right,
            size: 18,
            color: ErpColors.sidebarMuted,
          ),
          onTap: () => setState(() => _open = open ? null : s),
        ),
        if (open)
          Container(
            margin: const EdgeInsets.fromLTRB(20, 2, 0, 6),
            decoration: const BoxDecoration(
              border: Border(left: BorderSide(color: ErpColors.sidebarBorder)),
            ),
            padding: const EdgeInsets.only(left: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [for (final f in items) page(f)],
            ),
          ),
      ];
    }

    return Drawer(
      width: 272,
      backgroundColor: ErpColors.sidebarBg,
      shape: const RoundedRectangleBorder(),
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 14, 8, 14),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user?.companyName ?? l.appTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: text.titleMedium?.copyWith(
                              color: ErpColors.accent400,
                            ),
                          ),
                          Text(
                            l.navTagline,
                            style: text.bodySmall?.copyWith(
                              color: ErpColors.sidebarMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: l.navClose,
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(
                        Icons.close,
                        color: ErpColors.sidebarText,
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(color: ErpColors.sidebarBorder),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 14, 12, 8),
                child: TextField(
                  key: const ValueKey('nav-search'),
                  style: text.bodyMedium?.copyWith(
                    color: ErpColors.sidebarText,
                  ),
                  decoration: InputDecoration(
                    hintText: l.navSearch,
                    hintStyle: text.bodyMedium?.copyWith(
                      color: ErpColors.sidebarMuted,
                    ),
                    fillColor: ErpColors.sidebarSurface,
                    prefixIcon: const Icon(Icons.search, size: 18),
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    enabledBorder: const OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(6)),
                      borderSide: BorderSide(color: ErpColors.sidebarBorder),
                    ),
                  ),
                  onChanged: (v) => setState(() => _query = v),
                ),
              ),
              Expanded(
                child: ListView(
                  key: const ValueKey('nav'),
                  padding: const EdgeInsets.fromLTRB(10, 0, 10, 16),
                  children: [
                    if (q.isEmpty) ...[
                      // Without the dashboard the first page is still home.
                      if (!pages.any((f) => f.id == homePageId))
                        _NavRow(
                          key: const ValueKey('nav-home'),
                          icon: Icons.home_outlined,
                          label: l.tabHome,
                          active: widget.current == homePageId,
                          onTap: () =>
                              Navigator.of(context)
                                  .popUntil((route) => route.isFirst),
                        ),
                      for (final s in ErpSection.values) ...section(s),
                    ] else if (hits.isEmpty)
                      Padding(
                        padding: const EdgeInsets.all(10),
                        child: Text(
                          l.navSearchNone,
                          style: text.bodyMedium?.copyWith(
                            color: ErpColors.sidebarMuted,
                          ),
                        ),
                      )
                    else
                      for (final f in hits) page(f, sub: false),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavPage extends StatelessWidget {
  const _NavPage({
    super.key,
    required this.feature,
    required this.sub,
    required this.current,
    required this.count,
    required this.onTap,
  });

  final Feature feature;

  /// Inside an open section: a dot instead of the icon.
  final bool sub;
  final bool current;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => _NavRow(
    icon: sub ? null : feature.icon,
    label: feature.label(AppLocalizations.of(context)),
    active: current,
    count: count,
    onTap: onTap,
  );
}

class _NavRow extends StatelessWidget {
  const _NavRow({
    super.key,
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
    this.count = 0,
    this.trailing,
  });

  final IconData? icon;
  final String label;
  final bool active;
  final int count;
  final Widget? trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final sub = icon == null;
    final style = Theme.of(context).textTheme.bodyMedium?.copyWith(
      color: active
          ? Colors.white
          : (sub ? ErpColors.sidebarMuted : ErpColors.sidebarText),
      fontWeight: sub && !active ? FontWeight.w400 : FontWeight.w500,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Material(
        color: active ? ErpColors.sidebarSurface : Colors.transparent,
        borderRadius: BorderRadius.circular(6),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: BoxConstraints(minHeight: sub ? 40 : 44),
            decoration: BoxDecoration(
              border: active && !sub
                  ? const Border(
                      left: BorderSide(color: ErpColors.accent400, width: 2),
                    )
                  : null,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Row(
              children: [
                if (sub)
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: active
                          ? ErpColors.accent400
                          : ErpColors.sidebarMuted,
                    ),
                  )
                else
                  Icon(
                    icon,
                    size: 20,
                    color: active
                        ? ErpColors.accent400
                        : ErpColors.sidebarMuted,
                  ),
                SizedBox(width: sub ? 10 : 12),
                Expanded(child: Text(label, style: style)),
                if (count > 0) CountPill(count),
                ?trailing,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
