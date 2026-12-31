import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/models.dart';
import '../l10n/app_localizations.dart';
import '../state/providers.dart';
import 'approvals_screen.dart';
import 'assign_screen.dart';
import 'chat_screen.dart';
import 'clients_screen.dart';
import 'collection_screen.dart';
import 'due_list_screen.dart';
import 'duty_screen.dart';
import 'erp_shell.dart';
import 'fiber_map_screen.dart';
import 'fund_requests_screen.dart';
import 'home_screen.dart';
import 'offers_screen.dart';
import 'olt_screens.dart';
import 'stock_screen.dart';
import 'staff_map_screen.dart';
import 'theme.dart';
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
    this.help,
  });

  /// Names the page in the menu and header, also when the ERP has no
  /// screen key for it.
  String get id => screen ?? permission;

  /// One line under the page title (the ERP's `page_help`).
  final String Function(AppLocalizations)? help;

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

/// Every page of the app, with the ERP menu's names and sections.
final features = <Feature>[
  Feature(
    'dashboard.view',
    Icons.dashboard_outlined,
    (l) => l.featureDashboard,
    screen: 'dashboard',
    open: _openHome,
    section: ErpSection.overview,
    help: (l) => l.dashboardHelp,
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
    help: (l) => l.helpCollection,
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
    help: (l) => l.helpApprovals,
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
    help: (l) => l.helpFund,
  ),
  // STF-13: the web Wallets page's permissions.
  Feature(
    'wallets.view',
    Icons.account_balance_wallet_outlined,
    (l) => l.navWallets,
    screen: 'wallet',
    also: const ['fund.view', 'collection.collect', 'collection.view'],
    open: _openWallets,
    section: ErpSection.accounts,
    help: (l) => l.helpWallets,
  ),
  Feature(
    'tickets.view',
    Icons.build_outlined,
    (l) => l.featureTickets,
    screen: 'tickets',
    also: const ['tickets.manage'],
    open: _openTickets,
    section: ErpSection.tickets,
    help: (l) => l.helpTickets,
  ),
  Feature(
    'clients.view',
    Icons.people_outline,
    (l) => l.featureClients,
    screen: 'clients',
    open: _openClients,
    section: ErpSection.customers,
    help: (l) => l.helpClients,
  ),
  Feature(
    'support_chat.manage',
    Icons.forum_outlined,
    (l) => l.featureChat,
    screen: 'support_chat',
    open: _openChat,
    section: ErpSection.tickets,
    help: (l) => l.helpChat,
  ),
  Feature(
    'hr.self',
    Icons.event_available_outlined,
    (l) => l.featureHr,
    screen: 'hr',
    open: _openHr,
    section: ErpSection.hr,
    help: (l) => l.helpHr,
  ),
  Feature(
    'staff_app.use',
    Icons.my_location_outlined,
    (l) => l.featureDuty,
    screen: 'duty',
    open: _openDuty,
    section: ErpSection.hr,
    help: (l) => l.helpDuty,
  ),
  Feature(
    'tickets.update',
    Icons.notifications_active_outlined,
    (l) => l.featureOffers,
    screen: 'offers',
    also: const ['tickets.manage'],
    open: _openOffers,
    section: ErpSection.tickets,
    help: (l) => l.helpOffers,
  ),
  Feature(
    'billing.due_list',
    Icons.receipt_long_outlined,
    (l) => l.featureDueList,
    screen: 'due_list',
    also: const ['billing.view', 'billing.collect'],
    open: _openDueList,
    section: ErpSection.billing,
    help: (l) => l.helpDue,
  ),
  Feature(
    'inventory.sell',
    Icons.point_of_sale_outlined,
    (l) => l.featureSales,
    screen: 'sales',
    also: const ['inventory.manage'],
    open: _openSales,
    section: ErpSection.inventory,
    help: (l) => l.helpSales,
  ),
  // OLT, read-only (ERP `olt` screen).
  Feature(
    'olt.view',
    Icons.router_outlined,
    (l) => l.featureOlt,
    screen: 'olt',
    also: const ['olt.manage', 'olt.create_own'],
    open: _openOlt,
    section: ErpSection.oltFiber,
    help: (l) => l.oltHelp,
  ),
  // Fiber & GIS map, read-only (ERP `fiber` screen).
  Feature(
    'fiber.view',
    Icons.cable_outlined,
    (l) => l.featureFiber,
    screen: 'fiber',
    also: const ['fiber.manage'],
    open: _openFiber,
    section: ErpSection.oltFiber,
    help: (l) => l.fiberHelp,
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
    help: (l) => l.stockHelp,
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
    help: (l) => l.helpResellerWallet,
  ),
  Feature(
    'clients.recharge',
    Icons.timer_outlined,
    (l) => l.featureExpiring,
    screen: 'expiring',
    roles: const ['reseller'],
    open: _openExpiring,
    section: ErpSection.resellers,
    help: (l) => l.helpExpiring,
  ),
  // Web Staff map (staff.location.view; owner: super admin + manager).
  Feature(
    'staff.location.view',
    Icons.map_outlined,
    (l) => l.featureStaffMap,
    screen: 'staff_map',
    open: _openStaffMap,
    section: ErpSection.hr,
    help: (l) => l.helpStaffMap,
  ),
  Feature(
    'tickets.assign',
    Icons.person_pin_outlined,
    (l) => l.featureAssign,
    also: const ['tickets.manage'],
    open: _openAssign,
    section: ErpSection.tickets,
    help: (l) => l.helpAssign,
  ),
];

Widget _openWallets(BuildContext context) => Consumer(
  builder: (context, ref, _) {
    final user = ref.watch(authProvider.select((a) => a.user));
    return user == null || user.can('wallets.view')
        ? const WalletListScreen()
        : WalletScreen(userId: user.id, own: true);
  },
);

Widget _openDuty(BuildContext context) => const DutyScreen();

Widget _openStaffMap(BuildContext context) => const StaffMapScreen();

/// Never pushed: the menu goes back to the first page instead.
Widget _openHome(BuildContext context) =>
    const ErpScaffold(pageId: homePageId, body: HomeScreen());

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

Feature? featureById(String id) {
  for (final f in features) {
    if (f.id == id) return f;
  }
  return null;
}

/// The ERP menu's section names.
String sectionLabel(AppLocalizations l, ErpSection section) =>
    switch (section) {
      ErpSection.overview => l.secOverview,
      ErpSection.approvals => l.secApprovals,
      ErpSection.customers => l.secCustomers,
      ErpSection.billing => l.secBilling,
      ErpSection.resellers => l.secResellers,
      ErpSection.accounts => l.secAccounts,
      ErpSection.hr => l.secHr,
      ErpSection.tickets => l.secTickets,
      ErpSection.network => l.secNetwork,
      ErpSection.oltFiber => l.secOltFiber,
      ErpSection.sms => l.secSms,
      ErpSection.inventory => l.secInventory,
      ErpSection.system => l.secSystem,
    };
