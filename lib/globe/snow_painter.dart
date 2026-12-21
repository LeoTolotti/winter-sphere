import 'dart:typed_data';
import 'dart:ui' show PointMode;

import 'package:flutter/foundation.dart' show Listenable;
import 'package:flutter/rendering.dart';

import '../snow/snow_system.dart';
import '../theme/palette.dart';

/// Draws the flakes over the whole screen. Repaints on every tick of
/// [repaint] without rebuilding any widget, and draws each depth layer in a
/// single `drawRawPoints` call: far flakes small, faint and soft, near ones
/// large, bright and sharper.
class SnowPainter extends CustomPainter {
  SnowPainter({required this.snow, required Listenable super.repaint});

  final SnowSystem snow;

  static const _sizes = [1.9, 3.4, 5.6];
  static const _opacities = [0.35, 0.66, 0.92];

  /// Blur radius per layer, in logical pixels at the base scale.
  static const _blurs = [1.2, 0.6, 0.6];

  /// Build with `--dart-define=SNOW_LAYER_COLORS=true` to paint each depth
  /// in its own solid colour (far green, middle red, near yellow) and see
  /// where each one settles.
  static const _layerColors = bool.fromEnvironment('SNOW_LAYER_COLORS');
  static const _debugColors = [
    Color(0xFF00FF00),
    Color(0xFFFF0000),
    Color(0xFFFFFF00),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    // Positions are in screen widths, and flake size follows the width too,
    // so the snow looks the same on a phone and in a desktop browser.
    final w = size.width;
    final scale = (w / 400).clamp(0.8, 1.6);
    for (var layer = 0; layer < 3; layer++) {
      final points = snow.positionsForLayer(layer);
      for (var i = 0; i < points.length; i++) {
        points[i] *= w;
      }
      canvas.drawRawPoints(
        PointMode.points,
        Float32List.view(points.buffer),
        Paint()
          ..color = _layerColors
              ? _debugColors[layer]
              : Palette.snowWhite.withValues(alpha: _opacities[layer])
          ..strokeWidth = _sizes[layer] * scale
          ..strokeCap = StrokeCap.round
          ..maskFilter = MaskFilter.blur(
            BlurStyle.normal,
            _blurs[layer] * scale,
          ),
      );
    }
  }

  @override
  bool shouldRepaint(SnowPainter oldDelegate) => oldDelegate.snow != snow;
}
