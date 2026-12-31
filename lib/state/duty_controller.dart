import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/duty.dart';
import '../api/staff_api.dart';
import '../l10n/app_localizations.dart';
import 'duty.dart';
import 'providers.dart';

class DutyState {
  const DutyState({
    this.duty,
    this.loading = false,
    this.busy = false,
    this.error,
    this.noLocation = false,
    this.stopped = 0,
  });

  /// What the ERP last said. Null until the first answer.
  final DutySnapshot? duty;
  final bool loading;

  /// Start or end is on its way.
  final bool busy;
  final Object? error;

  /// On duty, but the phone gives no location (permission or GPS off).
  final bool noLocation;

  /// Counts the times the ERP ended duty by itself, so a page can say so.
  final int stopped;

  bool get onDuty => duty?.onDuty ?? false;

  DutyState copyWith({
    DutySnapshot? duty,
    bool? loading,
    bool? busy,
    Object? error,
    bool clearError = false,
    bool? noLocation,
    int? stopped,
  }) => DutyState(
    duty: duty ?? this.duty,
    loading: loading ?? this.loading,
    busy: busy ?? this.busy,
    error: clearError ? null : error ?? this.error,
    noLocation: noLocation ?? this.noLocation,
    stopped: stopped ?? this.stopped,
  );
}

/// Duty and its location, for as long as the app is signed in: it does not
/// depend on which page is open. Ends with the sign-in.
class DutyController extends Notifier<DutyState> {
  /// Points kept while offline. The oldest go first.
  static const maxQueue = 2000;

  /// How often to look again whether a ticket is "on the way" (which asks
  /// for points more often).
  static const _paceEvery = Duration(minutes: 3);

  /// Offline when the app opened: asked again until the ERP answers.
  static const _retryAfter = Duration(seconds: 30);

  final _queue = <LocationPoint>[];
  StreamSubscription<LocationPoint>? _points;
  int _interval = 0;
  bool _sending = false;
  bool _starting = false;
  Timer? _again;
  DateTime? _pacedAt;

  /// Grows with every sign-in or sign-out: answers of an older one are dropped.
  int _life = 0;

  @override
  DutyState build() {
    final signedIn = ref.watch(authProvider.select((a) => a.signedIn));
    ref.watch(authProvider.select((a) => a.session));
    final tracker = ref.watch(dutyTrackerProvider);
    _life++;
    _queue.clear();
    _pacedAt = null;
    _starting = false;
    ref.onDispose(() {
      _life++;
      _again?.cancel();
      final following = _points != null;
      unawaited(_points?.cancel());
      _points = null;
      _interval = 0;
      if (following) unawaited(tracker.stop());
    });
    if (!signedIn) return const DutyState();
    unawaited(Future.microtask(refresh));
    return const DutyState(loading: true);
  }

  StaffApi get _api => ref.read(apiProvider);

  /// Asks the ERP. Called at sign-in, on return to the app and on the page.
  /// On return [ask] is off: the permission box itself makes the app come
  /// back, and asking there again would never end.
  Future<void> refresh({bool ask = true}) async {
    if (!ref.mounted || !ref.read(authProvider).signedIn) return;
    final life = _life;
    _again?.cancel();
    state = state.copyWith(loading: true, clearError: true);
    try {
      final duty = await _api.duty();
      if (life != _life) return;
      state = state.copyWith(duty: duty, loading: false);
      if (duty.onDuty) {
        // Location was off: the user may have turned it on meanwhile.
        if (state.noLocation) await _stopFollow();
        if (life != _life) return;
        await _follow(ask: ask);
        unawaited(_flush());
      } else {
        await _stopFollow();
      }
    } catch (e) {
      if (life != _life) return;
      state = state.copyWith(loading: false, error: e);
      if (state.duty == null) {
        _again = Timer(_retryAfter, () => refresh(ask: false));
      }
    }
  }

  /// Throws what the ERP refused, for the page to show.
  Future<void> start() async {
    if (state.busy) return;
    final life = _life;
    state = state.copyWith(busy: true, clearError: true);
    try {
      final here = await ref.read(hereProvider)();
      if (life != _life) return;
      final duty = await _api.startDuty(
        latitude: here?.latitude,
        longitude: here?.longitude,
      );
      if (life != _life) return;
      _queue.clear();
      state = state.copyWith(duty: duty, busy: false);
      if (duty.onDuty) await _follow();
    } catch (_) {
      if (life == _life) state = state.copyWith(busy: false);
      rethrow;
    }
  }

  Future<void> end() async {
    if (state.busy) return;
    final life = _life;
    state = state.copyWith(busy: true, clearError: true);
    try {
      // What is still waiting belongs to this duty.
      await _flush();
      if (life != _life) return;
      final duty = await _api.endDuty();
      if (life != _life) return;
      _queue.clear();
      state = state.copyWith(duty: duty, busy: false);
      if (!duty.onDuty) await _stopFollow();
    } catch (_) {
      // Still on duty at the ERP: location goes on, as it says.
      if (life == _life) state = state.copyWith(busy: false);
      rethrow;
    }
  }

  /// One at a time: two at once would send every point twice.
  Future<void> _follow({bool ask = true}) async {
    if (_starting) return;
    final life = _life;
    _starting = true;
    try {
      await _startFollow(ask);
    } finally {
      if (life == _life) _starting = false;
    }
  }

  Future<void> _startFollow(bool ask) async {
    final duty = state.duty;
    if (duty == null || !duty.onDuty) return;
    final life = _life;
    var onTheWay = false;
    try {
      onTheWay = await _api.anyTicketOnTheWay();
    } catch (_) {
      // The usual pace.
    }
    if (life != _life || !state.onDuty) return;
    _pacedAt = DateTime.now();
    final seconds = onTheWay
        ? duty.tracking.intervalOnTheWayS
        : duty.tracking.intervalMovingS;
    if (_interval == seconds && _points != null) return;
    await _stopFollow();
    if (life != _life) return;
    final tracker = ref.read(dutyTrackerProvider);
    final l = lookupAppLocalizations(ref.read(localeProvider));
    _interval = seconds;
    _points = tracker.points.listen(
      _onPoint,
      onError: (_) {
        if (life == _life) state = state.copyWith(noLocation: true);
      },
    );
    final running = await tracker.start(
      intervalSeconds: seconds,
      title: l.dutyNotificationTitle,
      body: l.dutyNotificationBody,
      ask: ask,
    );
    if (life != _life || !state.onDuty) {
      // Signed out or ended while the phone was asking for permission.
      await tracker.stop();
      return;
    }
    state = state.copyWith(noLocation: !running);
  }

  void _onPoint(LocationPoint point) {
    if (!state.onDuty) return;
    if (state.noLocation) state = state.copyWith(noLocation: false);
    _queue.add(point);
    if (_queue.length > maxQueue) _queue.removeAt(0);
    unawaited(_flush());
    final paced = _pacedAt;
    if (paced != null && DateTime.now().difference(paced) >= _paceEvery) {
      _pacedAt = DateTime.now();
      unawaited(_follow(ask: false));
    }
  }

  /// One batch at a time: a slow answer must not send the same points twice.
  Future<void> _flush() async {
    if (_sending) return;
    _sending = true;
    final life = _life;
    try {
      while (life == _life && state.onDuty && _queue.isNotEmpty) {
        final batch = _queue.take(state.duty!.tracking.maxBatch).toList();
        final result = await _api.sendLocations(batch);
        if (life != _life) return;
        _queue.removeWhere(batch.contains);
        if (!result.onDuty) return await _endedByErp();
      }
    } on ApiException catch (e) {
      if (life != _life) return;
      if (e.status == 409 || e.code == 'not_on_duty') {
        await _endedByErp();
      } else if (e.status == 422) {
        // The ERP will never take these: do not hold up the next ones.
        _queue.clear();
      }
    } catch (_) {
      // Kept, and sent with the next point.
    } finally {
      _sending = false;
    }
  }

  Future<void> _endedByErp() async {
    _queue.clear();
    final tracking = state.duty?.tracking ?? const DutyTracking();
    state = state.copyWith(
      duty: DutySnapshot(onDuty: false, tracking: tracking),
      stopped: state.stopped + 1,
    );
    await _stopFollow();
  }

  Future<void> _stopFollow() async {
    final sub = _points;
    _points = null;
    _interval = 0;
    // Not awaited: the cancel future can outlive the frame.
    unawaited(sub?.cancel());
    if (state.noLocation) state = state.copyWith(noLocation: false);
    await ref.read(dutyTrackerProvider).stop();
  }
}

final dutyProvider = NotifierProvider<DutyController, DutyState>(
  DutyController.new,
);
