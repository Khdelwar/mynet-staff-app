import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_localizations.dart';
import '../nav/targets.dart';
import '../push/alert.dart';
import '../push/message.dart';
import '../state/providers.dart';
import 'erp_shell.dart';
import 'erp_web_screen.dart';
import 'home_screen.dart';
import 'push_pages.dart';

final connectivityProvider = StreamProvider<List<ConnectivityResult>>(
  (ref) => Connectivity().onConnectivityChanged,
);

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _present(PushMessage message) {
    if (!message.tapped) {
      unawaited(playAlert());
      final l = AppLocalizations.of(context);
      final text = message.title ?? message.body ?? l.pushNotice;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(text),
          duration: const Duration(seconds: 8),
          action:
              message.opensTicket ||
                  message.opensOffer ||
                  message.opensChat ||
                  message.opensFund
              ? SnackBarAction(
                  label: l.pushOpen,
                  onPressed: () => _open(message),
                )
              : null,
        ),
      );
      return;
    }
    _open(message);
  }

  void _open(PushMessage message) {
    final Widget page;
    if (message.opensTicket) {
      final id = message.ticketId!;
      page =
          NavTargets.ticket?.call(id) ??
          PushTicketPage(
            ticketId: id,
            title: message.title,
            body: message.body,
            priority: message.priority,
            helper: message.type == 'ticket_helper',
            unassigned: message.type == 'ticket_unassigned',
          );
    } else if (message.opensOffer) {
      page =
          NavTargets.offers?.call(message.offerId, message.ticketId) ??
          PushOfferPage(offerId: message.offerId, ticketId: message.ticketId);
    } else if (message.opensChat) {
      final opened = NavTargets.chat?.call(message.conversationId!);
      if (opened == null) return;
      page = opened;
    } else if (message.opensFund) {
      final opened = NavTargets.fund?.call();
      if (opened == null) return;
      page = opened;
    } else {
      return;
    }
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Roles and permissions belong to the ERP: re-read them on return.
    if (state == AppLifecycleState.resumed) {
      ref.read(authProvider.notifier).refreshProfile().catchError((_) {});
      ref.invalidate(pendingProvider);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    ref.listen(pushInboxProvider, (previous, next) {
      if (next == null) return;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _present(next);
      });
    });
    // STF-16: the ERP's own pages. An older ERP cannot: then the app's own.
    if (ref.watch(webModeProvider)) return const ErpWebScreen();
    final connection = ref.watch(connectivityProvider).value;
    final offline =
        connection != null &&
        connection.every((c) => c == ConnectivityResult.none);

    return ErpScaffold(
      pageId: homePageId,
      body: Column(
        children: [
          if (offline)
            Container(
              color: const Color(0xFFFFF1F2),
              padding: const EdgeInsets.all(8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.wifi_off,
                    size: 18,
                    color: Color(0xFF881337),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      l.offlineBanner,
                      style: const TextStyle(color: Color(0xFF881337)),
                    ),
                  ),
                ],
              ),
            ),
          const Expanded(child: HomeScreen()),
        ],
      ),
    );
  }
}
