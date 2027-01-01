import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mynet_staff/api/staff_api.dart';
import 'package:mynet_staff/duty/tracker.dart';
import 'package:mynet_staff/field/files.dart';
import 'package:mynet_staff/field/scanner.dart';
import 'package:mynet_staff/field/share.dart';
import 'package:mynet_staff/main.dart';
import 'package:mynet_staff/push/push.dart';
import 'package:mynet_staff/state/duty.dart';
import 'package:mynet_staff/state/field.dart';
import 'package:mynet_staff/state/providers.dart';
import 'package:mynet_staff/state/stores.dart';
import 'package:mynet_staff/ui/account_screen.dart';
import 'package:mynet_staff/ui/duty_screen.dart';
import 'package:mynet_staff/ui/erp_web_screen.dart';
import 'package:mynet_staff/ui/home_screen.dart';
import 'package:mynet_staff/ui/login_screen.dart';
import 'package:mynet_staff/ui/offers_screen.dart';
import 'package:mynet_staff/web/erp_links.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:webview_flutter_platform_interface/webview_flutter_platform_interface.dart';

import 'fake_erp.dart';
import 'fake_web.dart';

const _erp = 'https://erp.test';

class _Sharer extends NoSharer {
  final files = <(String, String, String)>[];

  @override
  Future<void> shareFile(
    Uint8List bytes, {
    required String fileName,
    required String mimeType,
  }) async => files.add((fileName, mimeType, utf8.decode(bytes)));
}

class _Scanner implements CodeScanner {
  @override
  Future<String?> scan(BuildContext context) async => 'ZTEG"1';
}

class _Push implements PushService {
  _Push(this.pending);
  PushMessage? pending;
  final _messages = StreamController<PushMessage>.broadcast();

  void arrive(PushMessage message) => _messages.add(message);

  @override
  Stream<PushMessage> get messages => _messages.stream;
  @override
  PushMessage? takePending() {
    final message = pending;
    pending = null;
    return message;
  }

  @override
  Future<void> register(StaffApi api, {bool ask = true}) async {}
  @override
  Future<void> unregister(StaffApi api) async {}
}

class _App {
  _App(
    this.erp,
    this.container,
    this.sharer,
    this.outside,
    this.push,
    this.tracker,
  );
  final _Push push;
  final IdleTracker tracker;
  final FakeErp erp;
  final ProviderContainer container;
  final _Sharer sharer;
  final List<String> outside;

  FakeWebController get web => platform.last!;
  FakeWebPlatform get platform => WebViewPlatform.instance! as FakeWebPlatform;
  int get sessions => erp.calls.where((c) => c == 'POST /web-session').length;
  Object? get lastPath =>
      (erp.requests.lastWhere((r) => r.path == '/web-session').data
          as Map)['path'];
}

Future<_App> _pump(
  WidgetTester tester, {
  (int, Object?) Function()? session,
  List<String> roles = const [],
  bool offline = false,
  bool onDuty = false,
  PushMessage? cold,
}) async {
  final push = _Push(cold);
  final tracker = IdleTracker();
  var n = 0;
  final erp = FakeErp({
    'GET /me': (_) => (
      200,
      {
        'user': {
          'id': 1,
          'name': 'Rakib',
          'roles': roles,
          'permissions': ['staff_app.use', 'clients.view', 'tickets.update'],
          'screens': ['duty', 'clients', if (roles.isNotEmpty) 'offers'],
        },
      },
    ),
    'POST /web-session': (_) =>
        session?.call() ??
        (
          200,
          {
            'url': '$_erp/staff-app/open',
            'header': 'X-Staff-App-Code',
            'code': 'code-${++n}',
            'expires_in': 60,
          },
        ),
    'GET /duty': (_) =>
        (200, {'on_duty': onDuty, 'tracking': <String, Object?>{}}),
  })..offline = offline;
  SharedPreferences.setMockInitialValues({'locale': 'en'});
  final prefs = await SharedPreferences.getInstance();
  final sharer = _Sharer();
  final outside = <String>[];
  final container = ProviderContainer(
    overrides: [
      prefsProvider.overrideWithValue(prefs),
      serverProvider.overrideWith(FixedServer.new),
      secretStoreProvider.overrideWithValue(
        MemorySecretStore()..values[sessionTokenKey] = 'tok',
      ),
      apiProvider.overrideWith(
        (ref) => StaffApi(
          dio: erp.dio,
          onUnauthorized: (rejected, code, message) => ref
              .read(authProvider.notifier)
              .sessionExpired(
                rejectedToken: rejected,
                code: code,
                message: message,
              ),
        ),
      ),
      pushServiceProvider.overrideWithValue(push),
      dutyTrackerProvider.overrideWithValue(tracker),
      codeScannerProvider.overrideWithValue(_Scanner()),
      imageSharerProvider.overrideWithValue(sharer),
      outsideOpenerProvider.overrideWithValue((uri) async {
        outside.add('$uri');
        return true;
      }),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const StaffApp()),
  );
  await _settle(tester);
  return _App(erp, container, sharer, outside, push, tracker);
}

/// Enough frames for the calls to land (a page still loading never settles).
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<void> _tap(WidgetTester tester, String key) async {
  await tester.tap(find.byKey(ValueKey(key)));
  await _settle(tester);
}

void main() {
  group('links', () {
    test('only this ERP counts as a page', () {
      expect(erpLink(_erp, '$_erp/clients?tab=due'), ErpLink.page);
      expect(erpLink(_erp, '$_erp/login'), ErpLink.signIn);
      expect(erpLink(_erp, '$_erp/'), ErpLink.signIn);
      expect(erpLink(_erp, '$_erp/clients/export?x=1'), ErpLink.file);
      expect(erpLink(_erp, '$_erp/payroll/items/5/payslip'), ErpLink.file);
      expect(erpLink(_erp, '$_erp/tickets/attachments/9'), ErpLink.file);
      for (final other in [
        'https://evil.test/clients',
        'https://erp.test.evil.test/',
        'https://user@erp.test/clients',
        'https://erp.test:8443/clients',
        'http://erp.test/clients',
        'tel:01700000000',
        'https://wa.me/8801700000000',
      ]) {
        expect(erpLink(_erp, other), ErpLink.outside, reason: other);
      }
      for (final bad in [
        'javascript:alert(1)',
        'file:///etc/hosts',
        'intent://x#Intent;end',
        'content://x',
        '',
      ]) {
        expect(erpLink(_erp, bad), ErpLink.blocked, reason: bad);
      }
    });

    test('an ERP in a folder', () {
      const erp = 'https://isp.test/erp';
      expect(erpLink(erp, '$erp/clients'), ErpLink.page);
      expect(erpLink(erp, '$erp/login'), ErpLink.signIn);
      expect(erpLink(erp, 'https://isp.test/erp2/x'), ErpLink.outside);
      expect(returnPath(erp, '$erp/clients?q=a'), '/clients?q=a');
    });

    test('comes back to pages only', () {
      expect(returnPath(_erp, '$_erp/tickets/4'), '/tickets/4');
      for (final p in ['/logout', '/locale/bn', '/staff-app/open', '/login']) {
        expect(returnPath(_erp, '$_erp$p'), isNull, reason: p);
      }
      expect(localeOf(_erp, '$_erp/locale/bn'), 'bn');
    });

    test('picture boxes', () {
      expect(picturesOnly(['image/*']), isTrue);
      expect(picturesOnly(['.jpg,.png']), isTrue);
      expect(picturesOnly(['image/*', '.pdf']), isFalse);
      expect(picturesOnly(['']), isFalse);
    });
  });

  testWidgets('opens the ERP with the code in a header', (tester) async {
    final app = await _pump(tester);
    expect(find.byKey(const ValueKey('erp-web')), findsOneWidget);
    final load = app.web.loads.single;
    expect('${load.uri}', '$_erp/staff-app/open');
    expect(load.headers, {'X-Staff-App-Code': 'code-1'});
    expect(app.lastPath, isNull);
    expect(app.web.agent, startsWith('Fake MyNetStaff/'));
  });

  testWidgets('never sends the code to another site', (tester) async {
    final app = await _pump(
      tester,
      session: () => (
        200,
        {'url': 'https://evil.test/x', 'header': 'X', 'code': 'secret'},
      ),
    );
    expect(app.web.loads, isEmpty);
    expect(find.byKey(const ValueKey('web-retry')), findsOneWidget);
  });

  testWidgets('an older ERP gets the app\'s own pages', (tester) async {
    await _pump(tester, session: () => (404, {'message': 'Not found'}));
    expect(find.byKey(const ValueKey('erp-web')), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('a session that ran out is renewed on the same page', (
    tester,
  ) async {
    final app = await _pump(tester);
    app.web.shows('$_erp/dashboard');
    expect(
      await app.web.ask('$_erp/clients?tab=due'),
      NavigationDecision.navigate,
    );
    // Too soon after a sign-in: no circles.
    expect(await app.web.ask('$_erp/login'), NavigationDecision.prevent);
    await _settle(tester);
    expect(app.sessions, 1);
    await _tap(tester, 'web-retry');
    expect(app.sessions, 2);
    expect(app.lastPath, '/clients?tab=due');
  });

  testWidgets('log out on an ERP page signs the app out', (tester) async {
    var out = false;
    final app = await _pump(
      tester,
      session: () => out
          ? (401, {'message': 'Unauthorized', 'code': 'unauthenticated'})
          : (200, {'url': '$_erp/staff-app/open', 'header': 'X', 'code': 'c'}),
    );
    app.web.shows('$_erp/dashboard');
    await _settle(tester);
    out = true;
    app.web.shows('$_erp/login');
    await _settle(tester);
    // Within five seconds of opening the app asks before trying again.
    await _tap(tester, 'web-retry');
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(app.platform.cookiesCleared, greaterThan(0));
  });

  testWidgets('calls and other sites go to the phone, bad links nowhere', (
    tester,
  ) async {
    final app = await _pump(tester);
    for (final url in ['tel:01700000000', 'https://wa.me/880170']) {
      expect(await app.web.ask(url), NavigationDecision.prevent);
    }
    expect(
      await app.web.ask('javascript:alert(1)'),
      NavigationDecision.prevent,
    );
    expect(app.outside, ['tel:01700000000', 'https://wa.me/880170']);
    // A map inside a page stays inside the page.
    expect(
      await app.web.ask('https://maps.test/embed', main: false),
      NavigationDecision.navigate,
    );
  });

  testWidgets('files are fetched in the page and handed to the phone', (
    tester,
  ) async {
    final app = await _pump(tester);
    app.web.shows('$_erp/clients');
    expect(
      await app.web.ask('$_erp/clients/export'),
      NavigationDecision.prevent,
    );
    expect(
      app.web.scripts.last,
      endsWith('window.__staffPhone.file("$_erp/clients/export");'),
    );
    app.web.says(
      jsonEncode({
        'type': 'file',
        'name': '../list.xlsx',
        'mime': 'application/x',
        'data': base64Encode(utf8.encode('hello')),
      }),
    );
    await _settle(tester);
    expect(app.sharer.files.single, ('-list.xlsx', 'application/x', 'hello'));
  });

  testWidgets('a download the address does not show is still caught', (
    tester,
  ) async {
    final app = await _pump(tester);
    app.web.shows('$_erp/reports');
    // Android: let through, answers with a file, asks a second time.
    expect(await app.web.ask('$_erp/reports/x'), NavigationDecision.navigate);
    expect(await app.web.ask('$_erp/reports/x'), NavigationDecision.prevent);
    expect(app.web.scripts.last, contains('/reports/x'));
  });

  testWidgets('a file link that is a page or picture opens, once checked', (
    tester,
  ) async {
    final app = await _pump(tester);
    const url = '$_erp/tickets/attachments/9';
    app.web.says(jsonEncode({'type': 'open', 'url': url}));
    await _settle(tester);
    expect('${app.web.loads.last.uri}', url);
    // iOS asks about it again: no second check.
    expect(await app.web.ask(url), NavigationDecision.navigate);

    final loads = app.web.loads.length;
    app.web.says(jsonEncode({'type': 'open', 'url': 'https://evil.test/'}));
    app.web.says('not json');
    await _settle(tester);
    expect(app.web.loads.length, loads);
  });

  testWidgets('the language follows both ways', (tester) async {
    final app = await _pump(tester);
    app.web.shows('$_erp/clients');
    await app.web.ask('$_erp/locale/bn');
    await _settle(tester);
    expect(app.container.read(localeProvider).languageCode, 'bn');
    final loads = app.web.loads.length;
    app.container.read(localeProvider.notifier).toggle();
    await _settle(tester);
    expect(app.web.loads.length, loads + 1);
    expect('${app.web.loads.last.uri}', '$_erp/locale/en');
  });

  testWidgets('offline says so and tries again', (tester) async {
    final app = await _pump(tester, offline: true, onDuty: true);
    expect(app.web.loads, isEmpty);
    expect(find.textContaining('Check your internet'), findsOneWidget);
    app.erp.offline = false;
    await _tap(tester, 'web-retry');
    expect(app.web.loads, hasLength(1));
    expect(find.byKey(const ValueKey('web-retry')), findsNothing);
    // Duty is asked again by itself.
    expect(app.tracker.running, isFalse);
    await tester.pump(const Duration(seconds: 31));
    await _settle(tester);
    expect(app.tracker.running, isTrue);
  });

  testWidgets('back, home, refresh and the app\'s own pages', (tester) async {
    final app = await _pump(tester);
    app.web.shows('$_erp/dashboard');
    await _tap(tester, 'bar-back');
    expect(app.web.backs, 0);
    app.web.hasBack = true;
    await tester.binding.handlePopRoute();
    await _settle(tester);
    expect(app.web.backs, 1);

    app.web.shows('$_erp/clients');
    await _tap(tester, 'bar-home');
    expect('${app.web.loads.last.uri}', '$_erp/dashboard');
    expect(app.sessions, 1);

    app.web.says('{"type":"refresh"}');
    await _settle(tester);
    expect(app.web.reloads, 1);

    expect(find.byKey(const ValueKey('bar-offers')), findsNothing);
    await _tap(tester, 'bar-duty');
    expect(find.byType(DutyScreen), findsOneWidget);
    // The ERP's menu is on the page below: no second one here.
    expect(find.byKey(const ValueKey('menu')), findsNothing);
    await tester.pageBack();
    await _settle(tester);
    await _tap(tester, 'bar-app');
    expect(find.byType(AccountScreen), findsOneWidget);

    // The bar stays under the app's own pages, and a button swaps the page.
    await _tap(tester, 'bar-duty');
    expect(find.byType(DutyScreen), findsOneWidget);
    expect(find.byType(AccountScreen, skipOffstage: false), findsNothing);
    await _tap(tester, 'bar-back');
    expect(find.byType(DutyScreen), findsNothing);
    expect(app.web.backs, 1);
    await _tap(tester, 'bar-app');
    app.web.shows('$_erp/clients');
    final loads = app.web.loads.length;
    await _tap(tester, 'bar-home');
    expect(find.byType(AccountScreen), findsNothing);
    expect(app.web.loads.length, loads + 1);
  });

  testWidgets('a technician has the job offers button', (tester) async {
    await _pump(tester, roles: ['technician']);
    expect(find.byKey(const ValueKey('bar-offers')), findsOneWidget);
  });

  testWidgets('the ERP\'s "are you sure" waits for the answer', (tester) async {
    final app = await _pump(tester);
    final answer = app.web.confirm(
      const JavaScriptConfirmDialogRequest(message: 'Delete?', url: _erp),
    );
    await _settle(tester);
    expect(find.text('Delete?'), findsOneWidget);
    await _tap(tester, 'confirm-yes');
    expect(await answer, isTrue);
  });

  testWidgets('a notification opens its ERP page', (tester) async {
    final app = await _pump(tester);
    app.web.shows('$_erp/dashboard');
    for (final (data, path) in [
      ({'type': 'ticket_assigned', 'ticket_id': '4'}, '/tickets/4'),
      ({'type': 'mass_outage_check', 'ticket_id': '5'}, '/tickets/5'),
      (
        {'type': 'support_chat', 'conversation_id': '7'},
        '/support/chat?conversation=7',
      ),
      ({'type': 'fund_request'}, '/fund/requests'),
    ]) {
      app.push.arrive(parsePush(data, tapped: true)!);
      await _settle(tester);
      expect('${app.web.loads.last.uri}', '$_erp$path');
    }
    expect(app.sessions, 1);

    app.push.arrive(
      parsePush({'type': 'ticket_offer', 'offer_id': '3'}, tapped: true)!,
    );
    await _settle(tester);
    expect(find.byType(OffersScreen), findsOneWidget);
  });

  testWidgets('a tap that starts the app opens its page at sign-in', (
    tester,
  ) async {
    const tap = PushMessage(type: 'ticket_sla', ticketId: 8, tapped: true);
    final app = await _pump(tester, cold: tap);
    app.web.shows('$_erp/dashboard');
    await _settle(tester);
    final opened = app.lastPath == '/tickets/8'
        ? '$_erp/tickets/8'
        : '${app.web.loads.last.uri}';
    expect(opened, '$_erp/tickets/8');
  });

  testWidgets('on an older ERP that tap opens the app\'s own page', (
    tester,
  ) async {
    const tap = PushMessage(type: 'ticket_sla', ticketId: 8, tapped: true);
    await _pump(tester, cold: tap, session: () => (404, null));
    expect(find.byKey(const ValueKey('erp-web')), findsNothing);
    expect(find.byKey(const ValueKey('push-ticket')), findsOneWidget);
  });

  testWidgets('the ERP\'s scan button uses the phone\'s scanner', (
    tester,
  ) async {
    final app = await _pump(tester);
    app.web.says('{"type":"scan"}');
    await _settle(tester);
    expect(app.web.scripts.last, contains('scanned("ZTEG\\"1")'));
  });

  testWidgets('the bar shows duty, and that location is missing', (
    tester,
  ) async {
    final app = await _pump(tester, onDuty: true);
    expect(find.text('On duty'), findsOneWidget);
    expect(app.tracker.running, isTrue);
    app.tracker.fail();
    await _settle(tester);
    expect(find.text('No location'), findsOneWidget);
  });
}
