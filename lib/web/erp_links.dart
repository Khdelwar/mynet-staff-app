/// What the app does with an address the ERP page wants to open.
enum ErpLink {
  /// A page of this ERP: shown in the app.
  page,

  /// The ERP's sign-in page: the session is over, the app opens a new one.
  signIn,

  /// Probably a file (PDF, Excel, attachment): fetched, then opened or shared.
  file,

  /// Call, WhatsApp, map, another site: the phone's own app opens it.
  outside,

  /// Nothing the app should open (`javascript:`, `file:`, `intent:` …).
  blocked,
}

const _outsideSchemes = {
  'http',
  'https',
  'tel',
  'sms',
  'smsto',
  'mailto',
  'geo',
  'whatsapp',
};

/// Words in the path of the ERP's file links. Only a hint: the page script
/// looks at the answer, and a normal page that matches still opens as a page.
final _fileWords = RegExp(
  r'/(exports?|downloads?|payslips?|templates?|attachments?|receipts?)(/|$)',
);

const _signInPaths = {'', '/', '/login', '/two-factor-challenge'};

/// True when [uri] has the scheme, host and port of [server]. Compared as
/// parsed parts, so `https://host.other.example` and `https://user@host` are
/// not [server]. Only such an address may get the login token.
bool isSameServer(String server, Uri uri) {
  final base = Uri.parse(server);
  return base.host.isNotEmpty &&
      uri.userInfo.isEmpty &&
      uri.scheme == base.scheme &&
      uri.host.toLowerCase() == base.host.toLowerCase() &&
      uri.port == base.port;
}

/// The path below [server] (`https://host` or `https://host/erp`), or null
/// when [uri] is not a page of that ERP.
String? erpPath(String server, Uri uri) {
  if (uri.scheme != 'https' || !isSameServer(server, uri)) return null;
  final root = Uri.parse(server).path;
  if (root.isEmpty) return uri.path;
  if (uri.path == root) return '';
  return uri.path.startsWith('$root/') ? uri.path.substring(root.length) : null;
}

ErpLink erpLink(String server, String url) {
  final uri = Uri.tryParse(url.trim());
  if (uri == null || !uri.hasScheme) return ErpLink.blocked;
  final path = erpPath(server, uri);
  if (path == null) {
    return _outsideSchemes.contains(uri.scheme.toLowerCase())
        ? ErpLink.outside
        : ErpLink.blocked;
  }
  if (_signInPaths.contains(path)) return ErpLink.signIn;
  if (_fileWords.hasMatch(path)) return ErpLink.file;
  return ErpLink.page;
}

/// Where to come back to after a new sign-in: path and query of an ERP page,
/// or null for the user's own first page.
String? returnPath(String server, String url) {
  final uri = Uri.tryParse(url);
  if (uri == null || erpLink(server, url) != ErpLink.page) return null;
  final path = erpPath(server, uri)!;
  if (path == '/logout' ||
      path.startsWith('/staff-app/') ||
      path.startsWith('/locale/') ||
      path.startsWith('/livewire')) {
    return null;
  }
  return uri.hasQuery ? '$path?${uri.query}' : path;
}

/// `/locale/bn` → `bn`: the language switch in the ERP's header.
String? localeOf(String server, String url) {
  final uri = Uri.tryParse(url);
  final path = uri == null ? null : erpPath(server, uri);
  return switch (path) {
    '/locale/bn' => 'bn',
    '/locale/en' => 'en',
    _ => null,
  };
}
