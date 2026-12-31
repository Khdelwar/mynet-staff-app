import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../api/collection.dart';
import '../api/staff_api.dart';
import '../l10n/app_localizations.dart';
import '../state/providers.dart';
import 'common.dart';
import 'erp_shell.dart';
import 'work_screens.dart';

class DueListScreen extends ConsumerStatefulWidget {
  const DueListScreen({super.key});

  @override
  ConsumerState<DueListScreen> createState() => _DueListScreenState();
}

class _DueListScreenState extends ConsumerState<DueListScreen> {
  final _search = TextEditingController();
  final _clients = <CollectionClient>[];
  int _page = 1;
  int _lastPage = 1;
  Object? _error;
  bool _loading = true;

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
    final next = reset ? 1 : _page + 1;
    setState(() {
      _loading = true;
      _error = null;
      if (reset) _clients.clear();
    });
    try {
      final result = await ref
          .read(apiProvider)
          .dueList(q: _search.text, page: next);
      if (!mounted) return;
      setState(() {
        _page = result.page;
        _lastPage = result.lastPage;
        _clients.addAll(result.clients);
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

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final canRecharge =
        ref.watch(authProvider.select((a) => a.user))?.mayRecharge ?? false;
    return ErpScaffold(
      pageId: 'due_list',
      body: RefreshIndicator(
        onRefresh: () => _load(reset: true),
        child: ListView(
          key: const ValueKey('due-list'),
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            const PageHead('due_list'),
            TextField(
              key: const ValueKey('due-search'),
              controller: _search,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: l.collectionSearch,
                prefixIcon: const Icon(Icons.search),
              ),
              onSubmitted: (_) => _load(reset: true),
            ),
            const SizedBox(height: 12),
            if (_error != null)
              MessageBanner(
                errorText(l, _error!, l.errGeneric),
                tone: BannerTone.error,
              ),
            if (_clients.isEmpty && !_loading && _error == null)
              MessageBanner(l.dueEmpty),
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
                onPressed: () => _load(reset: false),
                child: Text(l.collectionMore),
              ),
          ],
        ),
      ),
    );
  }

  Widget _row(AppLocalizations l, CollectionClient client, bool canRecharge) {
    final theme = Theme.of(context);
    final phone = client.phone;
    return Padding(
      key: ValueKey('due-${client.id}'),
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
                    Text(
                      client.name ?? '—',
                      style: theme.textTheme.titleMedium,
                    ),
                    Text(client.code ?? '', style: monoStyle(context)),
                    if (phone != null)
                      Text(phone, style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(l.clientsDue, style: theme.textTheme.bodySmall),
                  Text(
                    taka(client.due),
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (canRecharge || phone != null) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                if (canRecharge)
                  Expanded(
                    child: FilledButton(
                      key: ValueKey('due-recharge-${client.id}'),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 42),
                      ),
                      onPressed: () async {
                        final done = await Navigator.of(context).push<bool>(
                          MaterialPageRoute(
                            builder: (_) => RechargeScreen(
                              clientId: client.id,
                              clientName: client.name ?? '',
                            ),
                          ),
                        );
                        if (done == true && mounted) await _load(reset: true);
                      },
                      child: Text(l.workRecharge),
                    ),
                  ),
                if (canRecharge && phone != null) const SizedBox(width: 8),
                if (phone != null)
                  Expanded(
                    flex: canRecharge ? 0 : 1,
                    child: SoftButton(
                      label: l.ticketCall,
                      onPressed: () =>
                          launchUrl(Uri(scheme: 'tel', path: phone)),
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
