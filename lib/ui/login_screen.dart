import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/models.dart';
import '../api/staff_api.dart';
import '../config.dart';
import '../l10n/app_localizations.dart';
import '../login_id.dart';
import '../state/providers.dart';
import 'common.dart';
import 'theme.dart';

/// ERP email + password, then the 2FA code when the user has it on.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _server = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _code = TextEditingController();
  bool _busy = false;
  bool _showPassword = false;
  String? _error;
  TwoFactorNeeded? _twoFactor;

  /// Shows the ERP address field even though one is saved.
  bool _editServer = false;

  @override
  void initState() {
    super.initState();
    final saved = ref.read(serverProvider);
    if (saved != null) _server.text = AppConfig.displayServer(saved);
  }

  @override
  void dispose() {
    _server.dispose();
    _email.dispose();
    _password.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } catch (e) {
      if (mounted) setState(() => _error = _message(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _message(Object e) {
    final l = AppLocalizations.of(context);
    if (e is ApiException && !e.isNetwork && !AppConfig.debugApi) {
      // Not an ERP at that address: a web page, or nothing at the API path.
      if (_twoFactor == null && const [200, 404, 405].contains(e.status)) {
        return l.serverNotErp;
      }
      if (_twoFactor != null && (e.status == 422 || e.status == 401)) {
        return e.message.isNotEmpty && e.status == 422
            ? e.message
            : l.twoFactorWrong;
      }
      if (e.status == 401 || e.code == 'invalid' || e.code == 'failed') {
        return l.loginWrong;
      }
    }
    return errorText(l, e, l.errGeneric);
  }

  Future<void> _signIn() => _run(() async {
    final outcome = await ref
        .read(authProvider.notifier)
        .login(
          _email.text,
          _password.text,
          server: AppConfig.normalizeServer(_server.text),
        );
    if (outcome is TwoFactorNeeded && mounted) {
      _code.clear();
      setState(() => _twoFactor = outcome);
    }
  });

  Future<void> _verify() => _run(() async {
    final step = _twoFactor;
    if (step == null) return;
    await ref
        .read(authProvider.notifier)
        .verifyTwoFactor(step.challenge, _code.text);
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final saved = ref.watch(serverProvider);
    final showServer = saved == null || _editServer;
    final ended = ref.watch(authProvider.select((a) => a.ended));
    final endMessage = ref.watch(authProvider.select((a) => a.endMessage));
    final step = _twoFactor;

    return Scaffold(
      backgroundColor: Colors.white,
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            // The web sign-in page on a phone: the fibre map across the top,
            // the logo box over its edge, the form on white.
            SizedBox(
              height: 228,
              child: Stack(
                children: [
                  const Positioned(
                    left: 0,
                    right: 0,
                    top: 0,
                    height: 180,
                    child: ColoredBox(
                      color: FibreScene.night,
                      child: ClipRect(
                        child: CustomPaint(painter: FibreScene()),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 12,
                    top: MediaQuery.paddingOf(context).top + 4,
                    child: TextButton.icon(
                      onPressed: ref.read(localeProvider.notifier).toggle,
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.white,
                        backgroundColor: FibreScene.night.withValues(
                          alpha: 0.7,
                        ),
                      ),
                      icon: const Icon(Icons.language, size: 18),
                      label: Text(l.languageToggle),
                    ),
                  ),
                  Positioned(
                    left: 24,
                    bottom: 0,
                    child: Container(
                      width: 96,
                      height: 96,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: ErpColors.slate200),
                      ),
                      child: const BrandMark(size: 56),
                    ),
                  ),
                ],
              ),
            ),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
                  child: Form(
                    key: _form,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (step != null)
                          Align(
                            alignment: Alignment.centerLeft,
                            child: TextButton.icon(
                              onPressed: _busy
                                  ? null
                                  : () => setState(() {
                                      _twoFactor = null;
                                      _error = null;
                                    }),
                              icon: const Icon(Icons.arrow_back),
                              label: Text(l.back),
                            ),
                          ),
                        Text(
                          l.appTitle,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontSize: 24,
                          ),
                        ),
                        Text(
                          step == null ? l.loginTitle : l.twoFactorTitle,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: ErpColors.slate500,
                          ),
                        ),
                        const SizedBox(height: 22),
                        if (ended && step == null && _error == null)
                          MessageBanner(
                            endMessage ?? l.sessionEnded,
                            tone: BannerTone.warning,
                          ),
                        if (step == null) ..._credentials(l, showServer, saved),
                        if (step != null) ..._codeStep(l, step),
                        if (_error != null)
                          MessageBanner(_error!, tone: BannerTone.error),
                        FilledButton(
                          key: const ValueKey('submit'),
                          style: FilledButton.styleFrom(
                            backgroundColor: _signInBlue,
                            disabledBackgroundColor: _signInBlue.withValues(
                              alpha: 0.5,
                            ),
                          ),
                          onPressed: _busy
                              ? null
                              : (step == null ? _signIn : _verify),
                          child: _busy
                              ? const SizedBox.square(
                                  dimension: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  step == null
                                      ? l.loginButton
                                      : l.twoFactorButton,
                                ),
                        ),
                        if (step == null) ...[
                          const SizedBox(height: 20),
                          Text(l.loginHelp, style: theme.textTheme.bodySmall),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// As the web form: the label above its field.
  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(
      text,
      style: Theme.of(context).textTheme.labelLarge
          ?.copyWith(color: ErpColors.slate700),
    ),
  );

  List<Widget> _credentials(
    AppLocalizations l,
    bool showServer,
    String? saved,
  ) => [
    if (showServer) ...[
      _label(l.serverLabel),
      TextFormField(
        key: const ValueKey('server'),
        controller: _server,
        enabled: !_busy,
        keyboardType: TextInputType.url,
        autocorrect: false,
        textInputAction: TextInputAction.next,
        decoration: InputDecoration(
          hintText: l.serverHint,
          helperText: l.serverHelp,
          helperMaxLines: 3,
          prefixIcon: const Icon(Icons.dns_outlined),
        ),
        validator: (v) =>
            AppConfig.normalizeServer(v ?? '') == null ? l.serverInvalid : null,
      ),
      const SizedBox(height: 14),
    ] else if (saved != null) ...[
      Row(
        children: [
          const Icon(Icons.dns_outlined, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              AppConfig.displayServer(saved),
              key: const ValueKey('server-name'),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          TextButton(
            key: const ValueKey('server-change'),
            onPressed: _busy ? null : () => setState(() => _editServer = true),
            child: Text(l.serverChange),
          ),
        ],
      ),
      const SizedBox(height: 8),
    ],
    _label(l.loginIdentifier),
    TextFormField(
      key: const ValueKey('email'),
      controller: _email,
      enabled: !_busy,
      keyboardType: TextInputType.emailAddress,
      autofillHints: const [AutofillHints.email],
      textInputAction: TextInputAction.next,
      decoration: InputDecoration(prefixIcon: const Icon(Icons.email_outlined)),
      validator: (v) {
        final value = (v ?? '').trim();
        if (value.isEmpty) return l.fieldRequired;
        if (!isStaffLoginId(value)) return l.loginIdentifierInvalid;
        return null;
      },
    ),
    const SizedBox(height: 14),
    _label(l.loginPassword),
    TextFormField(
      key: const ValueKey('password'),
      controller: _password,
      enabled: !_busy,
      obscureText: !_showPassword,
      autofillHints: const [AutofillHints.password],
      onFieldSubmitted: (_) => _signIn(),
      decoration: InputDecoration(
        prefixIcon: const Icon(Icons.lock_outline),
        suffixIcon: IconButton(
          tooltip: l.showPassword,
          icon: Icon(_showPassword ? Icons.visibility_off : Icons.visibility),
          onPressed: () => setState(() => _showPassword = !_showPassword),
        ),
      ),
      validator: (v) => (v ?? '').isEmpty ? l.fieldRequired : null,
    ),
    const SizedBox(height: 20),
  ];

  List<Widget> _codeStep(AppLocalizations l, TwoFactorNeeded step) => [
    MessageBanner(switch (step.channel) {
      'totp' => l.twoFactorTotp,
      'telegram' => l.twoFactorTelegram,
      _ => l.twoFactorSms,
    }),
    TextFormField(
      key: const ValueKey('code'),
      controller: _code,
      enabled: !_busy,
      autofocus: true,
      keyboardType: TextInputType.number,
      autofillHints: const [AutofillHints.oneTimeCode],
      maxLength: 6,
      onFieldSubmitted: (_) => _verify(),
      decoration: InputDecoration(
        labelText: l.twoFactorCode,
        prefixIcon: const Icon(Icons.pin_outlined),
      ),
      validator: (v) => RegExp(r'^\d{6}$').hasMatch((v ?? '').trim())
          ? null
          : l.fieldRequired,
    ),
    const SizedBox(height: 8),
  ];
}

const _signInBlue = Color(0xFF1D4ED8);

/// The web sign-in page's fibre map (`x-guest-network`): one trunk line,
/// splitters, and lit homes, at the same coordinates.
class FibreScene extends CustomPainter {
  const FibreScene();

  static const night = Color(0xFF0B2C4D);
  static const _trunk = Color(0xFFF58220);
  static const _branches = [
    [270, 270, 230, 330, 200, 340, 170, 400],
    [270, 270, 300, 340, 330, 350, 350, 420],
    [270, 270, 280, 200, 260, 150, 290, 90],
    [540, 190, 520, 130, 480, 120, 470, 60],
    [540, 190, 580, 130, 620, 130, 650, 80],
    [540, 190, 550, 270, 520, 310, 530, 380],
    [677, 264, 700, 350, 680, 390, 710, 450],
    [677, 264, 720, 230, 750, 220, 760, 170],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 800);
    final fibre = Paint()
      ..color = const Color(0xFF2F6C9F)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    Path curve(List<int> b) => Path()
      ..moveTo(b[0] * 1.0, b[1] * 1.0)
      ..cubicTo(
        b[2] * 1.0,
        b[3] * 1.0,
        b[4] * 1.0,
        b[5] * 1.0,
        b[6] * 1.0,
        b[7] * 1.0,
      );
    for (final b in _branches) {
      canvas.drawPath(curve(b), fibre);
    }
    final trunk = Paint()
      ..color = _trunk
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    canvas.drawPath(
      Path()
        ..moveTo(-20, 150)
        ..cubicTo(120, 150, 150, 260, 270, 270)
        ..cubicTo(390, 280, 430, 170, 540, 190)
        ..cubicTo(650, 210, 700, 330, 830, 300),
      trunk,
    );
    for (final at in const [
      Offset(270, 270),
      Offset(540, 190),
      Offset(677, 264),
    ]) {
      canvas
        ..drawCircle(at, 9, Paint()..color = night)
        ..drawCircle(at, 9, trunk);
    }
    final wall = Paint()..color = const Color(0xFF164A78);
    final edge = Paint()
      ..color = const Color(0xFF4C9BD6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeJoin = StrokeJoin.round;
    final light = Paint()..color = const Color(0xFFFFC069);
    for (final b in _branches) {
      final x = b[6] * 1.0;
      final y = b[7] * 1.0;
      final home = Path()
        ..moveTo(x - 22, y)
        ..lineTo(x, y - 18)
        ..lineTo(x + 22, y)
        ..lineTo(x + 22, y + 28)
        ..lineTo(x - 22, y + 28)
        ..close();
      canvas
        ..drawPath(home, wall)
        ..drawPath(home, edge)
        ..drawRect(Rect.fromLTWH(x - 7, y + 6, 14, 12), light);
    }
  }

  @override
  bool shouldRepaint(FibreScene oldDelegate) => false;
}
