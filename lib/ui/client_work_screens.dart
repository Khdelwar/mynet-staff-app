import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/client_work.dart';
import '../api/collection.dart';
import '../api/staff_api.dart';
import '../l10n/app_localizations.dart';
import '../state/providers.dart';
import 'common.dart';

/// STF-14: the web client profile's boxes. The ERP checks the person's right
/// and every rule again; these only pass the wish on.

/// Runs one save: the busy flag, the ERP's own words on an error, and back
/// with `true` when it is done.
mixin _Saves<W extends ConsumerStatefulWidget> on ConsumerState<W> {
  bool busy = false;
  String? problem;

  Future<void> save(Future<void> Function(StaffApi api) call) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      busy = true;
      problem = null;
    });
    try {
      await call(ref.read(apiProvider));
      if (!mounted) return;
      messenger.showSnackBar(successSnack(l.workSaved));
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        busy = false;
        problem = errorText(l, e, l.errGeneric);
      });
    }
  }
}

class ChangePackageScreen extends ConsumerStatefulWidget {
  const ChangePackageScreen({
    super.key,
    required this.clientId,
    required this.clientName,
  });

  final int clientId;
  final String clientName;

  @override
  ConsumerState<ChangePackageScreen> createState() =>
      _ChangePackageScreenState();
}

class _ChangePackageScreenState extends ConsumerState<ChangePackageScreen>
    with _Saves {
  PackageOptions? _options;
  Object? _error;
  int? _picked;
  PackageQuote? _quote;
  bool _quoted = false;
  String _key = newRequestKey();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final options = await ref
          .read(apiProvider)
          .clientPackages(widget.clientId);
      if (mounted) setState(() => _options = options);
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  /// The price first: Save stays off until the ERP has answered for the
  /// package that is picked now.
  Future<void> _pick(int? id) async {
    if (id == null) return;
    setState(() {
      _picked = id;
      _quote = null;
      _quoted = false;
      _key = newRequestKey();
      problem = null;
    });
    try {
      final quote = await ref
          .read(apiProvider)
          .clientPackageQuote(widget.clientId, id);
      if (!mounted || _picked != id) return;
      setState(() {
        _quote = quote;
        _quoted = true;
      });
    } catch (e) {
      if (!mounted || _picked != id) return;
      final l = AppLocalizations.of(context);
      setState(() => problem = errorText(l, e, l.errGeneric));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final options = _options;
    final quote = _quote;
    final ready = _quoted && !busy && _picked != options?.currentId;
    return Scaffold(
      appBar: AppBar(title: Text('${l.clientPackage} · ${widget.clientName}')),
      body: options == null && _error == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (_error != null)
                  MessageBanner(
                    errorText(l, _error!, l.errGeneric),
                    tone: BannerTone.error,
                  ),
                if (problem != null)
                  MessageBanner(problem!, tone: BannerTone.error),
                if (options != null) ...[
                  DropdownButtonFormField<int>(
                    key: const ValueKey('package-pick'),
                    initialValue:
                        options.packages.any((p) => p.id == options.currentId)
                        ? options.currentId
                        : null,
                    isExpanded: true,
                    decoration: InputDecoration(labelText: l.clientNewPackage),
                    items: [
                      for (final p in options.packages)
                        DropdownMenuItem(
                          value: p.id,
                          child: Text('${p.name} · ${taka(p.price)}'),
                        ),
                    ],
                    onChanged: busy ? null : _pick,
                  ),
                  const SizedBox(height: 8),
                  if (options.changesLeft != null)
                    Text(l.clientChangesLeft('${options.changesLeft}')),
                  if (!options.downgrade) Text(l.clientNoDowngrade),
                  const SizedBox(height: 12),
                  if (_quoted && quote != null)
                    SectionCard(
                      children: [
                        InfoRow(
                          quote.upgrade
                              ? l.clientPackageUp
                              : l.clientPackageDown,
                          taka(quote.amount),
                        ),
                        InfoRow(l.clientDaysLeft, '${quote.remainingDays}'),
                        if ((quote.share ?? 0) > 0)
                          InfoRow(l.workWalletCharge, taka(quote.share)),
                      ],
                    )
                  else if (_quoted)
                    MessageBanner(l.clientPackageFree),
                  FilledButton(
                    key: const ValueKey('package-save'),
                    onPressed: ready
                        ? () => save(
                            (api) => api.changeClientPackage(
                              widget.clientId,
                              packageId: _picked!,
                              requestKey: _key,
                            ),
                          )
                        : null,
                    child: Text(l.clientPackage),
                  ),
                ],
              ],
            ),
    );
  }
}

class DiscountScreen extends ConsumerStatefulWidget {
  const DiscountScreen({
    super.key,
    required this.clientId,
    required this.clientName,
    this.current,
  });

  final int clientId;
  final String clientName;
  final num? current;

  @override
  ConsumerState<DiscountScreen> createState() => _DiscountScreenState();
}

class _DiscountScreenState extends ConsumerState<DiscountScreen> with _Saves {
  late final _amount = TextEditingController(
    text: (widget.current ?? 0) == 0 ? '' : _plain(widget.current!),
  );

  static String _plain(num v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toString();

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  void _save() {
    final l = AppLocalizations.of(context);
    final amount = num.tryParse(_amount.text.trim());
    if (amount == null || amount < 0) {
      setState(() => problem = l.fundNeedAmount);
      return;
    }
    save((api) => api.setClientDiscount(widget.clientId, amount));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return _FormPage(
      title: '${l.clientDiscount} · ${widget.clientName}',
      problem: problem,
      children: [
        MessageBanner(l.clientDiscountHelp),
        TextField(
          key: const ValueKey('discount-amount'),
          controller: _amount,
          enabled: !busy,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(labelText: l.fundAmount),
        ),
        FilledButton(
          key: const ValueKey('discount-save'),
          onPressed: busy ? null : _save,
          child: Text(l.workOk),
        ),
      ],
    );
  }
}

class ClientNoteScreen extends ConsumerStatefulWidget {
  const ClientNoteScreen({
    super.key,
    required this.clientId,
    required this.clientName,
  });

  final int clientId;
  final String clientName;

  @override
  ConsumerState<ClientNoteScreen> createState() => _ClientNoteScreenState();
}

class _ClientNoteScreenState extends ConsumerState<ClientNoteScreen>
    with _Saves {
  static const _promise = 'payment_date';
  final _key = newRequestKey();
  final _note = TextEditingController();
  String _kind = 'information';
  DateTime? _day;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  static String _date(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> _pickDay() async {
    final now = DateTime.now();
    final day = await showDatePicker(
      context: context,
      initialDate: _day ?? now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (day != null && mounted) setState(() => _day = day);
  }

  void _save() {
    final l = AppLocalizations.of(context);
    if (_note.text.trim().length < 2 || (_kind == _promise && _day == null)) {
      setState(
        () => problem = _kind == _promise && _day == null
            ? l.clientNeedDay
            : l.clientNeedNote,
      );
      return;
    }
    save(
      (api) => api.addClientNote(
        widget.clientId,
        kind: _kind,
        note: _note.text,
        promisedOn: _kind == _promise ? _date(_day!) : null,
        requestKey: _key,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final kinds = {
      'information': l.noteInformation,
      _promise: l.notePromise,
      'complain': l.noteComplain,
      'feedback': l.noteFeedback,
      'onu_recovery': l.noteOnu,
      'other': l.noteOther,
    };
    return _FormPage(
      title: '${l.clientNote} · ${widget.clientName}',
      problem: problem,
      children: [
        DropdownButtonFormField<String>(
          key: const ValueKey('note-kind'),
          initialValue: _kind,
          isExpanded: true,
          decoration: InputDecoration(labelText: l.noteKind),
          items: [
            for (final MapEntry(:key, :value) in kinds.entries)
              DropdownMenuItem(value: key, child: Text(value)),
          ],
          onChanged: busy ? null : (v) => setState(() => _kind = v ?? _kind),
        ),
        if (_kind == _promise)
          OutlinedButton.icon(
            key: const ValueKey('note-day'),
            onPressed: busy ? null : _pickDay,
            icon: const Icon(Icons.event_outlined),
            label: Text(_day == null ? l.notePromise : _date(_day!)),
          ),
        TextField(
          key: const ValueKey('note-text'),
          controller: _note,
          enabled: !busy,
          minLines: 3,
          maxLines: 6,
          maxLength: 500,
          decoration: InputDecoration(labelText: l.clientNote),
        ),
        FilledButton(
          key: const ValueKey('note-save'),
          onPressed: busy ? null : _save,
          child: Text(l.workOk),
        ),
      ],
    );
  }
}

class ClientSmsScreen extends ConsumerStatefulWidget {
  const ClientSmsScreen({
    super.key,
    required this.clientId,
    required this.clientName,
    this.phone,
  });

  final int clientId;
  final String clientName;
  final String? phone;

  @override
  ConsumerState<ClientSmsScreen> createState() => _ClientSmsScreenState();
}

class _ClientSmsScreenState extends ConsumerState<ClientSmsScreen>
    with _Saves {
  String _key = newRequestKey();
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return _FormPage(
      title: '${l.clientSms} · ${widget.clientName}',
      problem: problem,
      children: [
        InfoRow(l.mobile, widget.phone),
        TextField(
          key: const ValueKey('sms-text'),
          controller: _text,
          enabled: !busy,
          minLines: 3,
          maxLines: 8,
          maxLength: 640,
          // Other words are another SMS.
          onChanged: (_) => setState(() => _key = newRequestKey()),
          decoration: InputDecoration(labelText: l.clientSmsText),
        ),
        FilledButton.icon(
          key: const ValueKey('sms-send'),
          onPressed: busy || _text.text.trim().isEmpty
              ? null
              : () => save(
                  (api) => api.sendClientSms(
                    widget.clientId,
                    message: _text.text,
                    requestKey: _key,
                  ),
                ),
          icon: const Icon(Icons.send_outlined),
          label: Text(l.clientSmsSend),
        ),
      ],
    );
  }
}

class _FormPage extends StatelessWidget {
  const _FormPage({
    required this.title,
    required this.children,
    required this.problem,
  });

  final String title;
  final String? problem;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (problem != null) MessageBanner(problem!, tone: BannerTone.error),
        for (final child in children) ...[child, const SizedBox(height: 12)],
      ],
    ),
  );
}

class ClientHistoryScreen extends ConsumerStatefulWidget {
  const ClientHistoryScreen({
    super.key,
    required this.clientId,
    required this.clientName,
  });

  final int clientId;
  final String clientName;

  @override
  ConsumerState<ClientHistoryScreen> createState() =>
      _ClientHistoryScreenState();
}

class _ClientHistoryScreenState extends ConsumerState<ClientHistoryScreen> {
  String _tab = 'account';
  List<String> _tabs = const ['account'];
  List<HistoryLine>? _lines;
  Object? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    if (!mounted) return;
    final tab = _tab;
    final lang = Localizations.localeOf(context).languageCode;
    try {
      final page = await ref
          .read(apiProvider)
          .clientHistory(widget.clientId, tab: tab, lang: lang);
      if (!mounted || tab != _tab) return;
      setState(() {
        _tabs = page.tabs;
        _lines = page.lines;
        _error = null;
      });
    } catch (e) {
      if (mounted && tab == _tab) setState(() => _error = e);
    }
  }

  String _label(AppLocalizations l, String tab) => switch (tab) {
    'account' => l.historyAccount,
    'notes' => l.clientNote,
    'sms' => l.clientSms,
    'activity' => l.historyActivity,
    _ => tab,
  };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lines = _lines;
    return Scaffold(
      appBar: AppBar(title: Text('${l.clientHistory} · ${widget.clientName}')),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          key: const ValueKey('client-history'),
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            Wrap(
              spacing: 8,
              children: [
                for (final tab in _tabs)
                  ChoiceChip(
                    key: ValueKey('history-$tab'),
                    label: Text(_label(l, tab)),
                    selected: tab == _tab,
                    onSelected: (_) {
                      setState(() {
                        _tab = tab;
                        _lines = null;
                        _error = null;
                      });
                      _load();
                    },
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (_error != null)
              MessageBanner(
                errorText(l, _error!, l.errGeneric),
                tone: BannerTone.error,
              )
            else if (lines == null)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (lines.isEmpty)
              MessageBanner(l.historyEmpty),
            for (final line in lines ?? const <HistoryLine>[])
              _HistoryCard(line: line),
          ],
        ),
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({required this.line});
  final HistoryLine line;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final amount = line.amount;
    final about = [
      line.detail,
      line.status,
      line.by,
      line.when,
    ].whereType<String>().where((t) => t.isNotEmpty).join(' · ');
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(line.title ?? '—', style: theme.textTheme.titleSmall),
                  const SizedBox(height: 2),
                  Text(about, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
            if (amount != null) ...[
              const SizedBox(width: 8),
              Text(
                '${amount > 0 ? '+' : ''}${taka(amount)}',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: amount < 0
                      ? theme.colorScheme.error
                      : theme.colorScheme.primary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
