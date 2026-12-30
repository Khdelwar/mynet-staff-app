import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mynet_staff/api/staff_api.dart';
import 'package:mynet_staff/l10n/app_localizations.dart';
import 'package:mynet_staff/state/providers.dart';
import 'package:mynet_staff/state/stores.dart';
import 'package:mynet_staff/ui/wallet_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_erp.dart';

Map<String, Object?> _wallet(int id, String name, num fund, num cash) => {
  'user': {'id': id, 'name': name, 'roles': 'collector'},
  'kind': 'staff',
  'balance': fund + cash,
  'fund': fund,
  'cash': cash,
};

Future<void> _pump(WidgetTester tester, FakeErp erp) async {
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
        home: Scaffold(body: WalletBox()),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('my wallet opens its lines, with no way to other people', (
    tester,
  ) async {
    final erp = FakeErp({
      'GET /wallet': (_) => (
        200,
        {
          'mine': _wallet(4, 'Sumon', 500, 12000),
          'sees_all': false,
          'staff_total': null,
        },
      ),
      'GET /wallets/4': (_) => (
        200,
        {
          'wallet': _wallet(4, 'Sumon', 500, 12000),
          'lines': [
            {
              'date': '2026-12-30',
              'title': 'Advance',
              'reference': 'Imran Cash',
              'amount': 500,
            },
            {'date': '2026-12-29', 'title': 'Fuel', 'amount': -150},
          ],
        },
      ),
    });
    await _pump(tester, erp);
    expect(find.text('৳ 12,500'), findsOne);
    expect(find.byKey(const ValueKey('wallet-all')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('wallet-mine')));
    await tester.pumpAndSettle();
    expect(find.text('৳ 12,000'), findsOne);
    expect(find.text('+৳ 500'), findsOne);
    expect(find.text('-৳ 150'), findsOne);
    expect(find.text('30-12-2026 · Imran Cash'), findsOne);
  });

  testWidgets('below zero reads as money the office owes', (tester) async {
    final erp = FakeErp({
      'GET /wallet': (_) => (
        200,
        {'mine': _wallet(4, 'Sumon', -700, 0), 'sees_all': false},
      ),
    });
    await _pump(tester, erp);
    expect(find.text('Office owes'), findsOne);
    expect(find.text('৳ 700'), findsOne);
  });

  testWidgets('an owner sees the total and the list of people', (tester) async {
    final erp = FakeErp({
      'GET /wallet': (_) => (
        200,
        {'mine': null, 'sees_all': true, 'staff_total': 20300},
      ),
      'GET /wallets': (_) => (
        200,
        {
          'wallets': [_wallet(4, 'Sumon', 500, 12000)],
        },
      ),
    });
    await _pump(tester, erp);
    expect(find.text('৳ 20,300'), findsOne);
    await tester.tap(find.byKey(const ValueKey('wallet-all')));
    await tester.pumpAndSettle();
    expect(find.text('Sumon'), findsOne);
  });

  testWidgets('a failed call shows no amount', (tester) async {
    await _pump(tester, FakeErp({}));
    expect(find.textContaining('৳'), findsNothing);
  });
}
