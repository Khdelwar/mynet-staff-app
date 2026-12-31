import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:webview_flutter_platform_interface/webview_flutter_platform_interface.dart';

/// Stands in for the phone's web view: remembers what the app asked of it
/// and lets a test play the page.
class FakeWebPlatform extends WebViewPlatform {
  FakeWebController? last;
  int cookiesCleared = 0;

  @override
  PlatformWebViewController createPlatformWebViewController(
    PlatformWebViewControllerCreationParams params,
  ) => last = FakeWebController(params);

  @override
  PlatformNavigationDelegate createPlatformNavigationDelegate(
    PlatformNavigationDelegateCreationParams params,
  ) => FakeDelegate(params);

  @override
  PlatformWebViewWidget createPlatformWebViewWidget(
    PlatformWebViewWidgetCreationParams params,
  ) => _FakeWebWidget(params);

  @override
  PlatformWebViewCookieManager createPlatformCookieManager(
    PlatformWebViewCookieManagerCreationParams params,
  ) => _FakeCookies(params, this);
}

class FakeWebController extends PlatformWebViewController {
  FakeWebController(super.params) : super.implementation();

  final loads = <LoadRequestParams>[];
  final scripts = <String>[];
  late FakeDelegate delegate;
  late JavaScriptChannelParams channel;
  late Future<bool> Function(JavaScriptConfirmDialogRequest) confirm;
  String? agent;
  bool hasBack = false;
  int backs = 0;
  int reloads = 0;

  Future<NavigationDecision> ask(String url, {bool main = true}) async =>
      await delegate.request!(NavigationRequest(url: url, isMainFrame: main));

  /// The page [url] opened: what the web view reports for it.
  void shows(String url) {
    delegate.urlChange!(UrlChange(url: url));
    delegate.finished!(url);
  }

  void says(String message) =>
      channel.onMessageReceived(JavaScriptMessage(message: message));

  @override
  Future<void> loadRequest(LoadRequestParams params) async => loads.add(params);
  @override
  Future<bool> canGoBack() async => hasBack;
  @override
  Future<void> goBack() async => backs++;
  @override
  Future<void> reload() async => reloads++;
  @override
  Future<void> runJavaScript(String javaScript) async =>
      scripts.add(javaScript);
  @override
  Future<void> setPlatformNavigationDelegate(
    PlatformNavigationDelegate handler,
  ) async => delegate = handler as FakeDelegate;
  @override
  Future<void> addJavaScriptChannel(JavaScriptChannelParams params) async =>
      channel = params;
  @override
  Future<void> setBackgroundColor(Color color) async {}
  @override
  Future<void> setJavaScriptMode(JavaScriptMode javaScriptMode) async {}
  @override
  Future<String?> getUserAgent() async => 'Fake';
  @override
  Future<void> setUserAgent(String? userAgent) async => agent = userAgent;
  @override
  Future<void> setOnJavaScriptAlertDialog(
    Future<void> Function(JavaScriptAlertDialogRequest request) callback,
  ) async {}
  @override
  Future<void> setOnJavaScriptConfirmDialog(
    Future<bool> Function(JavaScriptConfirmDialogRequest request) callback,
  ) async => confirm = callback;
}

class FakeDelegate extends PlatformNavigationDelegate {
  FakeDelegate(super.params) : super.implementation();

  NavigationRequestCallback? request;
  PageEventCallback? finished;
  UrlChangeCallback? urlChange;
  HttpResponseErrorCallback? httpError;
  WebResourceErrorCallback? resourceError;

  @override
  Future<void> setOnNavigationRequest(NavigationRequestCallback cb) async =>
      request = cb;
  @override
  Future<void> setOnPageStarted(PageEventCallback cb) async {}
  @override
  Future<void> setOnPageFinished(PageEventCallback cb) async => finished = cb;
  @override
  Future<void> setOnHttpError(HttpResponseErrorCallback cb) async =>
      httpError = cb;
  @override
  Future<void> setOnProgress(ProgressCallback cb) async {}
  @override
  Future<void> setOnWebResourceError(WebResourceErrorCallback cb) async =>
      resourceError = cb;
  @override
  Future<void> setOnUrlChange(UrlChangeCallback cb) async => urlChange = cb;
}

class _FakeWebWidget extends PlatformWebViewWidget {
  _FakeWebWidget(super.params) : super.implementation();

  @override
  Widget build(BuildContext context) =>
      const SizedBox.expand(key: ValueKey('erp-web'));
}

class _FakeCookies extends PlatformWebViewCookieManager {
  _FakeCookies(super.params, this.platform) : super.implementation();
  final FakeWebPlatform platform;

  @override
  Future<bool> clearCookies() async {
    platform.cookiesCleared++;
    return true;
  }
}
