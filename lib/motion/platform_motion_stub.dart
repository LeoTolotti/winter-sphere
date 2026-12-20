import 'motion_source.dart';

/// In the app, the phone sensors are always available.
MotionSource motionSource() => SensorMotionSource();

MotionPermission motionPermission() => const NoPermissionNeeded();
