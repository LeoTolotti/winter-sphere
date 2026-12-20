import 'dart:async';

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../motion/motion_source.dart';
import '../snow/snow_system.dart';
import 'glass_painter.dart';
import 'globe_geometry.dart';
import 'scene_painter.dart';
import 'snow_painter.dart';

/// The interactive globe: still scene, falling snow and glass, driven by the
/// phone's motion or by dragging on the screen.
class SnowGlobe extends StatefulWidget {
  const SnowGlobe({super.key, required this.motion, this.controller});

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
  late final Ticker _ticker;
  Duration _last = Duration.zero;
  final _subscriptions = <StreamSubscription<Object>>[];

  @override
  void initState() {
    super.initState();
    widget.controller?._state = this;
    // The app opens with snow already swirling, as if just shaken.
    _snow.stir(intensity: 0.9);
    _ticker = createTicker(_onTick)..start();
    _listen();
  }

  void _listen() {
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

  void _onTick(Duration elapsed) {
    final dt = (elapsed - _last).inMicroseconds / 1e6;
    _last = elapsed;
    _snow.update(dt);
    _frame.value++;
  }

  void _onDrag(DragUpdateDetails details, double radius) {
    // Dragging pushes the snow the way the finger moves, scaled to the globe.
    final push = details.delta / radius * 6;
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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1 / GlobeGeometry.aspectRatio,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final radius = GlobeGeometry(constraints.biggest).radius;
          return GestureDetector(
            onPanUpdate: (d) => _onDrag(d, radius),
            child: Semantics(
              label:
                  'Snow globe. Tilt or shake your phone, or drag to stir '
                  'the snow.',
              child: Stack(
                fit: StackFit.expand,
                children: [
                  const RepaintBoundary(
                    child: CustomPaint(painter: ScenePainter()),
                  ),
                  RepaintBoundary(
                    child: CustomPaint(
                      painter: SnowPainter(snow: _snow, repaint: _frame),
                    ),
                  ),
                  const RepaintBoundary(
                    child: CustomPaint(painter: GlassPainter()),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
