// Draws the real screens with made-up data and saves them as pictures.
// Runs only on the claude/ui-shots branch; not part of the app or CI.
import 'dart:convert';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mynet_staff/api/staff_api.dart';
import 'package:mynet_staff/l10n/app_localizations.dart';
import 'package:mynet_staff/state/providers.dart';
import 'package:mynet_staff/state/stores.dart';
import 'package:mynet_staff/ui/app_shell.dart';
import 'package:mynet_staff/ui/approvals_screen.dart';
import 'package:mynet_staff/ui/client_detail_screen.dart';
import 'package:mynet_staff/ui/client_work_screens.dart';
import 'package:mynet_staff/ui/clients_screen.dart';
import 'package:mynet_staff/ui/collection_screen.dart';
import 'package:mynet_staff/ui/due_list_screen.dart';
import 'package:mynet_staff/ui/duty_screen.dart';
import 'package:mynet_staff/ui/fund_requests_screen.dart';
import 'package:mynet_staff/ui/login_screen.dart';
import 'package:mynet_staff/ui/theme.dart';
import 'package:mynet_staff/ui/ticket_detail_screen.dart';
import 'package:mynet_staff/ui/tickets_screen.dart';
import 'package:mynet_staff/ui/wallet_screen.dart';
import 'package:mynet_staff/ui/work_screens.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../test/fake_erp.dart';

const _admin = {
  'id': 1,
  'name': 'Rakib Hasan',
  'email': 'rakib@example.com',
  'is_super_admin': true,
  'roles': ['super_admin'],
  'screens': ['dashboard', 'tickets', 'clients', 'collection', 'approvals', 'fund_requests', 'wallet', 'support_chat', 'olt', 'fiber', 'inventory', 'sales', 'due_list', 'hr', 'duty', 'offers', 'staff_map'],
  'permissions': ['tickets.manage', 'clients.view', 'collection.collect'],
  'staff': {'id': 3, 'name': 'Rakib Hasan', 'designation': 'Technician', 'code': 'S-012'},
};

Map<String, Object?> _t(int id, String s, String name, String st, String pr, {bool late = false}) => {
  'id': id, 'subject': s, 'priority': pr, 'status': st, 'role': 'main', 'overdue': late,
  'client': {'id': id, 'name': name, 'code': 'C-10$id', 'phone': '01700000000'},
};

final _tickets = [
  _t(41, 'ইন্টারনেট নেই', 'করিম উদ্দিন', 'assigned', 'urgent', late: true),
  _t(42, 'স্পিড কম', 'সালমা বেগম', 'in_progress', 'high'),
  _t(43, 'নতুন সংযোগ', 'জামাল হোসেন', 'assigned', 'medium'),
  _t(44, 'রাউটার বদলাতে হবে', 'নাসির স্টোর', 'open', 'low'),
];

Map<String, Object?> _c(int id, String n, String st, num due) => {
  'id': id, 'code': 'C-10$id', 'name': n, 'phone': '01700000000', 'address': 'কলারোয়া বাজার',
  'status': st, 'display_status': st, 'package': {'name': '20 Mbps', 'price': 600},
  'expiry_date': '2027-01-15', 'due': due, 'advance': 0, 'balance': -due,
  'seen_online': st == 'active', 'pppoe_username': 'user$id', 'pop': 'Kolaroa', 'can_recharge': true,
};
final _clients = [
  _c(1, 'করিম উদ্দিন', 'active', 0), _c(2, 'সালমা বেগম', 'expired', 600),
  _c(3, 'জামাল হোসেন', 'active', 1200), _c(4, 'নাসির স্টোর', 'expired', 500),
];

Map<String, Object?> _w(int id, String n, num f, num c) => {'user': {'id': id, 'name': n, 'roles': 'collector'}, 'kind': 'staff', 'balance': f + c, 'fund': f, 'cash': c};

FakeErp _erp() => FakeErp({
  'GET /wallet': (_) => (200, {'mine': _w(1, 'Rakib Hasan', 1500, 11000), 'sees_all': true, 'staff_total': 48250}),
  'GET /wallets': (_) => (200, {'wallets': [_w(5, 'Sumon', 2000, 18500), _w(1, 'Rakib Hasan', 1500, 11000), _w(6, 'Jakir', 0, 15950), _w(7, 'Nasir', -700, 0)]}),
  'GET /wallets/1': (_) => (200, {'wallet': _w(1, 'Rakib Hasan', 1500, 11000), 'lines': [
    {'date': '2026-12-30', 'title': 'বিল কালেকশন', 'reference': 'bill · #812', 'amount': 600},
    {'date': '2026-12-30', 'title': 'ফান্ড অনুরোধ', 'reference': 'Imran Cash', 'amount': 1500},
    {'date': '2026-12-29', 'title': 'খরচ', 'reference': 'মোটরসাইকেলের তেল', 'amount': -150},
    {'date': '2026-12-28', 'title': 'জমা', 'reference': 'Imran', 'amount': -6500},
  ]}),
  'GET /me': (_) => (200, {'user': _admin, 'company': {'name': 'MyNet'}}),
  'GET /dashboard': (_) => (200, {'kpis': [
    for (final k in [
      ['kpi_total', 'মোট ক্লায়েন্ট', 3985, false], ['kpi_active', 'অ্যাক্টিভ', 3210, false],
      ['kpi_expired', 'মেয়াদ শেষ', 412, false], ['kpi_due', 'মোট বকেয়া', 185430, true],
      ['kpi_collected_today', 'আজকের কালেকশন', 24500, true], ['kpi_expired_online', 'মেয়াদ শেষ, অনলাইন', 6, false],
    ]) {'key': k[0], 'label': k[1], 'value': k[2], 'money': k[3]},
  ]}),
  'GET /tickets': (_) => (200, {'scope': 'mine', 'status': 'active', 'page': 1, 'last_page': 1, 'total': 4, 'tickets': _tickets}),
  'GET /tickets/41': (_) => (200, {'ticket': {
    ..._tickets.first, 'description': 'সকাল থেকে লাল বাতি জ্বলছে।',
    'assignee': {'id': 3, 'name': 'Rakib Hasan'},
    'client': {'id': 41, 'name': 'করিম উদ্দিন', 'code': 'C-1041', 'phone': '01700000000', 'address': 'কলারোয়া বাজার, মসজিদের পাশে',
      'pppoe_username': 'karim41', 'location': {'latitude': 22.8, 'longitude': 89.0},
      'onu': {'sn': 'HWTC1234ABCD', 'mac': 'AA:BB:CC:00:11:22', 'pon_port': '0/1/3', 'last_rx_dbm': -27.4}},
    'comments': [{'id': 1, 'body': 'ফোনে কথা হয়েছে, বিকালে যাব।', 'user': {'name': 'Rakib Hasan'}, 'created_at': '2026-12-30T10:00:00+06:00', 'photos': []}],
    'can': {'update_status': true, 'close': true, 'comment': true, 'set_location': true, 'check_dbm': true, 'use_materials': true, 'scan_items': true},
    'next_statuses': ['in_progress', 'resolved', 'closed'],
  }}),
  'GET /collection/summary': (_) => (200, {
    'collected_today': 8400, 'in_hand': 12500, 'not_handed_over': 12500, 'expense_available': 3000,
    'hold': {'blocked': false}, 'owners': {'cash': 'Imran', 'digital': 'Milon'},
    'can': {'cash': true, 'gateway': true, 'expense': true, 'handover': true},
  }),
  'GET /collection/clients': (_) => (200, {'clients': _clients}),
  'GET /collection/approvals': (_) => (200, {
    'handovers': [{'id': 5, 'collector': {'name': 'Sumon'}, 'amount': 6500, 'status': 'pending'}, {'id': 6, 'collector': {'name': 'Jakir'}, 'amount': 2100, 'status': 'pending'}],
    'expenses': [{'id': 7, 'collector': {'name': 'Sumon'}, 'amount': 150, 'note': 'মোটরসাইকেলের তেল', 'status': 'pending'}],
  }),
  'GET /due-list': (_) => (200, {'clients': _clients.where((c) => (c['due']! as num) > 0).toList(), 'page': 1, 'last_page': 1}),
  'GET /clients': (_) => (200, {'clients': _clients, 'page': 1, 'last_page': 1, 'total': 4}),
  'GET /clients/filters': (_) => (200, {'statuses': [], 'pops': [], 'packages': [], 'sorts': []}),
  'GET /clients/2': (_) => (200, {'client': {..._clients[1], 'router': 'Kolaroa-CCR', 'onu': {'sn': 'HWTC1234ABCD', 'last_rx_dbm': -24.1},
    'open_tickets': [], 'recent_payments': [{'id': 1, 'receipt_no': 'R-000123', 'amount': 600, 'method': 'cash', 'date': '2026-11-15', 'approval_status': 'approved'}],
    'discount': 50, 'nid': '1990123456', 'can': {'recharge': true, 'update': true, 'open_ticket': true, 'change_package': true, 'discount': true, 'note': true, 'sms': true}}}),
  'GET /clients/2/packages': (_) => (200, {'packages': [{'id': 1, 'name': '20 Mbps', 'price': 600}, {'id': 2, 'name': '30 Mbps', 'price': 800}], 'current_id': 1, 'changes_left': 2, 'downgrade': true}),
  'GET /clients/2/history': (_) => (200, {'tabs': ['account', 'notes', 'sms', 'activity'], 'lines': [
    {'date': '2026-12-15', 'title': 'CASH', 'detail': 'পেমেন্ট', 'amount': 600, 'status': 'approved'},
    {'date': '2026-12-15', 'title': 'INV-00231 15-12-2026 – 14-01-2027', 'detail': 'বিল', 'amount': -600, 'status': 'paid'},
    {'date': '2026-11-15', 'title': 'BKASH · 9AB12C', 'detail': 'পেমেন্ট', 'amount': 600, 'status': 'approved'},
  ]}),
  'GET /clients/2/connection': (_) => (200, {'online': false, 'last_disconnect_at': '2026-12-29T23:10:00+06:00', 'disconnects_24h': 3}),
  'GET /duty': (_) => (200, {'on_duty': false, 'interval_seconds': 60}),
  'GET /fund-requests': (_) => (200, {'requests': [{'id': 7, 'type': 'request', 'made_by_me': false, 'from': {'id': 2, 'name': 'Sumon'}, 'to': {'id': 1, 'name': 'Rakib'}, 'amount': 500, 'status': 'pending', 'note': 'ক্যাবল কিনতে', 'can': {'decide': true, 'cancel': false}}],
    'page': 1, 'last_page': 1, 'waiting': 1, 'can_create': true, 'people': [], 'ledgers': []}),
});

Future<void> _loadFonts() async {
  final manifest = jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
  for (final entry in manifest.cast<Map<String, dynamic>>()) {
    final loader = FontLoader(entry['family'] as String);
    for (final font in (entry['fonts'] as List).cast<Map<String, dynamic>>()) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    await loader.load();
  }
}

void main() {
  setUpAll(_loadFonts);

  final screens = <String, (Widget, double)>{
    '01-login': (const LoginScreen(), 851),
    '02-home': (const AppShell(), 1700),
    '03-dashboard': (const DashboardScreen(), 851),
    '04-tickets': (const TicketListScreen(), 851),
    '05-ticket': (const TicketDetailScreen(ticketId: 41), 1700),
    '06-collection': (const CollectionScreen(), 1200),
    '07-clients': (const ClientListScreen(), 851),
    '08-client': (const ClientDetailScreen(clientId: 2), 1500),
    '09-due': (const DueListScreen(), 851),
    '10-approvals': (const ApprovalsScreen(), 851),
    '11-duty': (const DutyScreen(), 851),
    '13-wallet': (const WalletScreen(userId: 1, own: true), 851),
    '14-wallets': (const WalletListScreen(), 851),
    '15-package': (const ChangePackageScreen(clientId: 2, clientName: 'সালমা বেগম'), 851),
    '16-history': (const ClientHistoryScreen(clientId: 2, clientName: 'সালমা বেগম'), 851),
    '17-note': (const ClientNoteScreen(clientId: 2, clientName: 'সালমা বেগম'), 851),
    '12-fund': (const FundRequestsScreen(), 851),
  };

  for (final MapEntry(key: name, value: (screen, height)) in screens.entries) {
    testWidgets(name, (tester) async {
      debugDisableShadows = false;
      tester.view.devicePixelRatio = 2;
      tester.view.physicalSize = Size(393 * 2, height * 2);
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({'locale': 'bn'});
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [
          prefsProvider.overrideWithValue(prefs),
          serverProvider.overrideWith(FixedServer.new),
          secretStoreProvider.overrideWithValue(
            name == '01-login'
                ? MemorySecretStore()
                : (MemorySecretStore()..values[sessionTokenKey] = 'tok'),
          ),
          connectivityProvider.overrideWith((ref) => Stream.value([ConnectivityResult.wifi])),
          apiProvider.overrideWith((ref) => StaffApi(dio: _erp().dio)),
        ],
      );
      addTearDown(container.dispose);
      container.read(authProvider);
      await tester.pump();
      await tester.pump();
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            locale: const Locale('bn'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: erpTheme(Brightness.light),
            home: screen,
          ),
        ),
      );
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      final problem = tester.takeException();
      if (problem != null) debugPrint('SHOT $name: $problem');
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('out/$name.png'));
      debugDisableShadows = true;
    });
  }
}
