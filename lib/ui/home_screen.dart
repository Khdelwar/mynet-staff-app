import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import '../api/models.dart';
import '../l10n/app_localizations.dart';
import '../nav/targets.dart';
import '../state/providers.dart';
import 'chat_screen.dart';
import 'common.dart';
import 'dashboard_view.dart';
import 'erp_shell.dart';
import 'features.dart';
import 'fund_requests_screen.dart';
import 'offers_screen.dart';
import 'theme.dart';
import 'ticket_detail_screen.dart';
import 'wallet_screen.dart';

/// The first page: the ERP dashboard for whoever may see it, and for the
/// rest the greeting, their wallet and their own pages.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final user = ref.watch(authProvider.select((a) => a.user));
    final pages = user == null ? const <Feature>[] : featuresFor(user);
    bool has(String id) => pages.any((f) => f.id == id);
    NavTargets.fund = has('fund_requests')
        ? () => const FundRequestsScreen()
        : null;
    NavTargets.ticket = has('tickets')
        ? (id) => TicketDetailScreen(ticketId: id)
        : null;
    NavTargets.offers = has('offers')
        ? (offerId, _) => OffersScreen(offerId: offerId)
        : null;
    NavTargets.chat = has('support_chat')
        ? (id) => ChatThreadScreen(conversationId: id)
        : null;

    return RefreshIndicator(
      onRefresh: () {
        ref
          ..invalidate(walletSummaryProvider)
          ..invalidate(pendingProvider)
          ..invalidate(dashboardProvider);
        return ref
            .read(authProvider.notifier)
            .refreshProfile()
            .catchError((_) {});
      },
      child: ListView(
        key: const ValueKey('home'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          if (user == null) ...[
            MessageBanner(l.homeLoadFailed, tone: BannerTone.warning),
            FilledButton(
              onPressed: () => ref
                  .read(authProvider.notifier)
                  .refreshProfile()
                  .catchError((_) {}),
              child: Text(l.retry),
            ),
          ] else ...[
            _Greeting(user: user),
            // STF-13: only from an ERP that has the wallet API.
            if (user.screens.contains('wallet')) const WalletBox(),
            if (user.staff == null && !has(homePageId))
              MessageBanner(l.noStaffProfile, tone: BannerTone.info),
            if (pages.isEmpty) MessageBanner(l.noFeatures),
            if (has(homePageId))
              const DashboardPanels()
            else if (pages.isNotEmpty) ...[
              SectionLabel(l.homeShortcuts),
              IconTileGrid(
                children: [
                  for (final f in pages)
                    IconTile(
                      key: ValueKey('tile-${f.id}'),
                      icon: f.icon,
                      label: f.label(l),
                      section: f.section,
                      onTap: () => openPage(context, f),
                    ),
                ],
              ),
            ],
          ],
        ],
      ),
    );
  }
}

/// "Wednesday, 30 December 2026" and "Welcome, NAME", as the web dashboard.
class _Greeting extends StatefulWidget {
  const _Greeting({required this.user});
  final StaffUser user;

  @override
  State<_Greeting> createState() => _GreetingState();
}

class _GreetingState extends State<_Greeting> {
  @override
  void initState() {
    super.initState();
    initializeDateFormatting().then((_) {
      if (mounted) setState(() {});
    });
  }

  /// The web writes the number in English digits in both languages.
  static String _digits(String s) => s.replaceAllMapped(
    RegExp('[০-৯]'),
    (m) => '${m[0]!.codeUnitAt(0) - '০'.codeUnitAt(0)}',
  );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final name = widget.user.staff?.name ?? widget.user.name;
    final lang = Localizations.localeOf(context).languageCode;
    String? today;
    try {
      today = _digits(
        DateFormat('EEEE, d MMMM y', lang).format(DateTime.now()),
      );
    } catch (_) {
      // The month names are still loading: no date for one frame.
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(today ?? '', style: text.bodySmall),
          Text(l.hello(name), style: text.titleLarge?.copyWith(fontSize: 20)),
          if (widget.user.staff?.designation != null)
            Text(
              [
                widget.user.staff!.designation!,
                ?widget.user.staff!.code,
              ].join(' · '),
              style: text.bodySmall?.copyWith(color: ErpColors.slate500),
            ),
        ],
      ),
    );
  }
}
