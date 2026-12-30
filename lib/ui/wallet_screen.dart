import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/wallet.dart';
import '../l10n/app_localizations.dart';
import '../state/providers.dart';
import 'collection_screen.dart';
import 'common.dart';
import 'erp_shell.dart';
import 'features.dart';
import 'fund_requests_screen.dart';
import 'theme.dart';

/// STF-13: the home box. Asked again on pull-to-refresh and after a visit to
/// a money screen; the ERP owns every number.
final walletSummaryProvider = FutureProvider.autoDispose<WalletSummary>(
  (ref) => ref.watch(apiProvider).walletSummary(),
  retry: (_, _) => null,
);

String walletLabel(AppLocalizations l, Wallet wallet) =>
    !wallet.isReseller && (wallet.balance ?? 0) < 0
    ? l.walletOfficeOwes
    : l.walletBalance;

String walletAmount(Wallet wallet) =>
    wallet.isReseller ? taka(wallet.balance) : taka(wallet.balance?.abs());

/// The money lines under the greeting: my wallet, and the staff total for
/// whoever may see everyone's.
class WalletBox extends ConsumerWidget {
  const WalletBox({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    // Loading or failed: the greeting stands alone rather than show a guess.
    final summary = ref.watch(walletSummaryProvider).value;
    final mine = summary?.mine;
    if (summary == null || (mine == null && !summary.seesAll)) {
      return const SizedBox.shrink();
    }
    Future<void> open(Widget screen) async {
      await Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => screen));
      if (context.mounted) ref.invalidate(walletSummaryProvider);
    }

    return Panel(
      children: [
        if (mine != null)
          _BoxLine(
            key: const ValueKey('wallet-mine'),
            label: (mine.balance ?? 0) < 0 && !mine.isReseller
                ? l.walletOfficeOwes
                : l.walletMine,
            amount: walletAmount(mine),
            big: true,
            onTap: () => open(WalletScreen(userId: mine.userId, own: true)),
          ),
        if (summary.seesAll)
          _BoxLine(
            key: const ValueKey('wallet-all'),
            label: l.walletStaffTotal,
            amount: taka(summary.staffTotal),
            big: mine == null,
            onTap: () => open(const WalletListScreen()),
          ),
      ],
    );
  }
}

class _BoxLine extends StatelessWidget {
  const _BoxLine({
    super.key,
    required this.label,
    required this.amount,
    required this.big,
    required this.onTap,
  });

  final String label;
  final String amount;
  final bool big;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return PanelTile(
      title: label,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            amount,
            style: (big ? text.titleLarge : text.titleMedium)?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const Icon(Icons.chevron_right, color: ErpColors.slate400),
        ],
      ),
      onTap: onTap,
    );
  }
}

/// One wallet: what is in it, and its latest lines.
class WalletScreen extends ConsumerStatefulWidget {
  const WalletScreen({super.key, required this.userId, this.own = false});

  final int userId;
  final bool own;

  @override
  ConsumerState<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends ConsumerState<WalletScreen> {
  WalletStatement? _data;
  Object? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    if (!mounted) return;
    final lang = Localizations.localeOf(context).languageCode;
    try {
      final data = await ref
          .read(apiProvider)
          .wallet(widget.userId, lang: lang);
      if (!mounted) return;
      setState(() {
        _data = data;
        _error = null;
      });
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  Future<void> _open(Widget screen) async {
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => screen));
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final data = _data;
    final user = ref.watch(authProvider.select((a) => a.user));
    bool may(String screen) =>
        widget.own &&
        user != null &&
        featuresFor(user).any((f) => f.screen == screen);
    final wallet = data?.wallet;
    final body = RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        key: const ValueKey('wallet'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          if (_error != null)
            MessageBanner(
              errorText(l, _error!, l.errGeneric),
              tone: BannerTone.error,
            ),
          if (data == null && _error == null)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            ),
          if (data != null && wallet != null) ...[
            AmountHero(
              label: walletLabel(l, wallet),
              value: walletAmount(wallet),
              stats: wallet.isReseller
                  ? const []
                  : [
                      (l.walletCash, taka(wallet.cash)),
                      (l.walletFund, taka(wallet.fund)),
                    ],
            ),
            if (may('collection') || may('fund_requests'))
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Row(
                  children: [
                    if (may('collection'))
                      Expanded(
                        child: FilledButton(
                          key: const ValueKey('wallet-handover'),
                          onPressed: () => _open(const CollectionScreen()),
                          child: Text(l.collectionHandover),
                        ),
                      ),
                    if (may('collection') && may('fund_requests'))
                      const SizedBox(width: 8),
                    if (may('fund_requests'))
                      Expanded(
                        child: OutlinedButton(
                          key: const ValueKey('wallet-fund'),
                          onPressed: () => _open(const FundRequestsScreen()),
                          child: Text(l.walletFundButton),
                        ),
                      ),
                  ],
                ),
              ),
            SectionLabel(l.walletLines),
            if (data.lines.isEmpty) MessageBanner(l.walletNoLines),
            if (data.lines.isNotEmpty)
              Panel(
                children: [for (final line in data.lines) _LineRow(line: line)],
              ),
          ],
        ],
      ),
    );
    // The own wallet is a menu page; someone else's is a page under the list.
    return widget.own
        ? ErpScaffold(pageId: 'wallet', title: l.walletMine, body: body)
        : Scaffold(
            appBar: AppBar(title: Text(wallet?.name ?? l.featureWallet)),
            body: body,
          );
  }
}

class _LineRow extends StatelessWidget {
  const _LineRow({required this.line});
  final WalletLine line;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final amount = line.amount ?? 0;
    final date = line.date?.split('-').reversed.join('-');
    return PanelTile(
      title: line.title ?? '—',
      subtitle: [
        date,
        if (line.reference != '—') line.reference,
      ].whereType<String>().join(' · '),
      trailing: Text(
        '${amount > 0 ? '+' : ''}${taka(amount)}',
        style: theme.textTheme.titleMedium?.copyWith(
          color: amount < 0
              ? theme.colorScheme.error
              : theme.colorScheme.primary,
        ),
      ),
    );
  }
}

/// Everyone's wallet (wallets.view), most money first.
class WalletListScreen extends ConsumerStatefulWidget {
  const WalletListScreen({super.key});

  @override
  ConsumerState<WalletListScreen> createState() => _WalletListScreenState();
}

class _WalletListScreenState extends ConsumerState<WalletListScreen> {
  final _search = TextEditingController();
  List<Wallet>? _wallets;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final wallets = await ref.read(apiProvider).wallets(_search.text.trim());
      if (!mounted) return;
      setState(() {
        _wallets = wallets;
        _error = null;
      });
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final wallets = _wallets;
    return ErpScaffold(
      pageId: 'wallet',
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          key: const ValueKey('wallets'),
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            const PageHead('wallet'),
            TextField(
              key: const ValueKey('wallet-search'),
              controller: _search,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                labelText: l.walletSearch,
                prefixIcon: const Icon(Icons.search),
              ),
              onSubmitted: (_) => _load(),
            ),
            const SizedBox(height: 12),
            if (_error != null)
              MessageBanner(
                errorText(l, _error!, l.errGeneric),
                tone: BannerTone.error,
              )
            else if (wallets == null)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (wallets.isEmpty)
              MessageBanner(l.walletNone),
            if (wallets != null && wallets.isNotEmpty)
              Panel(
                children: [
                  for (final w in wallets)
                    PanelTile(
                      key: ValueKey('wallet-${w.userId}'),
                      title: w.name ?? '—',
                      subtitle: w.isReseller
                          ? w.roles
                          : '${l.walletCash} ${taka(w.cash)} · '
                                '${l.walletFund} ${taka(w.fund)}',
                      trailing: Text(
                        taka(w.balance),
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: (w.balance ?? 0) < 0
                              ? theme.colorScheme.error
                              : null,
                        ),
                      ),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => WalletScreen(userId: w.userId),
                        ),
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
