import 'dart:async';

import 'package:sensors_plus/sensors_plus.dart';

import 'platform_motion_stub.dart'
    if (dart.library.js_interop) 'platform_motion_web.dart'
    as platform;
import 'shake_detector.dart';

/// A tilt reading: the accelerometer's x and y in m/s².
typedef Tilt = ({double x, double y});

/// Where the globe gets its motion from. The app uses [MotionSource.platform];
/// tests and devices without sensors use [NoMotionSource].
abstract interface class MotionSource {
  /// The right source for where the app runs: the phone's sensors in the
  /// app, the `devicemotion` event in a browser.
  factory MotionSource.platform() => platform.motionSource();

  /// Gravity as the phone sees it. Drives which way the snow falls.
  Stream<Tilt> get tilt;

  /// Shake strength (about 1 for a normal shake) each time the phone is
  /// shaken hard enough.
  Stream<double> get shakes;
}

/// Some browsers (Safari on iPhone) only send motion after the user taps a
/// button and accepts a prompt.
abstract interface class MotionPermission {
  factory MotionPermission.platform() => platform.motionPermission();

  /// True when motion stays off until [request] is called from a tap.
  bool get needsRequest;

  /// Asks for motion. Must run inside a tap. Returns whether it was granted.
  Future<bool> request();
}

class SensorMotionSource implements MotionSource {
  @override
  Stream<Tilt> get tilt => accelerometerEventStream(
    samplingPeriod: SensorInterval.gameInterval,
  ).map((event) => (x: event.x, y: event.y));

  @override
  Stream<double> get shakes => ShakeDetector.shakes(
    userAccelerometerEventStream(
      samplingPeriod: SensorInterval.gameInterval,
    ).map((e) => (x: e.x, y: e.y, z: e.z)),
  );
}

class NoMotionSource implements MotionSource {
  const NoMotionSource();

  @override
  Stream<Tilt> get tilt => const Stream.empty();

  @override
  Stream<double> get shakes => const Stream.empty();
}

class NoPermissionNeeded implements MotionPermission {
  const NoPermissionNeeded();

  @override
  bool get needsRequest => false;

  @override
  Future<bool> request() async => true;
}
