import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mynet_staff/api/models.dart';
import 'package:mynet_staff/api/staff_api.dart';
import 'package:mynet_staff/l10n/app_localizations.dart';
import 'package:mynet_staff/push/message.dart';
import 'package:mynet_staff/state/providers.dart';
import 'package:mynet_staff/state/stores.dart';
import 'package:mynet_staff/ui/fund_requests_screen.dart';
import 'package:mynet_staff/ui/home_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_erp.dart';

Map<String, Object?> _request(int id) => {
  'id': id,
  'type': 'request',
  'made_by_me': false,
  'from': {'id': 2, 'name': 'Rakib'},
  'to': {'id': 1, 'name': 'Milon'},
  'amount': 500,
  'status': 'pending',
  'note': 'Cable',
  'can': {'decide': true, 'cancel': false},
};

Map<String, Object?> _page({
  List<Object?> requests = const [],
  List<Object?> ledgers = const [],
}) => {
  'requests': requests,
  'page': 1,
  'last_page': 1,
  'waiting': requests.length,
  'can_create': true,
  'people': [
    {'id': 5, 'name': 'Imran'},
  ],
  'ledgers': ledgers,
};

Future<void> _pump(WidgetTester tester, FakeErp erp) async {
  tester.view.physicalSize = const Size(1200, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({'locale': 'en'});
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        prefsProvider.overrideWithValue(prefs),
        secretStoreProvider.overrideWithValue(
          MemorySecretStore()..values[sessionTokenKey] = 'tok',
        ),
        apiProvider.overrideWith((ref) => StaffApi(dio: erp.dio)),
      ],
      child: const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: FundRequestsScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('an owner accepts part, only after choosing a ledger', (
    tester,
  ) async {
    Object? sent;
    final erp = FakeErp({
      'GET /fund-requests': (_) => (
        200,
        _page(
          requests: [_request(7)],
          ledgers: [
            {'id': 11, 'name': 'Imran Cash'},
            {'id': 12, 'name': 'bKash'},
          ],
        ),
      ),
      'POST /fund-requests/7/accept': (o) {
        sent = o.data;
        return (200, {'ok': true});
      },
    });
    await _pump(tester, erp);
    expect(find.text('Rakib asks you for ৳500'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('fund-accept-7')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('fund-accept-amount')),
      '300',
    );
    await tester.tap(find.byKey(const ValueKey('fund-decision-ok')));
    await tester.pumpAndSettle();
    expect(sent, isNull);
    expect(find.text('Choose the ledger.'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('fund-ledger')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Imran Cash').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('fund-decision-ok')));
    await tester.pumpAndSettle();
    expect(sent, {'amount': 300, 'ledger_id': 11});
  });

  testWidgets('a retry after a failure keeps the same request key', (
    tester,
  ) async {
    final sent = <Map>[];
    final erp = FakeErp({
      'GET /fund-requests': (_) => (200, _page()),
      'POST /fund-requests': (o) {
        sent.add(o.data as Map);
        return sent.length == 1
            ? (500, {'message': 'x'})
            : (201, {'replayed': false});
      },
    });
    await _pump(tester, erp);
    await tester.tap(find.byKey(const ValueKey('fund-new')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('fund-person')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Imran').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('fund-amount')), '250');
    await tester.tap(find.byKey(const ValueKey('fund-save')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('fund-save')));
    await tester.pumpAndSettle();

    expect(sent, hasLength(2));
    expect(sent.first['type'], 'request');
    expect(sent.first['to_user_id'], 5);
    expect(sent.first['amount'], 250);
    expect(sent.first['request_key'], sent.last['request_key']);
    expect(find.byKey(const ValueKey('fund-requests')), findsOneWidget);
  });

  test('the button follows the ERP screens; the push opens it', () {
    StaffUser user(List<String> screens) => StaffUser.fromJson({
      'user': {
        'id': 1,
        'name': 'Rakib',
        'permissions': ['fund.view'],
        'screens': screens,
      },
    });
    expect(featuresFor(user(['fund_requests'])).map((f) => f.screen), [
      'fund_requests',
    ]);
    // An ERP without the new API does not list the screen: no button.
    expect(featuresFor(user(['duty'])), isEmpty);
    expect(parsePush({'type': 'fund_request'})!.opensFund, isTrue);
  });
}
