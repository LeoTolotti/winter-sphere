import 'dart:typed_data';
import 'dart:ui' show PointMode;

import 'package:flutter/foundation.dart' show Listenable;
import 'package:flutter/rendering.dart';

import '../snow/snow_system.dart';
import '../theme/palette.dart';
import 'globe_geometry.dart';

/// Draws the flakes. Repaints on every tick of [repaint] without rebuilding
/// any widget, and draws each size class in a single `drawRawPoints` call.
class SnowPainter extends CustomPainter {
  SnowPainter({required this.snow, required Listenable super.repaint});

  final SnowSystem snow;

  static const _sizes = [2.2, 3.4, 4.8];
  static const _opacities = [0.55, 0.75, 0.95];

  @override
  void paint(Canvas canvas, Size size) {
    final g = GlobeGeometry(size);
    // Flake size follows the globe, so it looks the same on a phone and a
    // desktop browser.
    final scale = g.radius / 160;

    canvas.save();
    canvas.clipPath(Path()..addOval(g.sphere));
    for (var layer = 0; layer < 3; layer++) {
      final points = snow.positionsForLayer(layer);
      final canvasPoints = Float32List(points.length);
      for (var i = 0; i < points.length; i += 2) {
        canvasPoints[i] = g.center.dx + points[i] * g.radius;
        canvasPoints[i + 1] = g.center.dy + points[i + 1] * g.radius;
      }
      canvas.drawRawPoints(
        PointMode.points,
        canvasPoints,
        Paint()
          ..color = Palette.snowWhite.withValues(alpha: _opacities[layer])
          ..strokeWidth = _sizes[layer] * scale
          ..strokeCap = StrokeCap.round,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(SnowPainter oldDelegate) => oldDelegate.snow != snow;
}
