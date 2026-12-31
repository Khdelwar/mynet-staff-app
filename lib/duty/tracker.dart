import 'dart:async';
import 'dart:io';

import 'package:geolocator/geolocator.dart';

import '../api/duty.dart';

/// Emits a point on the interval the ERP last sent. While this is running
/// the phone shows a permanent "Staff app: location on" notification, which is
/// what Android requires for location taken in the background.
abstract class DutyTracker {
  Stream<LocationPoint> get points;

  /// False when the phone does not allow location. With [ask] off the user is
  /// not asked for permission, only what is allowed already counts. Later
  /// trouble (GPS turned off) arrives as an error on [points].
  Future<bool> start({
    required int intervalSeconds,
    required String title,
    required String body,
    bool ask = true,
  });

  Future<void> stop();
}

class IdleTracker implements DutyTracker {
  IdleTracker();

  final _points = StreamController<LocationPoint>.broadcast();
  var running = false;

  /// Tests: whether the phone allows location.
  var allowed = true;

  @override
  Stream<LocationPoint> get points => _points.stream;

  void fail() => _points.addError(StateError('location off'));

  void emit(LocationPoint point) {
    if (running && !_points.isClosed) _points.add(point);
  }

  @override
  Future<bool> start({
    required int intervalSeconds,
    required String title,
    required String body,
    bool ask = true,
  }) async {
    running = allowed;
    return allowed;
  }

  @override
  Future<void> stop() async {
    running = false;
  }
}

class GeolocatorTracker implements DutyTracker {
  GeolocatorTracker();

  final _points = StreamController<LocationPoint>.broadcast();
  StreamSubscription<Position>? _sub;

  @override
  Stream<LocationPoint> get points => _points.stream;

  @override
  Future<bool> start({
    required int intervalSeconds,
    required String title,
    required String body,
    bool ask = true,
  }) async {
    await stop();
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied && ask) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return false;
    }
    final seconds = intervalSeconds < 10 ? 10 : intervalSeconds;
    _sub =
        Geolocator.getPositionStream(
          locationSettings: _settings(seconds, title, body),
        ).listen(
          (position) {
            if (_points.isClosed) return;
            _points.add(
              LocationPoint(
                latitude: position.latitude,
                longitude: position.longitude,
                recordedAt: position.timestamp,
                accuracy: position.accuracy,
                speed: position.speed,
                heading: position.heading.round().clamp(0, 360).toInt(),
                isMock: position.isMocked,
              ),
            );
          },
          onError: (Object e) {
            if (!_points.isClosed) _points.addError(e);
          },
        );
    return true;
  }

  LocationSettings _settings(int seconds, String title, String body) {
    if (Platform.isAndroid) {
      return AndroidSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 0,
        intervalDuration: Duration(seconds: seconds),
        foregroundNotificationConfig: ForegroundNotificationConfig(
          notificationTitle: title,
          notificationText: body,
          enableWakeLock: true,
          setOngoing: true,
        ),
      );
    }
    if (Platform.isIOS) {
      return AppleSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 0,
        allowBackgroundLocationUpdates: true,
        showBackgroundLocationIndicator: true,
        pauseLocationUpdatesAutomatically: false,
      );
    }
    return const LocationSettings(accuracy: LocationAccuracy.high);
  }

  @override
  Future<void> stop() async {
    await _sub?.cancel();
    _sub = null;
  }
}
