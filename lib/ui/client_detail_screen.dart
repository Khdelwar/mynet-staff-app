import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../api/models.dart';

import '../api/clients.dart';
import '../api/staff_api.dart';
import '../l10n/app_localizations.dart';
import '../state/providers.dart';
import 'client_work_screens.dart';
import 'clients_screen.dart';
import 'common.dart';
import 'ticket_labels.dart';
import 'support_screens.dart';
import 'theme.dart';
import 'work_screens.dart';

class ClientDetailScreen extends ConsumerStatefulWidget {
  const ClientDetailScreen({super.key, required this.clientId});

  final int clientId;

  @override
  ConsumerState<ClientDetailScreen> createState() => _ClientDetailScreenState();
}

class _ClientDetailScreenState extends ConsumerState<ClientDetailScreen> {
  ClientDetail? _client;
  ClientConnection? _connection;
  Object? _error;
  bool _loading = true;
  bool _checking = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final client = await ref.read(apiProvider).client(widget.clientId);
      if (!mounted) return;
      setState(() {
        _client = client;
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

  Future<void> _connectionCheck() async {
    final l = AppLocalizations.of(context);
    setState(() => _checking = true);
    try {
      final connection = await ref
          .read(apiProvider)
          .clientConnection(widget.clientId);
      if (!mounted) return;
      setState(() {
        _connection = connection;
        _checking = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _checking = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(errorText(l, e, l.errGeneric))));
    }
  }

  /// STF-07: tap to fix phone / address / NID when the ERP allows it.
  Widget _contactRow(
    String label,
    String field,
    String? value,
    ClientDetail client,
  ) {
    if (!client.canUpdate) return InfoRow(label, value);
    final row = Row(
      children: [
        Expanded(child: InfoRow(label, value)),
        const SizedBox(width: 6),
        Icon(
          Icons.edit_outlined,
          size: 16,
          color: Theme.of(context).colorScheme.primary,
        ),
      ],
    );
    return InkWell(
      key: ValueKey('edit-$field'),
      onTap: () async {
        final saved = await editClientContact(
          context,
          ref,
          clientId: widget.clientId,
          field: field,
          label: label,
          current: value,
        );
        if (saved) await _load();
      },
      child: row,
    );
  }

  Future<void> _visit(Widget screen) async {
    final done = await Navigator.of(
      context,
    ).push<bool>(MaterialPageRoute<bool>(builder: (_) => screen));
    if (done == true && mounted) await _load();
  }

  /// The web profile's quick actions; each shows only when the ERP lets this
  /// login do it on this client.
  Widget _actions(AppLocalizations l, ClientDetail client) {
    final row = client.row;
    final id = row.id;
    final name = row.name ?? '';
    final user = ref.watch(authProvider.select((a) => a.user));
    return IconTileGrid(
      children: [
        if (row.phone != null)
          IconTile(
            key: const ValueKey('client-call'),
            icon: Icons.call,
            label: l.ticketCall,
            onTap: () => launchUrl(Uri(scheme: 'tel', path: row.phone)),
          ),
        if (_canRecharge(user))
          IconTile(
            key: const ValueKey('client-recharge'),
            icon: Icons.autorenew,
            label: l.workRecharge,
            section: ErpSection.billing,
            onTap: () =>
                _visit(RechargeScreen(clientId: id, clientName: name)),
          ),
        IconTile(
          key: const ValueKey('client-connection'),
          icon: Icons.wifi_tethering,
          label: l.clientsConnection,
          section: ErpSection.network,
          onTap: _checking ? null : _connectionCheck,
        ),
        if (client.canOpenTicket)
          IconTile(
            key: const ValueKey('client-new-ticket'),
            icon: Icons.add_task,
            label: l.supportNewTicket,
            section: ErpSection.tickets,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => NewTicketScreen(clientId: id, clientName: name),
              ),
            ),
          ),
        if (client.canChangePackage)
          IconTile(
            key: const ValueKey('client-package'),
            icon: Icons.speed,
            label: l.clientPackage,
            section: ErpSection.customers,
            onTap: () =>
                _visit(ChangePackageScreen(clientId: id, clientName: name)),
          ),
        if (client.canDiscount)
          IconTile(
            key: const ValueKey('client-discount'),
            icon: Icons.percent,
            label: l.clientDiscount,
            section: ErpSection.approvals,
            onTap: () => _visit(
              DiscountScreen(
                clientId: id,
                clientName: name,
                current: client.discount,
              ),
            ),
          ),
        if (client.canNote)
          IconTile(
            key: const ValueKey('client-note'),
            icon: Icons.sticky_note_2_outlined,
            label: l.clientNote,
            section: ErpSection.accounts,
            onTap: () =>
                _visit(ClientNoteScreen(clientId: id, clientName: name)),
          ),
        if (client.canSms)
          IconTile(
            key: const ValueKey('client-sms'),
            icon: Icons.sms_outlined,
            label: l.clientSms,
            section: ErpSection.sms,
            onTap: () => _visit(
              ClientSmsScreen(clientId: id, clientName: name, phone: row.phone),
            ),
          ),
        if (client.hasHistory)
          IconTile(
            key: const ValueKey('client-history'),
            icon: Icons.history,
            label: l.clientHistory,
            section: ErpSection.hr,
            onTap: () =>
                _visit(ClientHistoryScreen(clientId: id, clientName: name)),
          ),
      ],
    );
  }

  Widget _summary(AppLocalizations l, ClientRow row) {
    final text = Theme.of(context).textTheme;
    final due = row.due ?? 0;
    return SectionCard(
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(row.code ?? '—', style: text.bodyMedium),
                  const SizedBox(height: 6),
                  if (row.status != null)
                    StatusBadge(
                      clientStatusLabel(l, row.status),
                      tone: clientStatusTone(row.status),
                    ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  due > 0 ? l.clientsDue : l.clientsAdvance,
                  style: text.bodySmall,
                ),
                Text(
                  taka(due > 0 ? due : row.advance),
                  style: text.headlineSmall?.copyWith(
                    color: due > 0 ? Theme.of(context).colorScheme.error : null,
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final client = _client;
    final row = client?.row;
    return Scaffold(
      appBar: AppBar(title: Text(row?.name ?? l.featureClients)),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              key: const ValueKey('client-detail'),
              padding: const EdgeInsets.all(16),
              children: [
                if (_error != null)
                  MessageBanner(
                    errorText(l, _error!, l.errGeneric),
                    tone: BannerTone.error,
                  ),
                if (client != null && row != null) ...[
                  _summary(l, row),
                  _actions(l, client),
                  if (_connection != null) ...[
                    const SizedBox(height: 8),
                    MessageBanner(
                      _connection!.online == true
                          ? l.clientsOnline
                          : l.clientsOffline,
                      tone: _connection!.online == true
                          ? BannerTone.info
                          : BannerTone.warning,
                    ),
                    if (_connection!.disconnects24h != null)
                      Text(l.clientsDisconnects(_connection!.disconnects24h!)),
                  ],
                  SectionCard(
                    children: [
                      InfoRow(l.clientsPackage, row.packageName),
                      InfoRow(l.clientsPrice, taka(row.packagePrice)),
                      InfoRow(l.clientsExpiry, row.expiryDate),
                      if ((client.discount ?? 0) > 0)
                        InfoRow(l.clientDiscount, taka(client.discount)),
                      InfoRow(l.clientsBalance, taka(row.balance)),
                    ],
                  ),
                  SectionCard(
                    children: [
                      _contactRow(l.mobile, 'phone', row.phone, client),
                      _contactRow(
                        l.clientsAddress,
                        'address',
                        row.address,
                        client,
                      ),
                      // The ERP sends the NID only to people who may edit.
                      if (client.canUpdate || client.nid != null)
                        _contactRow(l.clientsNid, 'nid', client.nid, client),
                    ],
                  ),
                  SectionCard(
                    title: l.ticketLine,
                    children: [
                      InfoRow(l.clientsPppoe, client.pppoeUsername),
                      InfoRow(l.clientsPop, client.pop),
                      InfoRow(l.clientsRouter, client.router),
                      InfoRow(l.clientsOnu, client.onuSn),
                      InfoRow(l.clientsRx, erpAmount(client.lastRxDbm)),
                    ],
                  ),
                  if (client.openTickets.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Text(
                      l.clientsOpenTickets,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    for (final ticket in client.openTickets)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(ticket.subject ?? '—'),
                        subtitle: Text(statusLabel(l, ticket.status)),
                      ),
                  ],
                  if (client.recentPayments.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      l.clientsPayments,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    for (final payment in client.recentPayments)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(payment.receiptNo ?? '—'),
                        subtitle: Text(
                          [
                            taka(payment.amount),
                            payment.approvalStatus,
                          ].whereType<String>().join(' · '),
                        ),
                      ),
                  ],
                ],
              ],
            ),
    );
  }
}

/// STF-08: recharge is the web's `clients.recharge|billing.collect`; the ERP
/// checks the client's policy again.
bool _canRecharge(StaffUser? user) =>
    user != null &&
    (user.can('clients.recharge') || user.can('billing.collect'));
