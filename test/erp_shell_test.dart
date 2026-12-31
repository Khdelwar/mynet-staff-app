import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mynet_staff/api/staff_api.dart';
import 'package:mynet_staff/l10n/app_localizations.dart';
import 'package:mynet_staff/state/providers.dart';
import 'package:mynet_staff/state/stores.dart';
import 'package:mynet_staff/ui/client_detail_screen.dart';
import 'package:mynet_staff/ui/clients_screen.dart';
import 'package:mynet_staff/ui/dashboard_view.dart';
import 'package:mynet_staff/ui/erp_shell.dart';
import 'package:mynet_staff/ui/erp_web_screen.dart';
import 'package:mynet_staff/ui/home_screen.dart';
import 'package:mynet_staff/ui/tickets_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_erp.dart';

const _home = ErpScaffold(pageId: homePageId, body: HomeScreen());

Map<String, Object?> _me(List<String> permissions, {List<String>? screens}) => {
  'user': {
    'id': 1,
    'name': 'Rakib Hasan',
    'permissions': permissions,
    'screens': ?screens,
  },
  'company': {'name': 'MyNet'},
};

const _client = {
  'id': 9,
  'code': 'C-9',
  'name': 'Karim',
  'phone': '01700000000',
  'status': 'expired',
  'display_status': 'expired',
  'package': {'name': '20 Mbps', 'price': 600},
  'expiry_date': '2026-12-27',
  'due': 600,
  'balance': -600,
};

Future<ProviderContainer> _pump(
  WidgetTester tester,
  FakeErp erp, {
  Widget home = _home,
}) async {
  SharedPreferences.setMockInitialValues({'locale': 'en'});
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [
      prefsProvider.overrideWithValue(prefs),
      secretStoreProvider.overrideWithValue(
        MemorySecretStore()..values[sessionTokenKey] = 'tok',
      ),
      apiProvider.overrideWith((ref) => StaffApi(dio: erp.dio)),
    ],
  );
  addTearDown(container.dispose);
  container.read(authProvider);
  await tester.pump();
  await tester.pump();
  // These are the app's own pages, for an ERP without STF-16.
  container.read(webModeProvider.notifier).unsupported();
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

Finder _key(String key) => find.byKey(ValueKey(key));

Future<void> _tap(WidgetTester tester, String key) async {
  await tester.tap(_key(key));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the menu has only the pages this login may open', (
    tester,
  ) async {
    final erp = FakeErp({
      'GET /me': (_) =>
          (200, _me(['dashboard.view', 'tickets.view', 'clients.view'])),
      'GET /tickets': (_) => (200, {'tickets': <Object>[]}),
    });
    await _pump(tester, erp);
    await _tap(tester, 'menu');

    expect(find.text('MyNet'), findsOneWidget);
    expect(_key('nav-dashboard'), findsOneWidget);
    // One page in the section: a plain link. No approvals or money pages.
    expect(_key('nav-clients'), findsOneWidget);
    expect(_key('nav-approvals'), findsNothing);
    expect(_key('nav-collection'), findsNothing);
    expect(_key('nav-section-billing'), findsNothing);

    await tester.enterText(_key('nav-search'), 'client');
    await tester.pump();
    expect(_key('nav-clients'), findsOneWidget);
    expect(_key('nav-tickets'), findsNothing);
    await tester.enterText(_key('nav-search'), 'zzz');
    await tester.pump();
    expect(find.text('Nothing in the menu matches.'), findsOneWidget);

    // A menu page replaces the one on screen: Back is the dashboard.
    await tester.enterText(_key('nav-search'), 'support tick');
    await tester.pump();
    await _tap(tester, 'nav-tickets');
    expect(find.byType(TicketListScreen), findsOneWidget);
    await _tap(tester, 'menu');
    await _tap(tester, 'nav-dashboard');
    expect(find.byType(TicketListScreen), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('the header offers client search and quick add by permission', (
    tester,
  ) async {
    await _pump(tester, FakeErp({'GET /me': (_) => (200, _me([]))}));
    expect(_key('header-search'), findsNothing);
    expect(_key('quick-add'), findsNothing);
    expect(find.text('Hello, Rakib Hasan'), findsOneWidget);
  });

  testWidgets('header search suggests clients and opens one', (tester) async {
    final erp = FakeErp({
      'GET /me': (_) => (200, _me(['clients.view', 'clients.create'])),
      'GET /clients/suggest': (_) => (
        200,
        {
          'clients': [_client],
        },
      ),
      'GET /clients/9': (_) => (200, {'client': _client}),
    });
    await _pump(tester, erp);
    expect(_key('quick-add'), findsOneWidget);
    await _tap(tester, 'header-search');
    await tester.enterText(_key('finder-search'), 'k');
    await tester.pump(const Duration(milliseconds: 400));
    expect(erp.calls, isNot(contains('GET /clients/suggest')));
    await tester.enterText(_key('finder-search'), 'kar');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    await _tap(tester, 'found-9');
    expect(find.byType(ClientDetailScreen), findsOneWidget);
  });

  testWidgets('the bell counts what waits and opens its page', (tester) async {
    final erp = FakeErp({
      'GET /me': (_) => (200, _me(['collection.approve', 'staff.manage'])),
      'GET /pending': (_) => (
        200,
        {
          'total': 5,
          'items': [
            {'key': 'handovers', 'label': 'Handovers', 'count': 3},
            {'key': 'advances', 'label': 'Salary advances', 'count': 2},
          ],
        },
      ),
      'GET /collection/approvals': (_) =>
          (200, {'handovers': <Object>[], 'expenses': <Object>[]}),
    });
    await _pump(tester, erp);
    expect(
      find.descendant(of: find.byType(ErpScaffold), matching: find.text('5')),
      findsOneWidget,
    );
    await _tap(tester, 'bell');
    expect(find.text('Salary advances'), findsOneWidget);
    // No such page in the app: a plain line, nothing opens.
    expect(
      tester.widget<PopupMenuItem<Object?>>(_key('pending-advances')).enabled,
      isFalse,
    );
    await _tap(tester, 'pending-handovers');
    expect(erp.calls, contains('GET /collection/approvals'));
  });

  testWidgets('the dashboard draws the web cards, chart and statuses', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 3000);
    final erp = FakeErp({
      'GET /me': (_) => (200, _me(['dashboard.view'])),
      'GET /dashboard': (_) => (
        200,
        {
          'kpis': <Object>[],
          'cards': [
            {
              'key': 'due',
              'label': 'Due',
              'value': 1200,
              'money': true,
              'note': '2 clients owe',
              'split': {'admin': 700, 'reseller': 500},
            },
          ],
          'trend': {
            'daily': {
              'collection': [100, 200, null],
              'income': [50, 60, null],
              'last': [10, 20, 30],
            },
            'total': {
              'collection': [100, 300, null],
              'income': [50, 110, null],
              'last': [10, 30, 60],
            },
          },
          'statuses': [
            {'key': 'paid', 'label': 'Paid', 'count': 7},
            {'key': 'expired', 'label': 'Expired', 'count': 4},
            {'key': 'pending', 'label': 'Pending', 'count': 0},
          ],
          'attention': <Object>[],
        },
      ),
    });
    await _pump(tester, erp);
    expect(find.text('৳ 1,200'), findsOneWidget);
    expect(find.text('Admin ৳ 700'), findsOneWidget);
    expect(find.text('Nothing to look at now.'), findsOneWidget);
    // Donut: only what exists, each named with its count.
    expect(find.text('11'), findsOneWidget);
    expect(find.text('Pending'), findsNothing);

    // Touch the second day: cumulative first, then that day alone.
    final chart = find.descendant(
      of: find.byType(MonthChart),
      matching: find.byType(GestureDetector),
    );
    await tester.tapAt(tester.getCenter(chart.last));
    await tester.pump();
    expect(find.text('Day 2'), findsOneWidget);
    expect(find.text('৳ 300'), findsOneWidget);
    await _tap(tester, 'chart-true');
    expect(find.text('৳ 200'), findsOneWidget);
    expect(erp.requests.last.queryParameters['lang'], 'en');
  });

  testWidgets('an older ERP shows its figures and a bell without a number', (
    tester,
  ) async {
    final erp = FakeErp({
      'GET /me': (_) => (200, _me(['dashboard.view'])),
      'GET /dashboard': (_) => (
        200,
        {
          'kpis': [
            {'key': 'kpi_total', 'label': 'Total', 'value': 12},
          ],
        },
      ),
    });
    await _pump(tester, erp);
    expect(_key('kpi-kpi_total'), findsOneWidget);
    expect(find.byType(MonthChart), findsNothing);
    expect(_key('attention'), findsNothing);
    expect(find.byType(CountPill), findsNothing);
    await _tap(tester, 'bell');
    expect(find.text('Nothing waiting.'), findsOneWidget);
  });

  testWidgets('client tabs show the ERP counts and filter the list', (
    tester,
  ) async {
    final erp = FakeErp({
      'GET /me': (_) => (200, _me(['clients.view'])),
      'GET /clients/filters': (_) => (
        200,
        {
          'directories': [
            {'value': 'all', 'label': 'All'},
            {'value': 'expired', 'label': 'Expired'},
          ],
          'directory_counts': {'all': 11, 'expired': 4},
        },
      ),
      'GET /clients': (_) => (
        200,
        {
          'clients': [_client],
          'page': 1,
          'last_page': 1,
          'total': 1,
        },
      ),
    });
    await _pump(tester, erp, home: const ClientListScreen());
    expect(find.text('All 11'), findsOneWidget);
    expect(find.text('-৳ 600'), findsOneWidget);
    // No recharge right: no button on the row.
    expect(_key('row-recharge-9'), findsNothing);
    await _tap(tester, 'directory-expired');
    expect(erp.requests.last.queryParameters['directory'], 'expired');
  });
}
