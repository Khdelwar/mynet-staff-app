import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../api/staff_api.dart';
import '../l10n/app_localizations.dart';
import '../state/duty_controller.dart';
import 'common.dart';
import 'erp_shell.dart';

/// Shows and switches duty. The work itself is [DutyController]'s, so
/// closing this page changes nothing.
class DutyScreen extends ConsumerStatefulWidget {
  const DutyScreen({super.key});

  @override
  ConsumerState<DutyScreen> createState() => _DutyScreenState();
}

class _DutyScreenState extends ConsumerState<DutyScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted && !ref.read(dutyProvider).loading) {
        ref.read(dutyProvider.notifier).refresh();
      }
    });
  }

  Future<void> _run(Future<void> Function() action) async {
    final l = AppLocalizations.of(context);
    try {
      await action();
    } on ApiException catch (e) {
      if (mounted) _show(e.field('duty') ?? errorText(l, e, l.errGeneric));
    } catch (e) {
      if (mounted) _show(errorText(l, e, l.errGeneric));
    }
  }

  void _show(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final state = ref.watch(dutyProvider);
    final control = ref.read(dutyProvider.notifier);
    final duty = state.duty;
    return ErpScaffold(
      pageId: 'duty',
      body: state.loading && duty == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const PageHead('duty'),
                if (state.error != null)
                  MessageBanner(
                    errorText(l, state.error!, l.errGeneric),
                    tone: BannerTone.error,
                  ),
                if (state.onDuty && state.noLocation) ...[
                  MessageBanner(l.dutyNoLocation, tone: BannerTone.error),
                  OutlinedButton.icon(
                    key: const ValueKey('duty-location-settings'),
                    onPressed: () => Geolocator.openAppSettings(),
                    icon: const Icon(Icons.settings_outlined),
                    label: Text(l.dutyOpenSettings),
                  ),
                  const SizedBox(height: 12),
                ] else if (state.onDuty)
                  MessageBanner(l.dutyNotificationTitle),
                if (duty != null && !duty.withinDutyHours && !duty.onDuty)
                  MessageBanner(l.dutyOutsideHours, tone: BannerTone.warning),
                if (duty != null)
                  SectionCard(
                    children: [
                      InfoRow(l.dutyStatus, duty.onDuty ? l.dutyOn : l.dutyOff),
                      InfoRow(
                        l.dutyHours,
                        '${duty.tracking.dutyStart}–${duty.tracking.dutyEnd}',
                      ),
                      if (duty.session != null)
                        InfoRow(
                          l.dutyDistance,
                          l.dutyMeters(duty.session!.distanceM),
                        ),
                    ],
                  ),
                if (state.onDuty)
                  FilledButton(
                    key: const ValueKey('duty-end'),
                    onPressed: state.busy ? null : () => _run(control.end),
                    child: Text(l.dutyEnd),
                  )
                else
                  FilledButton(
                    key: const ValueKey('duty-start'),
                    onPressed: state.busy ? null : () => _run(control.start),
                    child: Text(l.dutyStart),
                  ),
              ],
            ),
    );
  }
}
