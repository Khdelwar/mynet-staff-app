import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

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
    final done = await Navigator.of(context)
        .push<bool>(MaterialPageRoute<bool>(builder: (_) => screen));
    if (done == true && mounted) await _load();
  }

  /// Name, status and code, as the head of the web profile.
  Widget _head(AppLocalizations l, ClientDetail client) {
    final row = client.row;
    final text = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Initial(row.name ?? row.code ?? '', size: 48),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(row.name ?? '—', style: text.titleLarge),
                      if (row.status != null)
                        StatusBadge(
                          clientStatusLabel(l, row.status),
                          tone: clientStatusTone(row.status),
                        ),
                      if (row.isVip)
                        const StatusBadge('VIP', tone: BadgeTone.info),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(row.code ?? '—', style: monoStyle(context)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// "No internet? Check": the web's line check, with what the ERP last saw.
  Widget _lineCheck(AppLocalizations l) {
    final text = Theme.of(context).textTheme;
    final found = _connection;
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            color: ErpColors.slate50,
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.clientLineTitle, style: text.bodySmall),
                Text(
                  found == null
                      ? l.clientLineHint
                      : found.online == true
                      ? l.clientsOnline
                      : l.clientsOffline,
                  style: text.titleMedium?.copyWith(
                    color: found == null
                        ? null
                        : found.online == true
                        ? ErpColors.accent700
                        : ErpColors.rose700,
                  ),
                ),
                if (found?.disconnects24h != null)
                  Text(
                    l.clientsDisconnects(found!.disconnects24h!),
                    style: text.bodySmall,
                  ),
              ],
            ),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Align(
              alignment: Alignment.centerLeft,
              child: FilledButton(
                key: const ValueKey('client-connection'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 42),
                  backgroundColor: ErpColors.rose600,
                ),
                onPressed: _checking ? null : _connectionCheck,
                child: Text(l.clientLineCheck),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// One line of the billing card; "Change" only where the ERP allows it.
  Widget _billLine(
    String label,
    String value, {
    String? note,
    Color? color,
    Key? changeKey,
    VoidCallback? onChange,
  }) {
    final text = Theme.of(context).textTheme;
    final l = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 9, 12, 9),
      child: Row(
        children: [
          SizedBox(width: 82, child: Text(label, style: text.bodySmall)),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: text.titleSmall?.copyWith(color: color)),
                if (note != null) Text(note, style: text.bodySmall),
              ],
            ),
          ),
          if (onChange != null)
            OutlinedButton.icon(
              key: changeKey,
              onPressed: onChange,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, 36),
                padding: const EdgeInsets.symmetric(horizontal: 10),
                foregroundColor: ErpColors.accent700,
                side: const BorderSide(color: ErpColors.slate200),
                textStyle: text.labelMedium,
              ),
              icon: const Icon(Icons.edit_outlined, size: 15),
              label: Text(l.clientChange),
            ),
        ],
      ),
    );
  }

  Widget _billing(AppLocalizations l, ClientDetail client) {
    final row = client.row;
    final id = row.id;
    final name = row.name ?? '';
    final text = Theme.of(context).textTheme;
    final balance = row.balance;
    final canRecharge =
        ref.watch(authProvider.select((a) => a.user))?.mayRecharge ?? false;
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.clientsExpiry, style: text.bodySmall),
                Text(
                  erpDate(row.expiryDate),
                  style: text.headlineSmall?.copyWith(
                    color: row.status == 'expired' ? ErpColors.rose700 : null,
                  ),
                ),
              ],
            ),
          ),
          const Divider(),
          _billLine(
            l.clientsBalance,
            taka(balance),
            color: (balance ?? 0) < 0 ? ErpColors.rose700 : null,
          ),
          const Divider(),
          _billLine(
            l.clientsPackage,
            row.packageName ?? '—',
            note: row.packagePrice == null ? null : taka(row.packagePrice),
            changeKey: const ValueKey('client-package'),
            onChange: client.canChangePackage
                ? () => _visit(
                    ChangePackageScreen(clientId: id, clientName: name),
                  )
                : null,
          ),
          if (client.canDiscount || (client.discount ?? 0) > 0) ...[
            const Divider(),
            _billLine(
              l.clientDiscount,
              taka(client.discount ?? 0),
              changeKey: const ValueKey('client-discount'),
              onChange: client.canDiscount
                  ? () => _visit(
                      DiscountScreen(
                        clientId: id,
                        clientName: name,
                        current: client.discount,
                      ),
                    )
                  : null,
            ),
          ],
          if (canRecharge) ...[
            const Divider(),
            Padding(
              padding: const EdgeInsets.all(12),
              child: FilledButton(
                key: const ValueKey('client-recharge'),
                onPressed: () =>
                    _visit(RechargeScreen(clientId: id, clientName: name)),
                child: Text('৳ ${l.workRecharge}'),
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// The web profile's action chips, by group; each shows only when the ERP
  /// lets this login do it on this client.
  Widget _actions(AppLocalizations l, ClientDetail client) {
    final row = client.row;
    final id = row.id;
    final name = row.name ?? '';
    final groups = <(String, List<Widget>)>[
      (
        l.clientGroupBilling,
        [
          if (client.hasHistory)
            _ActionChip(
              key: const ValueKey('client-history'),
              icon: Icons.history,
              color: ErpSection.customers.strong,
              label: l.clientHistory,
              onTap: () =>
                  _visit(ClientHistoryScreen(clientId: id, clientName: name)),
            ),
        ],
      ),
      (
        l.clientGroupSupport,
        [
          if (row.phone != null)
            _ActionChip(
              key: const ValueKey('client-call'),
              icon: Icons.call_outlined,
              color: ErpColors.accent700,
              label: l.ticketCall,
              onTap: () => launchUrl(Uri(scheme: 'tel', path: row.phone)),
            ),
          if (client.canOpenTicket)
            _ActionChip(
              key: const ValueKey('client-new-ticket'),
              icon: Icons.confirmation_number_outlined,
              color: ErpSection.tickets.strong,
              label: l.supportNewTicket,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      NewTicketScreen(clientId: id, clientName: name),
                ),
              ),
            ),
          if (client.canSms)
            _ActionChip(
              key: const ValueKey('client-sms'),
              icon: Icons.sms_outlined,
              color: ErpSection.sms.strong,
              label: l.clientSms,
              onTap: () => _visit(
                ClientSmsScreen(
                  clientId: id,
                  clientName: name,
                  phone: row.phone,
                ),
              ),
            ),
          if (client.canNote)
            _ActionChip(
              key: const ValueKey('client-note'),
              icon: Icons.edit_note,
              color: ErpColors.slate600,
              label: l.clientNote,
              onTap: () =>
                  _visit(ClientNoteScreen(clientId: id, clientName: name)),
            ),
        ],
      ),
    ];
    final shown = [
      for (final g in groups)
        if (g.$2.isNotEmpty) g,
    ];
    if (shown.isEmpty) return const SizedBox.shrink();
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, (title, chips)) in shown.indexed) ...[
              if (i > 0) const SizedBox(height: 12),
              Text(title, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 6),
              Wrap(spacing: 8, runSpacing: 8, children: chips),
            ],
          ],
        ),
      ),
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
                  _head(l, client),
                  _lineCheck(l),
                  _billing(l, client),
                  _actions(l, client),
                  FoldCard(
                    title: l.clientContact,
                    icon: Icons.person_outline,
                    section: ErpSection.customers,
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
                  FoldCard(
                    title: l.ticketLine,
                    icon: Icons.wifi_tethering,
                    section: ErpSection.network,
                    children: [
                      InfoRow(l.clientsPppoe, client.pppoeUsername),
                      InfoRow(l.clientsPop, client.pop),
                      InfoRow(l.clientsRouter, client.router),
                    ],
                  ),
                  FoldCard(
                    title: l.clientDevice,
                    icon: Icons.router_outlined,
                    section: ErpSection.billing,
                    children: [
                      InfoRow(l.clientsOnu, client.onuSn),
                      InfoRow(l.clientsRx, erpAmount(client.lastRxDbm)),
                    ],
                  ),
                  if (client.openTickets.isNotEmpty)
                    Panel(
                      title: l.clientsOpenTickets,
                      children: [
                        for (final ticket in client.openTickets)
                          PanelTile(
                            title: ticket.subject ?? '—',
                            subtitle: statusLabel(l, ticket.status),
                          ),
                      ],
                    ),
                  if (client.recentPayments.isNotEmpty)
                    Panel(
                      title: l.clientsPayments,
                      children: [
                        for (final payment in client.recentPayments)
                          PanelTile(
                            title: payment.receiptNo ?? '—',
                            subtitle: payment.approvalStatus,
                            trailing: Text(
                              taka(payment.amount),
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                          ),
                      ],
                    ),
                ],
              ],
            ),
    );
  }
}

/// White bordered chip with a coloured icon.
class _ActionChip extends StatelessWidget {
  const _ActionChip({
    super.key,
    required this.icon,
    required this.color,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    onPressed: onTap,
    style: OutlinedButton.styleFrom(
      minimumSize: const Size(0, 42),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      side: const BorderSide(color: ErpColors.slate200),
      foregroundColor: ErpColors.slate800,
      textStyle: Theme.of(context).textTheme.labelLarge,
    ),
    icon: Icon(icon, size: 17, color: color),
    label: Text(label),
  );
}
