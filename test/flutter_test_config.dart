import 'dart:async';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:webview_flutter_platform_interface/webview_flutter_platform_interface.dart';

import 'fake_web.dart';

/// Every screen test runs at the size of a tall phone, not the 800x600
/// tablet of the default test window.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  setUp(() {
    WebViewPlatform.instance = FakeWebPlatform();
    final view = TestWidgetsFlutterBinding.ensureInitialized()
        .platformDispatcher
        .views
        .first;
    view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(412, 1600);
  });
  await testMain();
}
