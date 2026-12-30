import 'package:flutter/services.dart';

/// The phone's notification sound for a push that arrives while the app is
/// open (Android draws no notification then). Quiet where there is none.
Future<void> playAlert() async {
  try {
    await const MethodChannel('mynet_staff/alert').invokeMethod<void>('play');
    await HapticFeedback.vibrate();
  } catch (_) {
    // iPhone, a test, or a phone without a sound set.
  }
}
