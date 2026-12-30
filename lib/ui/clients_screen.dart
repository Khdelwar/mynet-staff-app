import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../api/clients.dart';
import '../api/staff_api.dart';
import '../l10n/app_localizations.dart';
import '../state/providers.dart';
import 'client_detail_screen.dart';
import 'common.dart';
import 'erp_shell.dart';
import 'support_screens.dart';
import 'theme.dart';
import 'ticket_labels.dart';
import 'work_screens.dart';

/// What the ERP sent. Display only — the app does not add due and advance.
String erpAmount(num? value) {
  if (value == null) return '—';
  final text = value.toString();
  return text.endsWith('.0') ? text.substring(0, text.length - 2) : text;
}

/// `2027-01-15` as the web shows it: `15-01-2027`.
String erpDate(String? iso) {
  if (iso == null) return '—';
  final day = iso.split('T').first.split('-');
  return day.length == 3 && day.first.length == 4
      ? day.reversed.join('-')
      : iso;
}

class ClientListScreen extends ConsumerStatefulWidget {
  const ClientListScreen({super.key});

  @override
  ConsumerState<ClientListScreen> createState() => _ClientListScreenState();
}

class _ClientListScreenState extends ConsumerState<ClientListScreen> {
  final _search = TextEditingController();
  final _clients = <ClientRow>[];
  int _page = 1;
  int _lastPage = 1;
  int _total = 0;
  bool _loading = true;
  Object? _error;
  Timer? _typing;
  int _asked = 0;

  /// The web list's filters, as the ERP names them.
  Map<String, String> _filters = const {};
  ClientFilterOptions? _options;

  @override
  void initState() {
    super.initState();
    _load(reset: true);
    _loadOptions();
  }

  @override
  void dispose() {
    _typing?.cancel();
    _search.dispose();
    super.dispose();
  }

  Future<void> _loadOptions() async {
    try {
      final lang = ref.read(localeProvider).languageCode;
      final options = await ref.read(apiProvider).clientFilters(lang: lang);
      if (mounted) setState(() => _options = options);
    } catch (_) {
      // An older ERP has no filters: the list still works without them.
    }
  }

  Future<void> _load({required bool reset}) async {
    final next = reset ? 1 : _page + 1;
    final ask = ++_asked;
    setState(() {
      _loading = true;
      _error = null;
      if (reset) _clients.clear();
    });
    try {
      final result = await ref
          .read(apiProvider)
          .clients(q: _search.text, filters: _filters, page: next);
      // A newer search was typed meanwhile: keep only its answer.
      if (!mounted || ask != _asked) return;
      setState(() {
        _page = result.page;
        _lastPage = result.lastPage;
        _total = result.total;
        if (reset) _clients.clear();
        _clients.addAll(result.clients);
        _loading = false;
      });
    } catch (e) {
      if (e is ApiException && e.status == 403) {
        ref.read(authProvider.notifier).refreshProfile().catchError((_) {});
      }
      if (!mounted || ask != _asked) return;
      setState(() {
        _loading = false;
        _error = e;
      });
    }
  }

  /// As the web: results follow the typing (from 2 letters).
  void _typed(String text) {
    _typing?.cancel();
    final q = text.trim();
    if (q.isNotEmpty && q.length < 2) return;
    _typing = Timer(
      const Duration(milliseconds: 350),
      () => _load(reset: true),
    );
  }

  /// As the web's Enter: an exact client ID / PPPoE opens that client.
  Future<void> _submitted(String text) async {
    _typing?.cancel();
    final q = text.trim();
    if (q.length >= 2) {
      try {
        final hit = await ref.read(apiProvider).clientSuggest(q);
        if (!mounted) return;
        if (hit.exactId != null) {
          _open(hit.exactId!);
          return;
        }
      } catch (_) {
        // Fall back to the list.
      }
    }
    if (mounted) await _load(reset: true);
  }

  void _open(int id) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => ClientDetailScreen(clientId: id)),
    );
  }

  int get _filterCount => _filters.entries
      .where(
        (e) => e.value.isNotEmpty && e.key != 'sort' && e.key != 'sort_dir',
      )
      .length;

  Future<void> _openFilters() async {
    final options = _options;
    if (options == null) return;
    final picked = await showModalBottomSheet<Map<String, String>>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => ClientFilterSheet(options: options, initial: _filters),
    );
    if (picked == null || !mounted) return;
    setState(() => _filters = picked);
    await _load(reset: true);
  }

  /// The web's phone row: name and status, the code line, package and expiry
  /// against the balance, then the buttons.
  Widget _row(AppLocalizations l, ClientRow client, bool canRecharge) {
    final theme = Theme.of(context);
    final small = theme.textTheme.bodySmall?.copyWith(
      color: ErpColors.slate600,
    );
    final raw = client.displayStatus;
    // The ERP's own words for the status when it sent them.
    final sent = _options?.statusLabel(raw);
    final status = sent == null || sent == raw
        ? clientStatusLabel(l, raw)
        : sent;
    final balance = client.balance;
    final phone = client.phone;
    return InkWell(
      key: ValueKey('client-${client.id}'),
      onTap: () => _open(client.id),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          if (client.seenOnline == true)
                            const Padding(
                              padding: EdgeInsets.only(right: 6),
                              child: Icon(
                                Icons.circle,
                                size: 9,
                                color: ErpColors.accent600,
                              ),
                            ),
                          Flexible(
                            child: Text(
                              client.name ?? client.code ?? '—',
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: ErpColors.slate900,
                                fontSize: 15,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Text(
                        [
                          client.code,
                          if (client.pppoe != client.code) client.pppoe,
                        ].whereType<String>().join(' · '),
                        style: monoStyle(context),
                      ),
                    ],
                  ),
                ),
                if (client.isVip) ...[
                  const SizedBox(width: 6),
                  const StatusBadge('VIP', tone: BadgeTone.info),
                ],
                if (status.isNotEmpty) ...[
                  const SizedBox(width: 6),
                  StatusBadge(status, tone: clientStatusTone(client.status)),
                ],
              ],
            ),
            const SizedBox(height: 6),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        [
                          client.packageName,
                          if (client.packagePrice != null)
                            taka(client.packagePrice),
                          client.pop,
                        ].whereType<String>().join(' · '),
                        style: small,
                      ),
                      if (client.expiryDate != null)
                        Text.rich(
                          TextSpan(
                            text: '${l.clientsExpiry} ',
                            children: [
                              TextSpan(
                                text: erpDate(client.expiryDate),
                                style: client.status == 'expired'
                                    ? TextStyle(color: theme.colorScheme.error)
                                    : null,
                              ),
                            ],
                          ),
                          style: small,
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(l.clientsBalance, style: theme.textTheme.bodySmall),
                    Text(
                      taka(balance),
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: (balance ?? 0) < 0
                            ? theme.colorScheme.error
                            : ErpColors.slate600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                if (canRecharge) ...[
                  Expanded(
                    child: FilledButton(
                      key: ValueKey('row-recharge-${client.id}'),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 42),
                      ),
                      onPressed: () => _recharge(client),
                      child: Text(l.workRecharge),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                if (phone != null) ...[
                  SoftButton(
                    label: l.ticketCall,
                    onPressed: () => launchUrl(Uri(scheme: 'tel', path: phone)),
                  ),
                  const SizedBox(width: 8),
                ],
                SoftButton(
                  label: l.clientProfile,
                  onPressed: () => _open(client.id),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _recharge(ClientRow client) async {
    final done = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) =>
            RechargeScreen(clientId: client.id, clientName: client.name ?? ''),
      ),
    );
    if (done == true && mounted) await _load(reset: true);
  }

  Future<void> _new() async {
    final made = await Navigator.of(context)
        .push<bool>(MaterialPageRoute(builder: (_) => const NewClientScreen()));
    if (made == true && mounted) await _load(reset: true);
  }

  void _setDirectory(String value) {
    setState(() {
      _filters = {
        for (final e in _filters.entries)
          if (e.key != 'directory') e.key: e.value,
        if (value != 'all') 'directory': value,
      };
    });
    _load(reset: true);
  }

  /// The web's tabs, search field and filter button on one card.
  Widget _tools(AppLocalizations l) {
    final options = _options;
    final count = _filterCount;
    final picked = _filters['directory'] ?? '';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (options != null && options.directories.isNotEmpty) ...[
              SegmentTabs<String>(
                keyPrefix: 'directory',
                tabs: [
                  for (final d in options.directories)
                    (d.value, d.label, options.directoryCounts[d.value]),
                ],
                selected: picked.isEmpty ? 'all' : picked,
                onSelected: _setDirectory,
              ),
              const SizedBox(height: 8),
            ],
            Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const ValueKey('client-search'),
                    controller: _search,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: l.clientsSearch,
                      suffixIcon: _search.text.isEmpty
                          ? null
                          : IconButton(
                              key: const ValueKey('client-search-clear'),
                              onPressed: () {
                                _search.clear();
                                setState(() {});
                                _load(reset: true);
                              },
                              icon: const Icon(Icons.close),
                            ),
                    ),
                    onChanged: (text) {
                      setState(() {});
                      _typed(text);
                    },
                    onSubmitted: _submitted,
                  ),
                ),
                if (options != null) ...[
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    key: const ValueKey('client-filters'),
                    onPressed: _openFilters,
                    style: OutlinedButton.styleFrom(
                      backgroundColor: ErpColors.accent50,
                      foregroundColor: ErpColors.accent800,
                      side: const BorderSide(color: ErpColors.accent600),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                    ),
                    icon: const Icon(Icons.filter_alt_outlined, size: 18),
                    label: Text(
                      count > 0 ? '${l.clientsFilter} $count' : l.clientsFilter,
                    ),
                  ),
                ],
              ],
            ),
            if (count > 0)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  key: const ValueKey('client-filters-clear'),
                  onPressed: () {
                    setState(() => _filters = const {});
                    _load(reset: true);
                  },
                  icon: const Icon(Icons.filter_alt_off_outlined, size: 18),
                  label: Text(
                    '${l.clientsFilter} ($count) · ${l.clientsClear}',
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final user = ref.watch(authProvider.select((a) => a.user));
    final canRecharge = user?.mayRecharge ?? false;
    return ErpScaffold(
      pageId: 'clients',
      body: RefreshIndicator(
        onRefresh: () => _load(reset: true),
        child: ListView(
          key: const ValueKey('clients'),
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            PageHead(
              'clients',
              children: [
                Row(
                  children: [
                    Expanded(
                      child: !_loading || _clients.isNotEmpty
                          ? Text(
                              l.clientsTotal(_total),
                              key: const ValueKey('clients-total'),
                              style: Theme.of(context).textTheme.titleSmall,
                            )
                          : const SizedBox.shrink(),
                    ),
                    if (user?.can('clients.create') ?? false)
                      FilledButton(
                        key: const ValueKey('new-client'),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 38),
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                        ),
                        onPressed: _new,
                        child: Text('+ ${l.supportNewClient}'),
                      ),
                  ],
                ),
              ],
            ),
            _tools(l),
            if (_error != null)
              MessageBanner(
                errorText(l, _error!, l.errGeneric),
                tone: BannerTone.error,
              ),
            if (_clients.isEmpty && !_loading && _error == null)
              MessageBanner(l.clientsEmpty),
            if (_clients.isNotEmpty)
              Panel(
                children: [
                  for (final client in _clients) _row(l, client, canRecharge),
                ],
              ),
            if (_loading)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              ),
            if (!_loading && _page < _lastPage)
              OutlinedButton(
                key: const ValueKey('clients-more'),
                onPressed: () => _load(reset: false),
                child: Text(l.clientsMore),
              ),
          ],
        ),
      ),
    );
  }
}

/// The web client list's filters (choices and labels from the ERP).
class ClientFilterSheet extends StatefulWidget {
  const ClientFilterSheet({
    super.key,
    required this.options,
    required this.initial,
  });

  final ClientFilterOptions options;
  final Map<String, String> initial;

  @override
  State<ClientFilterSheet> createState() => _ClientFilterSheetState();
}

class _ClientFilterSheetState extends State<ClientFilterSheet> {
  late final Map<String, String> _picked = {...widget.initial};

  Widget _choice(
    String key,
    String label,
    List<FilterOption> options, {
    bool any = true,
  }) {
    if (options.isEmpty) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    final current = _picked[key] ?? '';
    final known = options.any((o) => o.value == current);
    // Without "any", nothing picked means the ERP's default (the first).
    final shown = known ? current : (any ? '' : options.first.value);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<String>(
        key: ValueKey('filter-$key'),
        initialValue: shown,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        items: [
          if (any) DropdownMenuItem(value: '', child: Text(l.clientsAny)),
          for (final o in options)
            DropdownMenuItem(value: o.value, child: Text(o.label)),
        ],
        onChanged: (value) => setState(() {
          _picked[key] = value ?? '';
          // A router belongs to a POP: a new POP clears the router.
          if (key == 'pop_id') _picked.remove('router_id');
        }),
      ),
    );
  }

  String _sortLabel(AppLocalizations l, String sort) => switch (sort) {
    'id' => l.clientsSortNewest,
    'name' => l.clientsSortName,
    'client_id' => l.clientsSortClientId,
    'package' => l.clientsSortPackage,
    'expiry' => l.clientsSortExpiry,
    'status' => l.clientsSortStatus,
    _ => sort,
  };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final o = widget.options;
    final pop = _picked['pop_id'] ?? '';
    final routers = [
      for (final (router, popId) in o.routers)
        if (pop.isEmpty || popId == pop) router,
    ];
    final directories = o.directories.isEmpty
        ? const <FilterOption>[]
        : o.directories;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        children: [
          Text(l.clientsFilter, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          if (directories.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final d in directories)
                    ChoiceChip(
                      key: ValueKey('filter-directory-${d.value}'),
                      label: Text(d.label),
                      selected: (_picked['directory'] ?? 'all').isEmpty
                          ? d.value == 'all'
                          : (_picked['directory'] ?? 'all') == d.value,
                      onSelected: (_) => setState(
                        () => _picked['directory'] = d.value == 'all'
                            ? ''
                            : d.value,
                      ),
                    ),
                ],
              ),
            ),
          _choice('status', l.clientsFilterStatus, o.statuses),
          _choice('pop_id', 'POP', o.pops),
          _choice('zone_id', l.clientsFilterZone, o.zones),
          _choice('router_id', l.clientsFilterRouter, routers),
          _choice('package_id', l.clientsFilterPackage, o.packages),
          _choice('reseller_id', l.clientsFilterReseller, o.resellers),
          _choice('billing_policy', l.clientsFilterPolicy, o.billingPolicies),
          _choice('client_type', l.clientsFilterType, o.clientTypes),
          if (o.sorts.isNotEmpty) ...[
            _choice('sort', l.clientsSort, [
              for (final s in o.sorts) FilterOption(s, _sortLabel(l, s)),
            ], any: false),
            _choice('sort_dir', l.clientsSortOrder, [
              FilterOption('desc', l.clientsSortDesc),
              FilterOption('asc', l.clientsSortAsc),
            ], any: false),
          ],
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  key: const ValueKey('filter-clear'),
                  onPressed: () =>
                      Navigator.of(context).pop(<String, String>{}),
                  child: Text(l.clientsClear),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  key: const ValueKey('filter-apply'),
                  onPressed: () => Navigator.of(context).pop({
                    for (final e in _picked.entries)
                      if (e.value.isNotEmpty) e.key: e.value,
                  }),
                  child: Text(l.clientsApply),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
