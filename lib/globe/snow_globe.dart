import 'dart:async';
import 'dart:math';

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../motion/motion_source.dart';
import '../scenes/city_scene.dart';
import '../scenes/pixel_art.dart';
import '../scenes/scene_painter.dart';
import '../snow/snow_system.dart';
import 'snow_painter.dart';

/// The whole screen is the inside of the globe: the city scene with snow
/// falling over it, driven by the phone's motion or by dragging.
class SnowGlobe extends StatefulWidget {
  const SnowGlobe({
    super.key,
    required this.scene,
    required this.motion,
    this.controller,
  });

  final CityScene scene;
  final MotionSource motion;

  /// Lets the screen around the globe shake it (the Shake button).
  final SnowGlobeController? controller;

  @override
  State<SnowGlobe> createState() => _SnowGlobeState();
}

/// Shakes the globe from outside, for example from a button.
class SnowGlobeController {
  _SnowGlobeState? _state;

  void shake([double intensity = 2]) =>
      _state?._snow.stir(intensity: intensity);
}

class _SnowGlobeState extends State<SnowGlobe>
    with SingleTickerProviderStateMixin {
  final _snow = SnowSystem();
  final _frame = ValueNotifier<int>(0);

  /// Sideways tilt, eased, for the pixel-art layers to slide with.
  final _tilt = ValueNotifier<double>(0);
  late final Ticker _ticker;
  Duration _last = Duration.zero;
  final _subscriptions = <StreamSubscription<Object>>[];

  @override
  void initState() {
    super.initState();
    widget.controller?._state = this;
    // The app opens with snow already swirling, as if just shaken.
    _snow.stir(intensity: 1.2);
    _ticker = createTicker(_onTick)..start();
    _subscriptions
      ..add(
        widget.motion.tilt.listen(
          (t) => _snow.setGravityFromAccelerometer(t.x, t.y),
          // A device or browser without sensors keeps the default gravity.
          onError: (Object _) {},
        ),
      )
      ..add(
        widget.motion.shakes.listen(
          (strength) => _snow.stir(intensity: strength),
          onError: (Object _) {},
        ),
      );
  }

  @override
  void didUpdateWidget(SnowGlobe oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?._state = null;
      widget.controller?._state = this;
    }
    // A new city gets a fresh flurry.
    if (oldWidget.scene != widget.scene) _snow.stir(intensity: 1.5);
  }

  void _onTick(Duration elapsed) {
    final dt = (elapsed - _last).inMicroseconds / 1e6;
    _last = elapsed;
    _snow.update(dt);
    _frame.value++;
    if (widget.scene.pixelArt != null) {
      // Ease toward the gravity's direction so the layers glide, not jump.
      final next =
          _tilt.value + (_snow.gravityX - _tilt.value) * min(1, dt * 4);
      if ((next - _tilt.value).abs() > 1e-4) _tilt.value = next;
    }
  }

  void _onDrag(DragUpdateDetails details, double width) {
    // Dragging pushes the snow the way the finger moves.
    final push = details.delta / width * 8;
    _snow.stir(
      intensity: 0.12,
      directionX: push.dx.clamp(-1.5, 1.5),
      directionY: push.dy.clamp(-1.5, 1.5),
      swirl: 0.15,
    );
  }

  @override
  void dispose() {
    for (final s in _subscriptions) {
      s.cancel();
    }
    if (widget.controller?._state == this) widget.controller?._state = null;
    _ticker.dispose();
    _frame.dispose();
    _tilt.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        if (size.width > 0) {
          final height = size.height / size.width;
          final snowLine = widget.scene.snowLine;
          if ((height - _snow.height).abs() > 1e-3 ||
              snowLine != _snow.groundLevel) {
            _snow.resize(height: height, groundLevel: snowLine);
          }
        }
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onPanUpdate: (d) => _onDrag(d, size.width),
          child: Semantics(
            label:
                'Snow globe of ${widget.scene.city}. Tilt or shake your '
                'phone, or drag to stir the snow.',
            child: Stack(
              fit: StackFit.expand,
              children: [
                RepaintBoundary(
                  child: widget.scene.pixelArt != null
                      ? PixelSceneView(scene: widget.scene, tilt: _tilt)
                      : CustomPaint(painter: ScenePainter(widget.scene)),
                ),
                RepaintBoundary(
                  child: CustomPaint(
                    painter: SnowPainter(snow: _snow, repaint: _frame),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
