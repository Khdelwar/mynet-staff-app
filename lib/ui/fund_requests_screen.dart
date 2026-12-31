import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/collection.dart';
import '../api/fund.dart';
import '../api/staff_api.dart';
import '../l10n/app_localizations.dart';
import '../state/providers.dart';
import 'collection_screen.dart';
import 'common.dart';
import 'erp_shell.dart';

/// STF-12: the ERP's "Fund request / send". Nothing moves until the named
/// person accepts; the ERP checks who may decide, the ledger and the balance.
class FundRequestsScreen extends ConsumerStatefulWidget {
  const FundRequestsScreen({super.key});

  @override
  ConsumerState<FundRequestsScreen> createState() => _FundRequestsScreenState();
}

class _FundRequestsScreenState extends ConsumerState<FundRequestsScreen> {
  String _tab = 'mine';
  FundRequestPage? _page;
  List<FundRequestItem> _items = const [];
  Object? _error;
  bool _loading = true;
  bool _busy = false;
  int _call = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({int page = 1}) async {
    final call = ++_call;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await ref
          .read(apiProvider)
          .fundRequests(tab: _tab, page: page);
      if (!mounted || call != _call) return;
      setState(() {
        _page = result;
        _items = page == 1 ? result.requests : [..._items, ...result.requests];
        _loading = false;
      });
    } catch (e) {
      if (e is ApiException && e.status == 403) {
        ref.read(authProvider.notifier).refreshProfile().catchError((_) {});
      }
      if (!mounted || call != _call) return;
      setState(() {
        _loading = false;
        _error = e;
      });
    }
  }

  void _show(String tab) {
    setState(() {
      _tab = tab;
      _items = const [];
    });
    _load();
  }

  Future<void> _run(Future<void> Function(StaffApi api) call) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      await call(ref.read(apiProvider));
      messenger.showSnackBar(successSnack(l.workSaved));
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text(errorText(l, e, l.errGeneric))),
      );
    }
    if (!mounted) return;
    setState(() => _busy = false);
    // Also after an error: it may have been decided on another phone.
    await _load();
  }

  Future<void> _accept(FundRequestItem item) async {
    final answer = await showDialog<_Decision>(
      context: context,
      builder: (_) => _DecisionDialog(
        item: item,
        accept: true,
        ledgers: _page?.ledgers ?? const [],
      ),
    );
    if (answer == null || !mounted) return;
    await _run(
      (api) => api.acceptFundRequest(
        item.id,
        amount: answer.amount!,
        ledgerId: answer.ledgerId,
        note: answer.note,
      ),
    );
  }

  Future<void> _reject(FundRequestItem item) async {
    final answer = await showDialog<_Decision>(
      context: context,
      builder: (_) => _DecisionDialog(item: item, accept: false),
    );
    if (answer == null || !mounted) return;
    await _run((api) => api.rejectFundRequest(item.id, note: answer.note));
  }

  Future<void> _create() async {
    final page = _page;
    if (page == null) return;
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) =>
            FundRequestFormScreen(people: page.people, ledgers: page.ledgers),
      ),
    );
    if (saved == true && mounted) _show('sent');
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final page = _page;
    return ErpScaffold(
      pageId: 'fund_requests',
      floatingActionButton: page != null && page.canCreate
          ? FloatingActionButton.extended(
              key: const ValueKey('fund-new'),
              onPressed: _create,
              icon: const Icon(Icons.add),
              label: Text(l.fundNew),
            )
          : null,
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          key: const ValueKey('fund-requests'),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          children: [
            const PageHead('fund_requests'),
            Align(
              alignment: Alignment.centerLeft,
              child: SegmentTabs<String>(
                keyPrefix: 'fund-tab',
                tabs: [
                  (
                    'mine',
                    l.fundTabMine,
                    page != null && page.waiting > 0 ? page.waiting : null,
                  ),
                  ('sent', l.fundTabSent, null),
                ],
                selected: _tab,
                onSelected: _show,
              ),
            ),
            const SizedBox(height: 12),
            if (_error != null)
              MessageBanner(
                errorText(l, _error!, l.errGeneric),
                tone: BannerTone.error,
              )
            else if (!_loading && _items.isEmpty)
              MessageBanner(l.fundEmpty),
            for (final item in _items) _card(l, item),
            if (_loading)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (page != null && page.page < page.lastPage)
              TextButton(
                key: const ValueKey('fund-more'),
                onPressed: () => _load(page: page.page + 1),
                child: Text(l.fundMore),
              ),
          ],
        ),
      ),
    );
  }

  Widget _card(AppLocalizations l, FundRequestItem item) {
    final amount = item.amount == null ? '—' : groupAmount(item.amount!);
    final other = (item.madeByMe ? item.to : item.from) ?? '—';
    final headline = switch ((item.madeByMe, item.isSend)) {
      (true, true) => l.fundYouSent(amount, other),
      (true, false) => l.fundYouAsked(amount, other),
      (false, true) => l.fundSendsYou(amount, other),
      (false, false) => l.fundAsksYou(amount, other),
    };
    return Card(
      key: ValueKey('fund-${item.id}'),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(headline, style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 4),
            Text(_status(l, item)),
            if (item.note != null) Text(item.note!),
            if (item.decisionNote != null)
              Text('${l.fundReason}: ${item.decisionNote}'),
            if (item.canDecide) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      key: ValueKey('fund-reject-${item.id}'),
                      onPressed: _busy ? null : () => _reject(item),
                      child: Text(l.approvalsReject),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton(
                      key: ValueKey('fund-accept-${item.id}'),
                      onPressed: _busy ? null : () => _accept(item),
                      child: Text(l.fundAccept),
                    ),
                  ),
                ],
              ),
            ],
            if (item.canCancel) ...[
              const SizedBox(height: 8),
              OutlinedButton(
                key: ValueKey('fund-cancel-${item.id}'),
                onPressed: _busy
                    ? null
                    : () => _run((api) => api.cancelFundRequest(item.id)),
                child: Text(l.fundTakeBack),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _status(AppLocalizations l, FundRequestItem item) =>
      switch (item.status) {
        'pending' => l.fundPending,
        'approved' => l.fundApproved,
        'partial' => l.fundPartial(shownAmount(item.acceptedAmount)),
        'rejected' => l.fundRejected,
        'cancelled' => l.fundCancelled,
        _ => item.status ?? '—',
      };
}

class _Decision {
  const _Decision({this.amount, this.ledgerId, this.note = ''});

  final num? amount;
  final int? ledgerId;
  final String note;
}

/// Accept (all or part; an owner chooses the ledger) or reject (why).
class _DecisionDialog extends StatefulWidget {
  const _DecisionDialog({
    required this.item,
    required this.accept,
    this.ledgers = const [],
  });

  final FundRequestItem item;
  final bool accept;
  final List<FundChoice> ledgers;

  @override
  State<_DecisionDialog> createState() => _DecisionDialogState();
}

class _DecisionDialogState extends State<_DecisionDialog> {
  late final _amount = TextEditingController(
    text: widget.item.amount == null ? '' : shownAmount(widget.item.amount),
  );
  final _note = TextEditingController();
  int? _ledger;
  String? _problem;

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  void _ok() {
    final l = AppLocalizations.of(context);
    final note = _note.text.trim();
    if (!widget.accept) {
      if (note.isEmpty) {
        setState(() => _problem = l.approvalsRejectNote);
        return;
      }
      Navigator.of(context).pop(_Decision(note: note));
      return;
    }
    final amount = num.tryParse(_amount.text.trim());
    if (amount == null || amount <= 0) {
      setState(() => _problem = l.fundNeedAmount);
      return;
    }
    if (widget.ledgers.isNotEmpty && _ledger == null) {
      setState(() => _problem = l.fundNeedLedger);
      return;
    }
    Navigator.of(context)
        .pop(_Decision(amount: amount, ledgerId: _ledger, note: note));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.accept ? l.fundAccept : l.approvalsReject),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_problem != null)
              MessageBanner(_problem!, tone: BannerTone.error),
            if (widget.accept) ...[
              TextField(
                key: const ValueKey('fund-accept-amount'),
                controller: _amount,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(labelText: l.approvalsAcceptAmount),
              ),
              const SizedBox(height: 12),
              if (widget.ledgers.isNotEmpty) ...[
                _LedgerPicker(
                  label: widget.item.isSend
                      ? l.fundLedgerInto
                      : l.fundLedgerFrom,
                  ledgers: widget.ledgers,
                  value: _ledger,
                  onChanged: (v) => setState(() => _ledger = v),
                ),
                const SizedBox(height: 12),
              ],
            ],
            TextField(
              key: const ValueKey('fund-decision-note'),
              controller: _note,
              maxLength: 1000,
              decoration: InputDecoration(
                labelText: widget.accept
                    ? l.workNoteOptional
                    : l.approvalsRejectNote,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l.cancel),
        ),
        FilledButton(
          key: const ValueKey('fund-decision-ok'),
          onPressed: _ok,
          child: Text(l.workOk),
        ),
      ],
    );
  }
}

class _LedgerPicker extends StatelessWidget {
  const _LedgerPicker({
    required this.label,
    required this.ledgers,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final List<FundChoice> ledgers;
  final int? value;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) => DropdownButtonFormField<int>(
    key: const ValueKey('fund-ledger'),
    initialValue: value,
    isExpanded: true,
    decoration: InputDecoration(labelText: label),
    items: [
      for (final ledger in ledgers)
        DropdownMenuItem(value: ledger.id, child: Text(ledger.name)),
    ],
    onChanged: onChanged,
  );
}

/// Ask one person for money, or send it to them.
class FundRequestFormScreen extends ConsumerStatefulWidget {
  const FundRequestFormScreen({
    super.key,
    required this.people,
    required this.ledgers,
  });

  final List<FundChoice> people;
  final List<FundChoice> ledgers;

  @override
  ConsumerState<FundRequestFormScreen> createState() =>
      _FundRequestFormScreenState();
}

class _FundRequestFormScreenState extends ConsumerState<FundRequestFormScreen> {
  // One key for this form: a retry after a lost reply never makes two.
  final _key = newRequestKey();
  final _amount = TextEditingController();
  final _note = TextEditingController();
  bool _send = false;
  int? _person;
  int? _ledger;
  bool _busy = false;
  String? _problem;

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    final amount = num.tryParse(_amount.text.trim());
    final person = _person;
    if (person == null || amount == null || amount <= 0) {
      setState(
        () => _problem = person == null ? l.fundNeedPerson : l.fundNeedAmount,
      );
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _busy = true;
      _problem = null;
    });
    try {
      await ref
          .read(apiProvider)
          .createFundRequest(
            send: _send,
            toUserId: person,
            amount: amount,
            note: _note.text,
            ledgerId: _ledger,
            requestKey: _key,
          );
      if (!mounted) return;
      messenger.showSnackBar(successSnack(l.fundSaved));
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _problem = errorText(l, e, l.errGeneric);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    const gap = SizedBox(height: 12);
    return Scaffold(
      appBar: AppBar(title: Text(l.featureFund)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          MessageBanner(l.fundHelp),
          if (_problem != null)
            MessageBanner(_problem!, tone: BannerTone.error),
          gap,
          SegmentedButton<bool>(
            segments: [
              ButtonSegment(value: false, label: Text(l.fundAsk)),
              ButtonSegment(value: true, label: Text(l.fundSend)),
            ],
            selected: {_send},
            onSelectionChanged: _busy
                ? null
                : (value) => setState(() => _send = value.first),
          ),
          gap,
          DropdownButtonFormField<int>(
            key: const ValueKey('fund-person'),
            initialValue: _person,
            isExpanded: true,
            decoration: InputDecoration(labelText: l.fundPerson),
            items: [
              for (final p in widget.people)
                DropdownMenuItem(value: p.id, child: Text(p.name)),
            ],
            onChanged: _busy ? null : (v) => setState(() => _person = v),
          ),
          gap,
          TextField(
            key: const ValueKey('fund-amount'),
            controller: _amount,
            enabled: !_busy,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(labelText: l.fundAmount),
          ),
          gap,
          if (widget.ledgers.isNotEmpty) ...[
            _LedgerPicker(
              label: _send ? l.fundLedgerFrom : l.fundLedgerInto,
              ledgers: widget.ledgers,
              value: _ledger,
              onChanged: (v) => setState(() => _ledger = v),
            ),
            gap,
          ],
          TextField(
            key: const ValueKey('fund-note'),
            controller: _note,
            enabled: !_busy,
            maxLength: 1000,
            decoration: InputDecoration(labelText: l.fundNote),
          ),
          gap,
          FilledButton(
            key: const ValueKey('fund-save'),
            onPressed: _busy ? null : _save,
            child: Text(l.fundSubmit),
          ),
        ],
      ),
    );
  }
}
