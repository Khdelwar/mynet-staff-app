import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mynet_staff/api/staff_api.dart';
import 'package:mynet_staff/l10n/app_localizations.dart';
import 'package:mynet_staff/push/message.dart';
import 'package:mynet_staff/state/providers.dart';
import 'package:mynet_staff/state/stores.dart';
import 'package:mynet_staff/ui/client_detail_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_erp.dart';

const _all = {
  'update': true,
  'change_package': true,
  'discount': true,
  'note': true,
  'sms': true,
};

FakeErp _erp(
  Map<String, Object?> can, {
  Map<String, (int, Object?) Function(RequestOptions)> more = const {},
}) => FakeErp({
  'GET /clients/9': (_) => (
    200,
    {
      'client': {
        'id': 9,
        'name': 'Karim',
        'phone': '01700000000',
        'status': 'active',
        'due': 0,
        'package': {'name': '10 Mbps', 'price': 600},
        'nid': can['update'] == true ? '1990' : null,
        'can': can,
      },
    },
  ),
  ...more,
});

Future<void> _pump(WidgetTester tester, FakeErp erp) async {
  tester.view.physicalSize = const Size(1200, 3200);
  tester.view.devicePixelRatio = 2.0;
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
        home: ClientDetailScreen(clientId: 9),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Finder _key(String key) => find.byKey(ValueKey(key));

void main() {
  testWidgets('each button shows only when the ERP allows it', (tester) async {
    await _pump(tester, _erp({'update': false, 'change_package': false}));
    for (final key in ['package', 'discount', 'note', 'sms']) {
      expect(_key('client-$key'), findsNothing);
    }
    expect(_key('client-history'), findsOne);
    expect(find.text('NID'), findsNothing);
  });

  testWidgets('an ERP without the new API shows none of them', (tester) async {
    await _pump(tester, _erp({'update': false}));
    expect(_key('client-history'), findsNothing);
    expect(_key('client-connection'), findsOne);
  });

  testWidgets('the cost is shown before a package can be saved', (
    tester,
  ) async {
    Object? sent;
    final erp = _erp(
      _all,
      more: {
        'GET /clients/9/packages': (_) => (
          200,
          {
            'packages': [
              {'id': 1, 'name': '10 Mbps', 'price': 600},
              {'id': 2, 'name': '20 Mbps', 'price': 900},
            ],
            'current_id': 1,
            'changes_left': 2,
            'downgrade': true,
          },
        ),
        'GET /clients/9/package-quote': (_) => (
          200,
          {
            'quote': {'kind': 'upgrade', 'amount': 150, 'remaining_days': 15},
          },
        ),
        'POST /clients/9/package': (o) {
          sent = o.data;
          return (201, {'replayed': false});
        },
      },
    );
    await _pump(tester, erp);
    await tester.tap(_key('client-package'));
    await tester.pumpAndSettle();
    await tester.tap(_key('package-save'));
    await tester.pumpAndSettle();
    expect(sent, isNull);

    await tester.tap(_key('package-pick'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('20 Mbps · ৳ 900').last);
    await tester.pumpAndSettle();
    expect(find.text('Added to the due'), findsOne);
    expect(find.text('৳ 150'), findsOne);
    await tester.tap(_key('package-save'));
    await tester.pumpAndSettle();
    expect((sent! as Map)['package_id'], 2);
    expect(_key('client-detail'), findsOne);
  });

  testWidgets('a retried SMS keeps its key; new words get a new one', (
    tester,
  ) async {
    final keys = <Object?>[];
    final erp = _erp(
      _all,
      more: {
        'POST /clients/9/sms': (o) {
          keys.add((o.data as Map)['request_key']);
          return (422, {'message': 'The SMS was not sent.'});
        },
      },
    );
    await _pump(tester, erp);
    await tester.tap(_key('client-sms'));
    await tester.pumpAndSettle();
    await tester.enterText(_key('sms-text'), 'Line is back');
    await tester.pump();
    await tester.tap(_key('sms-send'));
    await tester.pumpAndSettle();
    expect(find.text('The SMS was not sent.'), findsOne);
    await tester.tap(_key('sms-send'));
    await tester.pumpAndSettle();
    await tester.enterText(_key('sms-text'), 'Line is back now');
    await tester.pump();
    await tester.tap(_key('sms-send'));
    await tester.pumpAndSettle();
    expect(keys[0], keys[1]);
    expect(keys[2], isNot(keys[0]));
  });

  test('an SLA alert opens its ticket', () {
    expect(
      parsePush({'type': 'ticket_sla', 'ticket_id': '41'})!.opensTicket,
      isTrue,
    );
  });
}
