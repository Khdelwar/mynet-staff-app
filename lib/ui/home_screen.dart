import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/models.dart';
import '../l10n/app_localizations.dart';
import '../nav/targets.dart';
import '../state/providers.dart';
import 'approvals_screen.dart';
import 'assign_screen.dart';
import 'chat_screen.dart';
import 'clients_screen.dart';
import 'collection_screen.dart';
import 'due_list_screen.dart';
import 'common.dart';
import 'duty_screen.dart';
import 'fiber_map_screen.dart';
import 'fund_requests_screen.dart';
import 'offers_screen.dart';
import 'olt_screens.dart';
import 'stock_screen.dart';
import 'staff_map_screen.dart';
import 'theme.dart';
import 'ticket_detail_screen.dart';
import 'tickets_screen.dart';
import 'wallet_screen.dart';
import 'work_screens.dart';

/// One app feature and the ERP permission that opens it (same as the web).
class Feature {
  const Feature(
    this.permission,
    this.icon,
    this.label, {
    this.screen,
    this.also = const [],
    this.roles = const [],
    this.open,
    this.section = ErpSection.overview,
  });

  final String permission;
  final String? screen;
  final List<String> also;

  /// For screens the ERP gives by role, not permission (`role:reseller`
  /// API routes): any of these roles opens it, no permission needed.
  final List<String> roles;
  final IconData icon;
  final String Function(AppLocalizations) label;
  final WidgetBuilder? open;

  /// The ERP menu section this lives under; its tile takes that colour.
  final ErpSection section;

  /// Drawn when `/me` grants the permission. When the ERP also sent a
  /// `screens` list, the feature's screen has to be on it. The permission
  /// lists here match the ERP API routes, so an extra per-user grant that
  /// opens the API also shows the button.
  bool allowed(StaffUser user) {
    final byPermission = roles.isNotEmpty
        ? roles.any(user.roles.contains)
        : user.can(permission) || also.any(user.can);
    if (user.screens.isNotEmpty && screen != null) {
      return user.screens.contains(screen) && byPermission;
    }
    return byPermission;
  }
}

/// Planned in mynet-erp ROADMAP Phase 14. Tickets, duty, and offers.
/// The Clients tile opens the staff client list.
final features = <Feature>[
  Feature(
    'dashboard.view',
    Icons.dashboard_outlined,
    (l) => l.featureDashboard,
    screen: 'dashboard',
    open: _openDashboard,
    section: ErpSection.overview,
  ),
  Feature(
    'collection.collect',
    Icons.payments_outlined,
    (l) => l.featureCollection,
    screen: 'collection',
    // Same list as the ERP's GET /collection/summary.
    also: const [
      'collection.gateway',
      'collection.expense',
      'collection.view',
      'billing.collect',
      'collection.sell',
      'staff.expense.submit',
      'inventory.sell',
      'collection.approve',
    ],
    open: _openCollection,
    section: ErpSection.billing,
  ),
  // Approval-only people (cash / collections / ledger) cannot open the
  // Collection screen, so approvals have their own button.
  Feature(
    'collection.approve',
    Icons.fact_check_outlined,
    (l) => l.featureApprovals,
    screen: 'approvals',
    also: const ['approvals.cash', 'approvals.collections', 'ledger.approve'],
    open: _openApprovals,
    section: ErpSection.approvals,
  ),
  // STF-12: the web Fund request / send page's permissions.
  Feature(
    'fund.transfer',
    Icons.swap_horiz,
    (l) => l.featureFund,
    screen: 'fund_requests',
    also: const ['fund.view', 'ledger.imran.view', 'ledger.milon.view'],
    open: _openFund,
    section: ErpSection.accounts,
  ),
  Feature(
    'tickets.view',
    Icons.build_outlined,
    (l) => l.featureTickets,
    screen: 'tickets',
    also: const ['tickets.manage'],
    open: _openTickets,
    section: ErpSection.tickets,
  ),
  Feature(
    'clients.view',
    Icons.people_outline,
    (l) => l.featureClients,
    screen: 'clients',
    open: _openClients,
    section: ErpSection.customers,
  ),
  Feature(
    'support_chat.manage',
    Icons.forum_outlined,
    (l) => l.featureChat,
    screen: 'support_chat',
    open: _openChat,
    section: ErpSection.sms,
  ),
  Feature(
    'hr.self',
    Icons.event_available_outlined,
    (l) => l.featureHr,
    screen: 'hr',
    open: _openHr,
    section: ErpSection.hr,
  ),
  Feature(
    'staff_app.use',
    Icons.my_location_outlined,
    (l) => l.featureDuty,
    screen: 'duty',
    open: _openDuty,
    section: ErpSection.accounts,
  ),
  Feature(
    'tickets.update',
    Icons.notifications_active_outlined,
    (l) => l.featureOffers,
    screen: 'offers',
    also: const ['tickets.manage'],
    open: _openOffers,
    section: ErpSection.tickets,
  ),
  Feature(
    'billing.due_list',
    Icons.receipt_long_outlined,
    (l) => l.featureDueList,
    screen: 'due_list',
    also: const ['billing.view', 'billing.collect'],
    open: _openDueList,
    section: ErpSection.billing,
  ),
  Feature(
    'inventory.sell',
    Icons.point_of_sale_outlined,
    (l) => l.featureSales,
    screen: 'sales',
    also: const ['inventory.manage'],
    open: _openSales,
    section: ErpSection.inventory,
  ),
  // OLT, read-only (ERP `olt` screen).
  Feature(
    'olt.view',
    Icons.router_outlined,
    (l) => l.featureOlt,
    screen: 'olt',
    also: const ['olt.manage', 'olt.create_own'],
    open: _openOlt,
    section: ErpSection.network,
  ),
  // Fiber & GIS map, read-only (ERP `fiber` screen).
  Feature(
    'fiber.view',
    Icons.cable_outlined,
    (l) => l.featureFiber,
    screen: 'fiber',
    also: const ['fiber.manage'],
    open: _openFiber,
    section: ErpSection.network,
  ),
  // Stock, read-only (ERP `inventory` screen).
  Feature(
    'inventory.use',
    Icons.inventory_2_outlined,
    (l) => l.featureStock,
    screen: 'inventory',
    also: const ['inventory.view', 'inventory.manage'],
    open: _openStock,
    section: ErpSection.inventory,
  ),
  // STF-08: the ERP gives these two to a reseller by role (role:reseller on
  // the API and in `screens`), with or without clients.recharge.
  Feature(
    'clients.recharge',
    Icons.account_balance_wallet_outlined,
    (l) => l.featureWallet,
    screen: 'reseller_wallet',
    roles: const ['reseller'],
    open: _openWallet,
    section: ErpSection.resellers,
  ),
  Feature(
    'clients.recharge',
    Icons.timer_outlined,
    (l) => l.featureExpiring,
    screen: 'expiring',
    roles: const ['reseller'],
    open: _openExpiring,
    section: ErpSection.resellers,
  ),
  // Web Staff map (staff.location.view; owner: super admin + manager).
  Feature(
    'staff.location.view',
    Icons.map_outlined,
    (l) => l.featureStaffMap,
    screen: 'staff_map',
    open: _openStaffMap,
    section: ErpSection.hr,
  ),
  Feature(
    'tickets.assign',
    Icons.person_pin_outlined,
    (l) => l.featureAssign,
    also: const ['tickets.manage'],
    open: _openAssign,
    section: ErpSection.tickets,
  ),
];

Widget _openDuty(BuildContext context) => const DutyScreen();

Widget _openStaffMap(BuildContext context) => const StaffMapScreen();

Widget _openDashboard(BuildContext context) => const DashboardScreen();

Widget _openHr(BuildContext context) => const HrScreen();

Widget _openSales(BuildContext context) => const SalesScreen();

Widget _openOlt(BuildContext context) => const OltListScreen();

Widget _openFiber(BuildContext context) => const FiberMapScreen();
Widget _openStock(BuildContext context) => const StockScreen();

Widget _openWallet(BuildContext context) => const ResellerWalletScreen();

Widget _openExpiring(BuildContext context) => const ExpiringScreen();

Widget _openOffers(BuildContext context) => const OffersScreen();

Widget _openAssign(BuildContext context) => const AssignScreen();

Widget _openTickets(BuildContext context) => const TicketListScreen();

Widget _openClients(BuildContext context) => const ClientListScreen();

Widget _openChat(BuildContext context) => const ChatListScreen();

Widget _openCollection(BuildContext context) => const CollectionScreen();

Widget _openApprovals(BuildContext context) => const ApprovalsScreen();

Widget _openFund(BuildContext context) => const FundRequestsScreen();

Widget _openDueList(BuildContext context) => const DueListScreen();

List<Feature> featuresFor(StaffUser user) => [
  for (final f in features)
    if (f.allowed(user)) f,
];

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final user = ref.watch(authProvider.select((a) => a.user));
    final canTickets =
        user != null &&
        features.any((f) => f.screen == 'tickets' && f.allowed(user));
    final canOffers =
        user != null &&
        features.any((f) => f.screen == 'offers' && f.allowed(user));
    final canChat =
        user != null &&
        features.any((f) => f.screen == 'support_chat' && f.allowed(user));
    final canFund =
        user != null &&
        features.any((f) => f.screen == 'fund_requests' && f.allowed(user));
    NavTargets.fund = canFund ? () => const FundRequestsScreen() : null;
    NavTargets.ticket = canTickets
        ? (id) => TicketDetailScreen(ticketId: id)
        : null;
    NavTargets.offers = canOffers
        ? (offerId, _) => OffersScreen(offerId: offerId)
        : null;
    NavTargets.chat = canChat
        ? (id) => ChatThreadScreen(conversationId: id)
        : null;

    return RefreshIndicator(
      onRefresh: () {
        ref.invalidate(walletSummaryProvider);
        return ref
            .read(authProvider.notifier)
            .refreshProfile()
            .catchError((_) {});
      },
      child: ListView(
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
            if (user.staff == null)
              MessageBanner(l.noStaffProfile, tone: BannerTone.info),
            if (featuresFor(user).isEmpty) MessageBanner(l.noFeatures),
            for (final (title, items) in _groups(l, featuresFor(user)))
              if (items.isNotEmpty) ...[
                SectionLabel(title),
                _FeatureGrid(features: items),
              ],
          ],
        ],
      ),
    );
  }
}

/// The buttons in the order of a working day: the field, the money, then
/// the rest. A button nobody listed here still shows, under "office".
List<(String, List<Feature>)> _groups(
  AppLocalizations l,
  List<Feature> features,
) {
  int group(Feature f) => switch (f.section) {
    ErpSection.tickets => 0,
    ErpSection.billing ||
    ErpSection.approvals ||
    ErpSection.resellers => 1,
    ErpSection.accounts => f.screen == 'duty' ? 0 : 1,
    ErpSection.customers || ErpSection.sms => 2,
    ErpSection.network || ErpSection.inventory => 3,
    _ => 4,
  };
  final titles = [
    l.homeField,
    l.homeMoney,
    l.homeCustomers,
    l.homeNetwork,
    l.homeOffice,
  ];
  return [
    for (final (i, title) in titles.indexed)
      (
        title,
        [
          for (final f in features)
            if (group(f) == i) f,
        ],
      ),
  ];
}

class _Greeting extends StatelessWidget {
  const _Greeting({required this.user});
  final StaffUser user;

  @override
  Widget build(BuildContext context) {
    final name = user.staff?.name ?? user.name;
    final job = [
      user.staff?.designation ??
          user.roles.map((r) => r.replaceAll('_', ' ')).join(', '),
      ?user.staff?.code,
    ].where((v) => v.isNotEmpty).join(' · ');
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: brandPanel,
      child: Column(
        children: [
          _person(context, name, job),
          // STF-13: only from an ERP that has the wallet API.
          if (user.screens.contains('wallet')) const WalletBox(),
        ],
      ),
    );
  }

  Widget _person(BuildContext context, String name, String job) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Row(
      children: [
        CircleAvatar(
          radius: 23,
          backgroundColor: Colors.white24,
          child: Text(
            name.isEmpty ? '' : name.characters.first.toUpperCase(),
            style: text.titleLarge?.copyWith(color: Colors.white),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l.hello(name),
                style: text.titleLarge?.copyWith(color: Colors.white),
              ),
              if (job.isNotEmpty)
                Text(
                  job,
                  style: text.bodyMedium?.copyWith(
                    color: ErpColors.accent100,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Four small buttons per row on one card.
class _FeatureGrid extends StatelessWidget {
  const _FeatureGrid({required this.features});
  final List<Feature> features;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 8, 4, 4),
        child: LayoutBuilder(
          builder: (context, box) {
            final perRow = box.maxWidth >= 560 ? 6 : 4;
            return Wrap(
              children: [
                for (final f in features)
                  SizedBox(
                    width: (box.maxWidth / perRow).floorToDouble(),
                    child: _FeatureTile(feature: f),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _FeatureTile extends StatelessWidget {
  const _FeatureTile({required this.feature});
  final Feature feature;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final open = feature.open;
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: open == null
          ? null
          : () => Navigator.of(
              context,
            ).push(MaterialPageRoute<void>(builder: open)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 3),
        child: Column(
          children: [
            IconChip(icon: feature.icon, tone: feature.section.of(context)),
            const SizedBox(height: 6),
            SizedBox(
              // Two lines for every name, so the rows stay level.
              height: 36,
              child: Text(
                feature.label(l),
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurface,
                  height: 1.35,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
