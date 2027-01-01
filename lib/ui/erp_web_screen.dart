import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';

import '../api/staff_api.dart';
import '../device.dart';
import '../field/files.dart';
import '../field/photos.dart';
import '../l10n/app_localizations.dart';
import '../state/duty_controller.dart';
import '../state/field.dart';
import '../state/providers.dart';
import '../web/erp_links.dart';
import '../web/page_script.dart';
import 'account_screen.dart';
import 'duty_screen.dart';
import 'features.dart';
import 'offers_screen.dart';
import 'theme.dart';

/// Whether the app shows the ERP's own pages (STF-16). False once an older
/// ERP says it cannot: the app then draws its own pages, as before.
class WebMode extends Notifier<bool> {
  @override
  bool build() {
    // Asked again on every sign-in: it may be another ERP.
    ref.watch(authProvider.select((a) => a.session));
    return true;
  }

  void unsupported() => state = false;
}

final webModeProvider = NotifierProvider<WebMode, bool>(WebMode.new);

/// A page of the ERP that something in the app wants open: a notification, an
/// accepted job. The web view takes it when it is ready.
class ErpPageRequest extends Notifier<String?> {
  @override
  String? build() {
    ref.watch(authProvider.select((a) => a.session));
    return null;
  }

  void open(String path) => state = path;

  String? take() {
    final path = state;
    state = null;
    return path;
  }
}

final erpPageRequestProvider = NotifierProvider<ErpPageRequest, String?>(
  ErpPageRequest.new,
);

/// Opens a link in the phone's own app. Replaced in tests.
final outsideOpenerProvider = Provider<Future<bool> Function(Uri)>(
  (ref) => (uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  },
);

/// Asks for the phone's location permission when an ERP page wants it.
final locationAllowedProvider = Provider<Future<bool> Function()>(
  (ref) => () async {
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      return permission == LocationPermission.always ||
          permission == LocationPermission.whileInUse;
    } catch (_) {
      return false;
    }
  },
);

/// The ERP itself, signed in as this user, with the phone's own work (duty,
/// job offers, app settings) in a slim bar under it.
class ErpWebScreen extends ConsumerStatefulWidget {
  const ErpWebScreen({super.key});

  @override
  ConsumerState<ErpWebScreen> createState() => _ErpWebScreenState();
}

class _ErpWebScreenState extends ConsumerState<ErpWebScreen> {
  late final WebViewController _web;
  late final String _server = ref.read(serverProvider) ?? '';

  int _progress = 0;
  String? _error;

  /// A sign-in to the ERP is on its way.
  bool _opening = false;
  DateTime? _openedAt;

  /// The page asked for last: where a new sign-in comes back to.
  String? _wanted;

  /// The address let through last and not finished yet. Android asks for the
  /// same address a second time when it turns out to be a download.
  String? _loading;

  /// A file link the page script already looked at: shown as it is.
  String? _checked;

  /// The user's own first page, for the bar's Home.
  String? _home;

  /// The language the ERP page is in.
  late String _pageLang = ref.read(localeProvider).languageCode;

  @override
  void initState() {
    super.initState();
    _web = WebViewController();
    unawaited(_start());
  }

  @override
  void dispose() {
    // Signed out, or another user next: nothing of this session stays.
    unawaited(WebViewCookieManager().clearCookies());
    super.dispose();
  }

  Future<void> _start() async {
    await _web.setJavaScriptMode(JavaScriptMode.unrestricted);
    await _web.setBackgroundColor(ErpColors.slate100);
    await _web.addJavaScriptChannel(
      pageChannel,
      onMessageReceived: (m) => unawaited(_fromPage(m.message)),
    );
    await _web.setNavigationDelegate(
      NavigationDelegate(
        onNavigationRequest: _decide,
        onProgress: (p) {
          if (mounted) setState(() => _progress = p);
        },
        onUrlChange: (change) => _seen(change.url),
        onPageFinished: (url) {
          _loading = null;
          if (mounted) setState(() => _progress = 100);
          unawaited(_web.runJavaScript(pageScript).catchError((_) {}));
        },
        onHttpError: (e) {
          // The one-time code was used or too old.
          if (e.response?.statusCode == 410 && _opening) {
            _opening = false;
            _fail(AppLocalizations.of(context).webFailed);
          }
        },
        onWebResourceError: (e) {
          if (e.isForMainFrame != true) return;
          // iOS: a page the app stopped itself (cancelled, policy change).
          if (e.errorCode == -999 || e.errorCode == 102) return;
          _fail(AppLocalizations.of(context).webOffline);
        },
      ),
    );
    await _web.setOnJavaScriptAlertDialog((r) => _alert(r.message));
    await _web.setOnJavaScriptConfirmDialog((r) => _confirm(r.message));
    final agent = await _web.getUserAgent();
    if (agent != null) {
      await _web.setUserAgent('$agent MyNetStaff/$staffAppVersion');
    }
    final platform = _web.platform;
    if (platform is AndroidWebViewController) {
      await platform.setOnShowFileSelector(
        (p) => _pickFiles(
          p.acceptTypes,
          multiple: p.mode == FileSelectorMode.openMultiple,
          camera: p.isCaptureEnabled,
        ),
      );
      await platform.setGeolocationPermissionsPromptCallbacks(
        onShowPrompt: (request) async {
          final ours =
              erpPath(_server, Uri.parse(request.origin)) != null &&
              await ref.read(locationAllowedProvider)();
          return GeolocationPermissionsResponse(allow: ours, retain: false);
        },
      );
    } else if (platform is WebKitWebViewController) {
      await platform.setAllowsBackForwardNavigationGestures(true);
    }
    if (!mounted) return;
    await _open(null);
  }

  /// Signs the web view in to the ERP, at [path] or the user's first page.
  Future<void> _open(String? path) async {
    if (_opening || !mounted) return;
    _opening = true;
    setState(() {
      _error = null;
      _progress = 5;
    });
    final l = AppLocalizations.of(context);
    path = ref.read(erpPageRequestProvider) ?? path;
    if (path != null) _wanted = path;
    try {
      _pageLang = ref.read(localeProvider).languageCode;
      final session = await ref
          .read(apiProvider)
          .webSession(path: path, lang: _pageLang);
      if (!mounted) return;
      // The code signs a web view in as this user: only the ERP the app is
      // signed in to may ever get it.
      final uri = Uri.parse(session.url);
      if (erpPath(_server, uri) == null) {
        throw const ApiException(200, '', path: '/web-session');
      }
      _openedAt = DateTime.now();
      await _web.loadRequest(uri, headers: {session.header: session.code});
    } on ApiException catch (e) {
      _opening = false;
      if (!mounted) return;
      if (e.status == 404) {
        ref.read(webModeProvider.notifier).unsupported();
      } else if (e.status != 401) {
        // 401: the phone is signed out and the login page takes over.
        _fail(e.isNetwork ? l.webOffline : l.webFailed);
      }
    } catch (_) {
      _opening = false;
      if (mounted) _fail(l.webFailed);
    }
  }

  void _fail(String text) {
    if (!mounted) return;
    setState(() {
      _error = text;
      _opening = false;
      _loading = null;
      _progress = 100;
    });
  }

  /// The ERP asked for a sign-in: the session ran out, or "Log out" was
  /// pressed (then the ERP refuses a new one and the app signs out).
  void _signInAgain() {
    if (_opening || !mounted) return;
    final last = _openedAt;
    if (last != null &&
        DateTime.now().difference(last) < const Duration(seconds: 5)) {
      // Straight back to the sign-in page: asking again would go in circles.
      _fail(AppLocalizations.of(context).webFailed);
      return;
    }
    unawaited(_open(_wanted));
  }

  NavigationDecision _decide(NavigationRequest request) {
    // Frames inside a page (maps), and iOS asking about a new window before
    // it opens that address here and asks again.
    if (!request.isMainFrame) return NavigationDecision.navigate;
    final url = request.url;
    if (url == 'about:blank') return NavigationDecision.navigate;
    if (url == _checked) {
      _checked = null;
      return NavigationDecision.navigate;
    }
    switch (erpLink(_server, url)) {
      case ErpLink.page:
        if (url == _loading) {
          // Asked twice without a page in between: it is a download.
          _loading = null;
          _fetchFile(url);
          return NavigationDecision.prevent;
        }
        _loading = url;
        // While signing in, [_seen] notes the page it ends on.
        if (!_opening) _wanted = returnPath(_server, url) ?? _wanted;
        _follow(url);
        return NavigationDecision.navigate;
      case ErpLink.signIn:
        _opening = false;
        _signInAgain();
        return NavigationDecision.prevent;
      case ErpLink.file:
        _fetchFile(url);
        return NavigationDecision.prevent;
      case ErpLink.outside:
        unawaited(_outside(url));
        return NavigationDecision.prevent;
      case ErpLink.blocked:
        return NavigationDecision.prevent;
    }
  }

  /// Also hears what [_decide] does not: moves inside a page and what comes
  /// after a posted form.
  void _seen(String? url) {
    if (url == null || !mounted) return;
    switch (erpLink(_server, url)) {
      case ErpLink.page:
        final path = returnPath(_server, url);
        if (path == null) return;
        final signedIn = _opening;
        if (signedIn && _wanted == null) _home = url;
        _opening = false;
        _wanted = path;
        if (!signedIn) return;
        // Asked for while signing in (a notification at a cold start).
        final asked = ref.read(erpPageRequestProvider.notifier).take();
        if (asked != null && asked != path) {
          _wanted = asked;
          unawaited(_web.loadRequest(Uri.parse('$_server$asked')));
        }
      case ErpLink.signIn:
        _opening = false;
        _signInAgain();
      case ErpLink.file || ErpLink.outside || ErpLink.blocked:
        break;
    }
  }

  /// The ERP header's language switch also changes the app's language.
  void _follow(String url) {
    final lang = localeOf(_server, url);
    if (lang == null) return;
    _pageLang = lang;
    ref.read(localeProvider.notifier).set(lang);
  }

  Future<void> _outside(String url) async {
    final opened = await ref.read(outsideOpenerProvider)(Uri.parse(url));
    if (!opened && mounted) {
      _say(AppLocalizations.of(context).webCannotOpen);
    }
  }

  void _fetchFile(String url) => unawaited(
    _web
        .runJavaScript(
          '$pageScript;window.__staffPhone.file(${jsonEncode(url)});',
        )
        .catchError((_) {
          if (mounted) _say(AppLocalizations.of(context).webFileFailed);
        }),
  );

  Future<void> _fromPage(String raw) async {
    if (!mounted) return;
    final l = AppLocalizations.of(context);
    final Object? data;
    try {
      data = jsonDecode(raw);
    } catch (_) {
      return;
    }
    if (data is! Map) return;
    switch (data['type']) {
      case 'file':
        try {
          final name = '${data['name']}'
              .replaceAll(RegExp(r'[\\/:*?"<>|\x00-\x1F]'), '-')
              .replaceFirst(RegExp(r'^\.+'), '');
          await ref
              .read(imageSharerProvider)
              .shareFile(
                base64Decode('${data['data']}'),
                fileName: name.isEmpty ? 'file' : name,
                mimeType: '${data['mime']}',
              );
        } catch (_) {
          if (mounted) _say(l.webFileFailed);
        }
      case 'open':
        // A file link that turned out to be a page or a picture.
        final url = '${data['url']}';
        if (erpPath(_server, Uri.tryParse(url) ?? Uri()) != null) {
          _checked = url;
          await _web.loadRequest(Uri.parse(url));
        }
      case 'copy':
        await Clipboard.setData(ClipboardData(text: '${data['text']}'));
        if (mounted) _say(l.webCopied);
      case 'scan':
        final code = await ref.read(codeScannerProvider).scan(context);
        await _web
            .runJavaScript(
              'window.__staffPhone && '
              'window.__staffPhone.scanned(${jsonEncode(code)});',
            )
            .catchError((_) {});
      case 'print':
        _say(l.webNoPrint);
      case 'refresh':
        await _web.reload();
      case 'fail':
        _say(l.webFileFailed);
    }
  }

  Future<List<String>> _pickFiles(
    List<String> accept, {
    required bool multiple,
    required bool camera,
  }) async {
    if (!mounted) return const [];
    final photos = ref.read(photoPickerProvider);
    final documents = ref.read(documentPickerProvider);
    final l = AppLocalizations.of(context);
    final pictures = picturesOnly(accept);
    final choice = camera && pictures
        ? 'camera'
        : await showModalBottomSheet<String>(
            context: context,
            builder: (sheet) => SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final (id, icon, label) in [
                    ('camera', Icons.photo_camera_outlined, l.ticketTakePhoto),
                    ('gallery', Icons.photo_outlined, l.ticketAddPhoto),
                    if (!pictures) ('file', Icons.attach_file, l.webChooseFile),
                  ])
                    ListTile(
                      key: ValueKey('pick-$id'),
                      leading: Icon(icon),
                      title: Text(label),
                      onTap: () => Navigator.of(sheet).pop(id),
                    ),
                ],
              ),
            ),
          );
    final paths = switch (choice) {
      'camera' => [?await photos.pick(PhotoSource.camera)],
      'gallery' => [?await photos.pick(PhotoSource.gallery)],
      'file' => await documents.pick(multiple: multiple),
      _ => const <String>[],
    };
    return [for (final path in paths) Uri.file(path).toString()];
  }

  Future<void> _alert(String text) async {
    if (!mounted) return;
    final l = AppLocalizations.of(context);
    await showDialog<void>(
      context: context,
      builder: (dialog) => AlertDialog(
        content: Text(text),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(dialog).pop(),
            child: Text(l.dialogOk),
          ),
        ],
      ),
    );
  }

  Future<bool> _confirm(String text) async {
    if (!mounted) return false;
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        content: Text(text),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(false),
            child: Text(l.cancel),
          ),
          FilledButton(
            key: const ValueKey('confirm-yes'),
            onPressed: () => Navigator.of(dialog).pop(true),
            child: Text(l.dialogYes),
          ),
        ],
      ),
    );
    return ok ?? false;
  }

  void _say(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _back({required bool leave}) async {
    if (_error == null && await _web.canGoBack()) {
      await _web.goBack();
    } else if (leave) {
      await SystemNavigator.pop();
    }
  }

  void _goHome() {
    final home = _home;
    if (home == null || _error != null) {
      _wanted = null;
      unawaited(_open(null));
    } else {
      unawaited(_web.loadRequest(Uri.parse(home)));
    }
  }

  /// One of the app's own pages over the ERP page, with the bar still under it.
  void _push(Widget page) => unawaited(
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => ColoredBox(
          color: Colors.white,
          child: Column(
            children: [
              Expanded(
                child: MediaQuery.removePadding(
                  context: context,
                  removeBottom: true,
                  child: page,
                ),
              ),
              Material(
                color: Colors.white,
                child: SafeArea(
                  top: false,
                  child: Consumer(
                    builder: (context, ref, _) =>
                        _bar(context, ref, above: true),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  /// The bar's buttons. [above]: it sits under one of the app's own pages,
  /// which a button leaves first, so pages never pile up.
  Widget _bar(BuildContext context, WidgetRef ref, {bool above = false}) {
    final l = AppLocalizations.of(context);
    final user = ref.watch(authProvider.select((a) => a.user));
    final duty = ref.watch(dutyProvider);
    final (dutyLabel, dutyColor) = !duty.onDuty
        ? (l.featureDuty, null)
        : duty.noLocation
        ? (l.barNoLocation, ErpColors.rose600)
        : (l.barOnDuty, ErpColors.accent700);
    bool may(String id) =>
        user != null && (featureById(id)?.allowed(user) ?? false);
    VoidCallback go(VoidCallback then) => () {
      if (above) Navigator.of(context).popUntil((route) => route.isFirst);
      then();
    };
    return _PhoneBar(
      items: [
        (
          'back',
          Icons.arrow_back,
          l.back,
          null,
          above
              ? () => Navigator.of(context).pop()
              : () => unawaited(_back(leave: false)),
        ),
        ('home', Icons.home_outlined, l.tabHome, null, go(_goHome)),
        if (may('duty'))
          (
            'duty',
            Icons.my_location_outlined,
            dutyLabel,
            dutyColor,
            go(() => _push(const DutyScreen())),
          ),
        if (may('offers'))
          (
            'offers',
            Icons.notifications_active_outlined,
            l.featureOffers,
            null,
            go(() => _push(const OffersScreen())),
          ),
        (
          'app',
          Icons.phone_android,
          l.webApp,
          null,
          go(() => _push(const AccountScreen())),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(localeProvider, (_, next) {
      // Changed in the app's own settings: the ERP page follows.
      if (next.languageCode == _pageLang) return;
      _pageLang = next.languageCode;
      unawaited(
        _web.loadRequest(Uri.parse('$_server/locale/${next.languageCode}')),
      );
    });
    ref.listen(erpPageRequestProvider, (_, path) {
      // While signing in it waits: [_seen] takes it.
      if (path == null || _opening) return;
      if (_error != null) {
        unawaited(_open(path));
      } else {
        ref.read(erpPageRequestProvider.notifier).take();
        _wanted = path;
        unawaited(_web.loadRequest(Uri.parse('$_server$path')));
      }
    });
    final typing = MediaQuery.viewInsetsOf(context).bottom > 0;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) unawaited(_back(leave: true));
      },
      // No AppBar here to say it: the phone's status bar is white, as the page.
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark.copyWith(
          statusBarColor: Colors.transparent,
        ),
        child: Scaffold(
          backgroundColor: Colors.white,
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: Stack(
                    children: [
                      Positioned.fill(child: WebViewWidget(controller: _web)),
                      if (_error != null)
                        Positioned.fill(
                          child: _Problem(
                            text: _error!,
                            onRetry: () => _open(_wanted),
                          ),
                        ),
                      if (_progress < 100)
                        Positioned(
                          left: 0,
                          right: 0,
                          top: 0,
                          child: LinearProgressIndicator(
                            value: _progress / 100,
                            minHeight: 3,
                          ),
                        ),
                    ],
                  ),
                ),
                if (!typing) _bar(context, ref),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Problem extends StatelessWidget {
  const _Problem({required this.text, required this.onRetry});
  final String text;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: Colors.white,
    child: Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off, size: 48, color: ErpColors.slate400),
            const SizedBox(height: 12),
            Text(text, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.icon(
              key: const ValueKey('web-retry'),
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: Text(AppLocalizations.of(context).retry),
            ),
          ],
        ),
      ),
    ),
  );
}

/// The app's own buttons, always at hand under the ERP page.
class _PhoneBar extends StatelessWidget {
  const _PhoneBar({required this.items});
  final List<(String, IconData, String, Color?, VoidCallback)> items;

  @override
  Widget build(BuildContext context) => Container(
    decoration: const BoxDecoration(
      color: Colors.white,
      border: Border(top: BorderSide(color: ErpColors.slate200)),
    ),
    child: Row(
      children: [
        for (final (id, icon, label, color, onTap) in items)
          Expanded(
            child: InkWell(
              key: ValueKey('bar-$id'),
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 22, color: color ?? ErpColors.slate600),
                    const SizedBox(height: 2),
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: color,
                        fontWeight: color == null ? null : FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    ),
  );
}
