import 'dart:async';
import 'dart:math';

import 'package:sensors_plus/sensors_plus.dart';

/// A tilt reading: the accelerometer's x and y in m/s².
typedef Tilt = ({double x, double y});

/// Where the globe gets its motion from. The app uses [SensorMotionSource];
/// tests and devices without sensors use [NoMotionSource].
abstract interface class MotionSource {
  /// Gravity as the phone sees it. Drives which way the snow falls.
  Stream<Tilt> get tilt;

  /// Shake strength (about 1 for a normal shake) each time the phone is
  /// shaken hard enough.
  Stream<double> get shakes;
}

class SensorMotionSource implements MotionSource {
  /// Linear acceleration (gravity removed) above this, in m/s², is a shake.
  static const double shakeThreshold = 13;

  /// Ignore new shakes for this long after one, so a single shake does not
  /// fire on every sample.
  static const Duration shakeCooldown = Duration(milliseconds: 180);

  @override
  Stream<Tilt> get tilt => accelerometerEventStream(
    samplingPeriod: SensorInterval.gameInterval,
  ).map((event) => (x: event.x, y: event.y));

  @override
  Stream<double> get shakes {
    var lastShake = DateTime.fromMillisecondsSinceEpoch(0);
    return userAccelerometerEventStream(
          samplingPeriod: SensorInterval.gameInterval,
        )
        .map((event) {
          final strength = sqrt(
            event.x * event.x + event.y * event.y + event.z * event.z,
          );
          return strength;
        })
        .where((strength) {
          final now = DateTime.now();
          if (strength < shakeThreshold) return false;
          if (now.difference(lastShake) < shakeCooldown) return false;
          lastShake = now;
          return true;
        })
        .map((strength) => min(strength / 18, 2.2));
  }
}

class NoMotionSource implements MotionSource {
  const NoMotionSource();

  @override
  Stream<Tilt> get tilt => const Stream.empty();

  @override
  Stream<double> get shakes => const Stream.empty();
}
