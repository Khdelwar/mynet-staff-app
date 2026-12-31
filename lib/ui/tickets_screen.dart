import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/staff_api.dart';
import '../api/tickets.dart';
import '../l10n/app_localizations.dart';
import '../state/providers.dart';
import 'common.dart';
import 'erp_shell.dart';
import 'theme.dart';
import 'ticket_detail_screen.dart';
import 'ticket_labels.dart';

class TicketListScreen extends ConsumerStatefulWidget {
  const TicketListScreen({super.key});

  @override
  ConsumerState<TicketListScreen> createState() => _TicketListScreenState();
}

class _TicketListScreenState extends ConsumerState<TicketListScreen> {
  final _search = TextEditingController();
  final _tickets = <TicketSummary>[];
  String _status = 'active';
  String _scope = 'mine';
  int _page = 1;
  int _lastPage = 1;
  bool _loading = true;
  Object? _error;

  bool get _canSeeAll {
    final user = ref.read(authProvider).user;
    if (user == null) return false;
    return user.can('tickets.manage') || user.roles.contains('support');
  }

  @override
  void initState() {
    super.initState();
    _load(reset: true);
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load({required bool reset}) async {
    final nextPage = reset ? 1 : _page + 1;
    setState(() {
      _loading = true;
      _error = null;
      if (reset) _tickets.clear();
    });
    try {
      final result = await ref
          .read(apiProvider)
          .tickets(
            scope: _canSeeAll ? _scope : 'mine',
            status: _status,
            q: _search.text,
            page: nextPage,
          );
      if (!mounted) return;
      setState(() {
        _page = result.page;
        _lastPage = result.lastPage;
        _tickets.addAll(result.tickets);
        _loading = false;
      });
    } catch (e) {
      if (e is ApiException && e.status == 403) {
        ref.read(authProvider.notifier).refreshProfile().catchError((_) {});
      }
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e;
      });
    }
  }

  void _setStatus(String status) {
    if (status == _status) return;
    setState(() => _status = status);
    _load(reset: true);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return ErpScaffold(
      pageId: 'tickets',
      body: RefreshIndicator(
        onRefresh: () => _load(reset: true),
        child: ListView(
          key: const ValueKey('tickets'),
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            const PageHead('tickets'),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SegmentTabs<String>(
                      keyPrefix: 'status',
                      tabs: [
                        ('active', l.ticketsActive, null),
                        ('done', l.ticketsDone, null),
                        ('all', l.ticketsAny, null),
                      ],
                      selected: _status,
                      onSelected: _setStatus,
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      key: const ValueKey('ticket-search'),
                      controller: _search,
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        hintText: l.ticketsSearch,
                        suffixIcon: IconButton(
                          onPressed: () => _load(reset: true),
                          icon: const Icon(Icons.search),
                        ),
                      ),
                      onSubmitted: (_) => _load(reset: true),
                    ),
                    if (_canSeeAll) ...[
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: FilterChip(
                          key: const ValueKey('scope-all'),
                          label: Text(
                            _scope == 'all' ? l.ticketsAll : l.ticketsMine,
                          ),
                          selected: _scope == 'all',
                          onSelected: (_) {
                            setState(
                              () => _scope = _scope == 'all' ? 'mine' : 'all',
                            );
                            _load(reset: true);
                          },
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            if (_error != null)
              MessageBanner(
                errorText(l, _error!, l.errGeneric),
                tone: BannerTone.error,
              ),
            if (_tickets.isEmpty && !_loading && _error == null)
              MessageBanner(l.ticketsEmpty),
            if (_tickets.isNotEmpty)
              Panel(
                children: [
                  for (final ticket in _tickets)
                    InkWell(
                      key: ValueKey('ticket-${ticket.id}'),
                      onTap: () async {
                        await Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                TicketDetailScreen(ticketId: ticket.id),
                          ),
                        );
                        if (mounted) _load(reset: true);
                      },
                      child: _TicketRow(ticket: ticket),
                    ),
                ],
              ),
            if (_loading)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              ),
            if (!_loading && _page < _lastPage)
              OutlinedButton(
                onPressed: () => _load(reset: false),
                child: Text(l.loadMore),
              ),
          ],
        ),
      ),
    );
  }
}

class _TicketRow extends StatelessWidget {
  const _TicketRow({required this.ticket});
  final TicketSummary ticket;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final client = ticket.client;
    final about = [
      client?.name,
      client?.code,
      client?.phone,
    ].whereType<String>().join(' · ');
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('#${ticket.id}', style: monoStyle(context)),
                Text(ticket.subject, style: text.titleMedium),
                if (about.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(about, style: text.bodySmall),
                ],
                const SizedBox(height: 8),
                TicketBadges(ticket: ticket),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: ErpColors.slate400),
        ],
      ),
    );
  }
}

/// What matters first: late, how urgent, where it stands.
class TicketBadges extends StatelessWidget {
  const TicketBadges({super.key, required this.ticket});
  final TicketSummary ticket;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        if (ticket.overdue) StatusBadge(l.overdue, tone: BadgeTone.danger),
        if (ticket.priority != null)
          StatusBadge(
            priorityLabel(l, ticket.priority),
            tone: priorityTone(ticket.priority),
          ),
        if (ticket.status != null)
          StatusBadge(
            statusLabel(l, ticket.status),
            tone: statusTone(ticket.status),
          ),
        if (ticket.role == 'helper') StatusBadge(l.roleHelper),
      ],
    );
  }
}
