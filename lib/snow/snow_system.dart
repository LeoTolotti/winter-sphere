import 'dart:math';
import 'dart:typed_data';

/// Snow physics for a globe the size of the screen.
///
/// Coordinates are "width units": the screen is 1 wide and [height] tall
/// (height / width of the screen, about 2 on a phone), with y growing
/// downwards. Using the same unit on both axes keeps speeds and gravity equal
/// in every direction. The floor is the ground of the scene: snow settles on
/// it, and on the edges of the screen when the phone is tilted.
///
/// The class has no Flutter dependency, so the physics is tested on its own.
class SnowSystem {
  SnowSystem({
    this.flakeCount = 220,
    this._height = 2,
    this._groundLevel = 0.84,
    Random? random,
  }) : _random = random ?? Random() {
    _x = Float64List(flakeCount);
    _y = Float64List(flakeCount);
    _vx = Float64List(flakeCount);
    _vy = Float64List(flakeCount);
    _rest = Float64List(flakeCount);
    _phase = Float64List(flakeCount);
    layer = Uint8List(flakeCount);
    for (var i = 0; i < flakeCount; i++) {
      // Each flake rests a little in front of the surface it touches. That
      // spreads settled snow into a layer instead of a single line.
      _rest[i] = _random.nextDouble() * 0.035;
      _phase[i] = _random.nextDouble() * pi * 2;
      layer[i] = _pickLayer(_random.nextDouble());
      _x[i] = _random.nextDouble();
      _y[i] = _random.nextDouble() * floor;
    }
    // One buffer per depth layer, reused every frame: the painter reads the
    // positions sixty times a second or more, and fresh lists each time
    // would keep the garbage collector busy.
    _layerPoints = [
      for (var l = 0; l < layerShare.length; l++)
        Float32List(2 * layer.where((v) => v == l).length),
    ];
  }

  final int flakeCount;
  final Random _random;

  late final Float64List _x;
  late final Float64List _y;
  late final Float64List _vx;
  late final Float64List _vy;
  late final Float64List _rest;
  late final Float64List _phase;

  /// Depth layer of each flake: 0 far, 1 middle, 2 near. Each layer moves
  /// with its own physics, and the painter draws it in one batch.
  late final Uint8List layer;

  late final List<Float32List> _layerPoints;

  /// Share of the flakes in each layer. The far layer has the most, like
  /// real snow seen through a window.
  static const layerShare = [0.45, 0.33, 0.22];

  /// Gravity in each layer, relative to the middle: far flakes drift down
  /// slowly, near ones fall faster.
  static const layerFall = [0.65, 1.0, 1.35];

  /// How much each layer follows a sideways tilt. Near flakes swing more,
  /// which reads as depth.
  static const layerTilt = [0.45, 0.75, 1.0];

  /// How hard a shake throws each layer.
  static const layerShake = [0.75, 1.0, 1.25];

  /// Width of each layer's gentle sideways sway.
  static const layerSway = [0.6, 1.0, 1.4];

  static int _pickLayer(double roll) {
    var total = 0.0;
    for (var l = 0; l < layerShare.length - 1; l++) {
      total += layerShare[l];
      if (roll < total) return l;
    }
    return layerShare.length - 1;
  }

  double _height;
  double _groundLevel;

  /// Screen height in width units.
  double get height => _height;

  /// Where the ground starts, as a fraction of the screen height.
  double get groundLevel => _groundLevel;

  /// The ground line in width units: snow cannot fall below it.
  double get floor => _height * _groundLevel;

  /// Ground under each depth layer, when the scene has outlines to land on
  /// (roofs, trees, landmarks). Null keeps the flat floor.
  final _surfaces = List<SnowSurface?>.filled(3, null);

  /// How far each layer's ground is slid sideways, in width units, so it
  /// follows the scene's parallax.
  final surfaceShift = Float64List(3);
  final _lastShift = Float64List(3);

  /// Settled snow on an outline sits closer to it than on the floor, so it
  /// reads as snow on a roof, not snow floating over it.
  static const _outlineRest = 0.35;

  /// A step up taller than this, in width units, stops a flake sliding
  /// sideways: it is the wall of a building, not a bump.
  static const wallHeight = 0.012;

  /// Gives each depth layer its own ground. Flakes that would start inside
  /// the new ground are moved to a random height above it.
  void setSurfaces(List<SnowSurface?> surfaces) {
    for (var l = 0; l < 3; l++) {
      _surfaces[l] = l < surfaces.length ? surfaces[l] : null;
      surfaceShift[l] = 0;
      _lastShift[l] = 0;
    }
    for (var i = 0; i < flakeCount; i++) {
      final top = groundAt(layer[i], _x[i]) - _restOn(i, _x[i]);
      if (_y[i] > top) _y[i] = _random.nextDouble() * top;
    }
  }

  /// Height of the ground under [x] for depth layer [l], in width units:
  /// the layer's outline where it has one, never below the floor.
  double groundAt(int l, double x) {
    final surface = _surfaces[l];
    if (surface == null) return floor;
    return min(floor, surface.heightAt(x - surfaceShift[l]));
  }

  double _restOn(int i, double x) {
    final onOutline = groundAt(layer[i], x) < floor;
    return _rest[i] * (onOutline ? _outlineRest : 1);
  }

  /// Direction of gravity on screen. Defaults to straight down;
  /// [setGravityFromAccelerometer] tilts it.
  double gravityX = 0;
  double gravityY = 1;

  /// Low gravity and high drag give the slow, "falling through liquid" look
  /// of a snow globe.
  static const double gravityStrength = 0.5;
  static const double drag = 1.7;

  /// How fast snow lying on a surface slows down, per second. Applied per
  /// second, not per frame, so it behaves the same at 60 and 120 fps.
  static const double surfaceFriction = 5;

  double _time = 0;

  double x(int i) => _x[i];
  double y(int i) => _y[i];
  double speed(int i) => sqrt(_vx[i] * _vx[i] + _vy[i] * _vy[i]);

  /// Follows a new screen shape. Flakes keep their place relative to the
  /// screen, so rotating or resizing a browser window does not lose snow.
  void resize({required double height, double? groundLevel}) {
    final oldFloor = floor;
    _height = height;
    _groundLevel = groundLevel ?? _groundLevel;
    final ratio = oldFloor > 0 ? floor / oldFloor : 1;
    for (var i = 0; i < flakeCount; i++) {
      _y[i] = min(_y[i] * ratio, floor - _rest[i]);
    }
  }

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

  /// Throws the snow into motion, like shaking the globe.
  ///
  /// [intensity] around 1 is a normal shake. [directionX]/[directionY] add a
  /// push in one direction (a drag on the screen); [swirl] adds a rotation
  /// around the middle of the snowy area.
  void stir({
    double intensity = 1,
    double directionX = 0,
    double directionY = 0,
    double swirl = 0.5,
  }) {
    final centreX = 0.5;
    final centreY = floor / 2;
    for (var i = 0; i < flakeCount; i++) {
      final force = intensity * layerShake[layer[i]];
      final angle = _random.nextDouble() * pi * 2;
      final kick = force * (0.4 + _random.nextDouble() * 0.9);
      // Snow lying on a surface is lifted against gravity, so a shake throws
      // the pile back up into the air.
      final lift = _onSurface(i)
          ? force * (0.9 + _random.nextDouble() * 0.8)
          : 0.0;
      _vx[i] +=
          cos(angle) * kick -
          gravityX * lift +
          directionX -
          (_y[i] - centreY) * swirl * intensity;
      _vy[i] +=
          sin(angle) * kick -
          gravityY * lift +
          directionY +
          (_x[i] - centreX) * swirl * intensity;
    }
  }

  bool _onSurface(int i) {
    const touch = 0.01;
    final r = _rest[i];
    return _y[i] >= groundAt(layer[i], _x[i]) - _restOn(i, _x[i]) - touch ||
        _y[i] <= r + touch ||
        _x[i] <= r + touch ||
        _x[i] >= 1 - r - touch;
  }

  /// Advances the simulation by [dt] seconds.
  void update(double dt) {
    if (dt <= 0) return;
    // A long frame (app in background, debugger) should not explode the
    // simulation, so the step is capped.
    final step = min(dt, 1 / 30);
    _time += step;
    final damping = exp(-drag * step);
    final surfaceDamping = exp(-surfaceFriction * step);
    // Snow lying on a sliding outline rides along with it.
    final moved = [for (var l = 0; l < 3; l++) surfaceShift[l] - _lastShift[l]];
    final carry = moved.any((m) => m != 0);
    final gx = [
      for (var l = 0; l < 3; l++)
        gravityX * gravityStrength * layerFall[l] * layerTilt[l],
    ];
    final gy = [
      for (var l = 0; l < 3; l++) gravityY * gravityStrength * layerFall[l],
    ];

    for (var i = 0; i < flakeCount; i++) {
      final l = layer[i];
      if (carry && moved[l] != 0 && _surfaces[l] != null) {
        final ground = groundAt(l, _x[i]);
        if (ground < floor && _y[i] >= ground - _restOn(i, _x[i]) - 0.004) {
          _x[i] += moved[l];
        }
      }
      final px = _x[i];
      final py = _y[i];
      // Gentle sideways drift so falling snow does not move in straight lines.
      final drift = sin(_time * 1.3 + _phase[i]) * 0.05 * layerSway[l];
      _vx[i] = (_vx[i] + (gx[l] + drift) * step) * damping;
      _vy[i] = (_vy[i] + gy[l] * step) * damping;
      _x[i] += _vx[i] * step;
      _y[i] += _vy[i] * step;

      // Keep the flake inside the screen and above the ground. A flake that
      // hits a surface loses the speed going into it and slides along it.
      final r = _rest[i];
      var touched = false;
      var ground = groundAt(l, _x[i]) - _restOn(i, _x[i]);
      if (_y[i] > ground) {
        // Moving sideways into ground well above the flake means running
        // into a wall: it stays on its side and loses the sideways speed.
        if (_x[i] != px && ground < py - wallHeight) {
          _x[i] = px;
          _vx[i] = 0;
          ground = groundAt(l, px) - _restOn(i, px);
        }
        if (_y[i] > ground) {
          _y[i] = ground;
          if (_vy[i] > 0) _vy[i] = 0;
        }
        touched = true;
      } else if (_y[i] < r) {
        _y[i] = r;
        if (_vy[i] < 0) _vy[i] = 0;
        touched = true;
      }
      if (_x[i] < r) {
        _x[i] = r;
        if (_vx[i] < 0) _vx[i] = 0;
        touched = true;
      } else if (_x[i] > 1 - r) {
        _x[i] = 1 - r;
        if (_vx[i] > 0) _vx[i] = 0;
        touched = true;
      }
      if (touched) {
        _vx[i] *= surfaceDamping;
        _vy[i] *= surfaceDamping;
      }
    }
    _lastShift.setAll(0, surfaceShift);
  }

  /// Positions of the flakes of one depth layer, as x0, y0, x1, y1, … in
  /// width units. The painter scales them and draws them in one call.
  ///
  /// The list is reused: the next call for the same layer overwrites it.
  Float32List positionsForLayer(int sizeClass) {
    final points = _layerPoints[sizeClass];
    var j = 0;
    for (var i = 0; i < flakeCount; i++) {
      if (layer[i] != sizeClass) continue;
      points[j++] = _x[i];
      points[j++] = _y[i];
    }
    return points;
  }
}

/// The ground under one depth layer of snow: heights sampled evenly from
/// [left] to [left] + [width], all in width units. NaN marks a gap, where
/// snow falls through to the floor.
class SnowSurface {
  SnowSurface(this.heights, {required this.left, required this.width})
    : assert(heights.length > 1);

  final Float64List heights;
  final double left;
  final double width;

  /// Height at [x]; the nearest sample, so walls stay sharp.
  double heightAt(double x) {
    final n = heights.length;
    final i = ((x - left) / width * (n - 1)).round().clamp(0, n - 1);
    final h = heights[i];
    return h.isNaN ? double.infinity : h;
  }
}
