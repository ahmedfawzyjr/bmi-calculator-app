import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sensors_plus/sensors_plus.dart';

/// Acceleration without gravity, in m/s².
typedef Acceleration = ({double x, double y, double z});

/// Turns accelerometer readings into shake events: [requiredPeaks] strong
/// readings within [window], followed by a [cooldown].
class ShakeDetector {
  ShakeDetector({
    this.threshold = 15,
    this.requiredPeaks = 3,
    this.window = const Duration(milliseconds: 800),
    this.cooldown = const Duration(seconds: 2),
  });

  final double threshold;
  final int requiredPeaks;
  final Duration window;
  final Duration cooldown;

  final List<DateTime> _peaks = [];
  DateTime? _lastShake;

  /// Returns true when this reading completes a shake.
  bool add(Acceleration a, DateTime now) {
    final last = _lastShake;
    if (last != null && now.difference(last) < cooldown) return false;
    if (math.sqrt(a.x * a.x + a.y * a.y + a.z * a.z) < threshold) return false;
    _peaks
      ..removeWhere((t) => now.difference(t) > window)
      ..add(now);
    if (_peaks.length < requiredPeaks) return false;
    _peaks.clear();
    _lastShake = now;
    return true;
  }
}

/// Raw readings. Only phones and tablets have a sensor worth listening to.
final accelerationProvider = Provider<Stream<Acceleration>>((ref) {
  final isMobile =
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);
  if (!isMobile) return const Stream.empty();
  return userAccelerometerEventStream(
    samplingPeriod: SensorInterval.uiInterval,
  ).map((e) => (x: e.x, y: e.y, z: e.z)).handleError((Object error) {
    debugPrint('Shake detection unavailable: $error');
  });
});

/// Emits once per shake.
final shakeProvider = Provider<Stream<void>>((ref) {
  final detector = ShakeDetector();
  return ref
      .watch(accelerationProvider)
      .where((a) => detector.add(a, DateTime.now()));
});
