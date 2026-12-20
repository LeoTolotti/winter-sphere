import 'dart:math';
import 'dart:typed_data';

/// Snow physics inside a globe of radius 1 centred on the origin.
///
/// Coordinates are "globe units": x grows to the right, y grows downwards
/// (screen convention), and every flake stays inside the unit disk. The
/// painter only has to scale and translate them, which keeps this class free
/// of Flutter and easy to test.
class SnowSystem {
  SnowSystem({this.flakeCount = 140, Random? random})
    : _random = random ?? Random() {
    _x = Float64List(flakeCount);
    _y = Float64List(flakeCount);
    _vx = Float64List(flakeCount);
    _vy = Float64List(flakeCount);
    _wall = Float64List(flakeCount);
    _phase = Float64List(flakeCount);
    layer = Uint8List(flakeCount);
    for (var i = 0; i < flakeCount; i++) {
      // Each flake rests against its own "wall": a slightly smaller circle.
      // That spreads settled snow into a layer instead of one point.
      _wall[i] = 0.80 + _random.nextDouble() * 0.16;
      _phase[i] = _random.nextDouble() * pi * 2;
      layer[i] = _random.nextInt(3);
      final angle = _random.nextDouble() * pi * 2;
      final radius = sqrt(_random.nextDouble()) * _wall[i];
      _x[i] = cos(angle) * radius;
      _y[i] = sin(angle) * radius;
    }
  }

  final int flakeCount;
  final Random _random;

  late final Float64List _x;
  late final Float64List _y;
  late final Float64List _vx;
  late final Float64List _vy;
  late final Float64List _wall;
  late final Float64List _phase;

  /// Size class of each flake (0 small, 1 medium, 2 large), used by the
  /// painter to draw flakes in three batches.
  late final Uint8List layer;

  /// Direction of gravity inside the globe, in globe units. Defaults to
  /// straight down; [setGravityFromAccelerometer] tilts it.
  double gravityX = 0;
  double gravityY = 1;

  /// How fast snow falls. Low gravity and high drag make the slow,
  /// "falling through liquid" look of a real snow globe.
  static const double gravityStrength = 0.38;
  static const double drag = 1.7;

  /// How fast snow resting on the glass slows down, per second. Applied per
  /// second, not per frame, so it behaves the same at 60 and 120 fps.
  static const double wallFriction = 5;

  double _time = 0;

  double x(int i) => _x[i];
  double y(int i) => _y[i];
  double speed(int i) => sqrt(_vx[i] * _vx[i] + _vy[i] * _vy[i]);

  /// Turns an accelerometer reading (m/s², device axes, Android convention:
  /// upright portrait reads y ≈ +9.8) into the direction of gravity on screen.
  void setGravityFromAccelerometer(double ax, double ay) {
    final gx = -ax;
    final gy = ay;
    final length = sqrt(gx * gx + gy * gy);
    // Phone lying flat: no in-plane gravity, so snow keeps its default fall.
    if (length < 1.5) {
      gravityX = 0;
      gravityY = 1;
      return;
    }
    gravityX = gx / length;
    gravityY = gy / length;
  }

  /// Throws every flake into motion, like shaking the globe.
  ///
  /// [intensity] around 1 is a normal shake. [directionX]/[directionY] add a
  /// push in one direction (a drag on the screen); [swirl] adds a rotation.
  void stir({
    double intensity = 1,
    double directionX = 0,
    double directionY = 0,
    double swirl = 0.6,
  }) {
    for (var i = 0; i < flakeCount; i++) {
      final angle = _random.nextDouble() * pi * 2;
      final kick = intensity * (0.4 + _random.nextDouble() * 0.9);
      // Snow lying on the glass is lifted towards the middle, like the pile
      // at the bottom of a real globe when it is shaken.
      final distance = sqrt(_x[i] * _x[i] + _y[i] * _y[i]);
      final onGlass = distance > _wall[i] - 0.02;
      final lift = onGlass ? intensity * (0.8 + _random.nextDouble() * 0.6) : 0;
      final inX = distance > 0 ? -_x[i] / distance : 0;
      final inY = distance > 0 ? -_y[i] / distance : 0;
      _vx[i] +=
          cos(angle) * kick +
          inX * lift +
          directionX -
          _y[i] * swirl * intensity;
      _vy[i] +=
          sin(angle) * kick +
          inY * lift +
          directionY +
          _x[i] * swirl * intensity;
    }
  }

  /// Advances the simulation by [dt] seconds.
  void update(double dt) {
    if (dt <= 0) return;
    // A long frame (app in background, debugger) should not explode the
    // simulation, so the step is capped.
    final step = min(dt, 1 / 30);
    _time += step;
    final damping = exp(-drag * step);
    final glassDamping = exp(-wallFriction * step);
    final gx = gravityX * gravityStrength;
    final gy = gravityY * gravityStrength;

    for (var i = 0; i < flakeCount; i++) {
      // Gentle sideways drift so falling snow does not move in straight lines.
      final drift = sin(_time * 1.3 + _phase[i]) * 0.05;
      _vx[i] = (_vx[i] + (gx + drift) * step) * damping;
      _vy[i] = (_vy[i] + gy * step) * damping;
      _x[i] += _vx[i] * step;
      _y[i] += _vy[i] * step;

      final distance = sqrt(_x[i] * _x[i] + _y[i] * _y[i]);
      final wall = _wall[i];
      if (distance > wall) {
        // Back onto the glass, then keep only the sliding part of the
        // velocity: snow slides along the curve towards the lowest point.
        final nx = _x[i] / distance;
        final ny = _y[i] / distance;
        _x[i] = nx * wall;
        _y[i] = ny * wall;
        final outward = _vx[i] * nx + _vy[i] * ny;
        if (outward > 0) {
          _vx[i] -= outward * nx;
          _vy[i] -= outward * ny;
        }
        _vx[i] *= glassDamping;
        _vy[i] *= glassDamping;
      }
    }
  }

  /// Positions of the flakes of one [sizeClass], as x0, y0, x1, y1, … in
  /// globe units. The painter scales them and draws them in one call.
  Float32List positionsForLayer(int sizeClass) {
    var count = 0;
    for (var i = 0; i < flakeCount; i++) {
      if (layer[i] == sizeClass) count++;
    }
    final points = Float32List(count * 2);
    var j = 0;
    for (var i = 0; i < flakeCount; i++) {
      if (layer[i] != sizeClass) continue;
      points[j++] = _x[i];
      points[j++] = _y[i];
    }
    return points;
  }
}
