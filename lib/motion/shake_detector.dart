import 'dart:math';

/// One linear-acceleration sample (gravity removed), in m/s².
typedef Acceleration = ({double x, double y, double z});

/// Turns raw acceleration into shake events, shared by the phone sensors and
/// the browser's `devicemotion` events.
abstract final class ShakeDetector {
  /// Acceleration above this, in m/s², is a shake.
  static const double threshold = 13;

  /// Ignore new shakes for this long after one, so a single shake does not
  /// fire on every sample.
  static const Duration cooldown = Duration(milliseconds: 180);

  /// Emits a shake strength (about 1 for a normal shake, at most 2.2).
  static Stream<double> shakes(
    Stream<Acceleration> samples, {
    DateTime Function() now = DateTime.now,
  }) {
    var last = DateTime.fromMillisecondsSinceEpoch(0);
    return samples
        .map((a) => sqrt(a.x * a.x + a.y * a.y + a.z * a.z))
        .where((strength) {
          if (strength < threshold) return false;
          final t = now();
          if (t.difference(last) < cooldown) return false;
          last = t;
          return true;
        })
        .map((strength) => min(strength / 18, 2.2));
  }
}
