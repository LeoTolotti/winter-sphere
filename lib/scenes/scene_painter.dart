import 'dart:math';

import 'package:flutter/rendering.dart';

import '../theme/palette.dart';
import 'city_scene.dart';
import 'paint_kit.dart';

/// Which part of a scene to paint. Pixel-art scenes take only the sky and
/// the snowy ground from here and draw the rest from images.
enum ScenePart { all, sky, ground }

/// Paints a whole scene: sky, moon and stars, city, landmark, snowy ground
/// and the snowman in front. Works at any size, so the scene menu reuses it
/// for the thumbnails.
class ScenePainter extends CustomPainter {
  const ScenePainter(
    this.scene, {
    this.showForeground = true,
    this.part = ScenePart.all,
  });

  final CityScene scene;
  final ScenePart part;

  /// Trees and snowman in front. Hidden in thumbnails, where they would cover
  /// the landmark.
  final bool showForeground;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final ground = size.height * groundLevel;
    final full = Offset.zero & size;

    if (part == ScenePart.ground) {
      _ground(canvas, size, ground);
      return;
    }

    canvas.drawRect(
      full,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [scene.skyTop, scene.skyBottom],
        ).createShader(Rect.fromLTRB(0, 0, s, ground)),
    );

    _stars(canvas, size, ground);
    // The pixel-art sky strip brings its own moon.
    if (part == ScenePart.sky) return;
    _moon(canvas, Offset(s * scene.moonX, size.height * 0.13), s * 0.07);

    scene.backdrop?.call(canvas, size, ground);
    Kit.skyline(
      canvas,
      size,
      ground,
      scene.skylineSeed + 100,
      scene.skylineHeight * 0.75,
      Kit.buildingFar,
    );
    Kit.skyline(
      canvas,
      size,
      ground,
      scene.skylineSeed,
      scene.skylineHeight,
      Kit.building,
    );
    scene.landmark(canvas, s, s * scene.landmarkX, ground);

    _ground(canvas, size, ground);
    if (showForeground) {
      Kit.pine(
        canvas,
        Offset(s * 0.08, ground + s * 0.03),
        s * 0.22,
        lights: true,
      );
      Kit.pine(canvas, Offset(s * 0.2, ground + s * 0.05), s * 0.15);
      Kit.snowman(canvas, Offset(s * 0.84, ground + s * 0.06), s * 0.2);
    }
  }

  void _stars(Canvas canvas, Size size, double ground) {
    final random = Random(scene.skylineSeed * 7 + 3);
    final star = Paint();
    for (var i = 0; i < 70; i++) {
      final p = Offset(
        random.nextDouble() * size.width,
        random.nextDouble() * ground * 0.6,
      );
      star.color = Palette.snowWhite.withValues(
        alpha: 0.2 + random.nextDouble() * 0.5,
      );
      canvas.drawCircle(p, 0.6 + random.nextDouble() * 0.9, star);
    }
  }

  void _moon(Canvas canvas, Offset centre, double radius) {
    canvas.drawCircle(
      centre,
      radius * 2.2,
      Paint()
        ..color = Palette.warmCream.withValues(alpha: 0.12)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, radius),
    );
    canvas.drawCircle(centre, radius, Kit.fill(Palette.warmCream));
    // Crescent: a sky-coloured circle over the moon.
    canvas.drawCircle(
      centre.translate(radius * 0.45, -radius * 0.2),
      radius * 0.88,
      Kit.fill(scene.skyTop),
    );
  }

  void _ground(Canvas canvas, Size size, double ground) {
    final s = size.width;
    final snow = Path()
      ..moveTo(0, ground + s * 0.01)
      ..quadraticBezierTo(s * 0.25, ground - s * 0.015, s * 0.5, ground)
      ..quadraticBezierTo(s * 0.75, ground + s * 0.015, s, ground - s * 0.005)
      ..lineTo(s, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      snow,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Palette.snowWhite, Palette.iceBlue.withValues(alpha: 0.95)],
        ).createShader(Rect.fromLTRB(0, ground, s, size.height)),
    );
  }

  @override
  bool shouldRepaint(ScenePainter oldDelegate) =>
      oldDelegate.scene != scene ||
      oldDelegate.showForeground != showForeground ||
      oldDelegate.part != part;
}
