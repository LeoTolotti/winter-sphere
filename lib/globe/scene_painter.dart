import 'dart:math';

import 'package:flutter/rendering.dart';

import '../theme/palette.dart';
import 'globe_geometry.dart';

/// The still scene inside the glass: night sky, snowy hill, tree and snowman.
class ScenePainter extends CustomPainter {
  const ScenePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final g = GlobeGeometry(size);
    final r = g.radius;
    final c = g.center;

    canvas.save();
    canvas.clipPath(Path()..addOval(g.sphere));

    // Sky: lighter near the hill, as if lit from inside the globe.
    canvas.drawRect(
      g.sphere,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(0, 0.5),
          radius: 0.9,
          colors: [Palette.nightBlue, Palette.softMidnight, Palette.deepNight],
          stops: [0, 0.6, 1],
        ).createShader(g.sphere),
    );

    // Snowy hill.
    final hill = Path()
      ..moveTo(c.dx - r, c.dy + r * 0.52)
      ..quadraticBezierTo(
        c.dx - r * 0.3,
        c.dy + r * 0.32,
        c.dx + r * 0.15,
        c.dy + r * 0.44,
      )
      ..quadraticBezierTo(
        c.dx + r * 0.6,
        c.dy + r * 0.52,
        c.dx + r,
        c.dy + r * 0.40,
      )
      ..lineTo(c.dx + r, c.dy + r)
      ..lineTo(c.dx - r, c.dy + r)
      ..close();
    canvas.drawPath(
      hill,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Palette.snowWhite, Palette.iceBlue.withValues(alpha: 0.9)],
        ).createShader(Rect.fromLTWH(c.dx - r, c.dy + r * 0.3, r * 2, r * 0.7)),
    );

    _paintTree(canvas, Offset(c.dx - r * 0.42, c.dy + r * 0.40), r * 0.62);
    _paintSnowman(canvas, Offset(c.dx + r * 0.22, c.dy + r * 0.46), r * 0.5);

    canvas.restore();
  }

  void _paintTree(Canvas canvas, Offset base, double height) {
    final green = Paint()..color = Palette.forestGreen;
    final w = height * 0.62;
    for (var i = 0; i < 3; i++) {
      final top = base.dy - height + i * height * 0.24;
      final bottom = base.dy - height * 0.08 - (2 - i) * height * 0.18;
      final half = w * (0.32 + i * 0.17);
      canvas.drawPath(
        Path()
          ..moveTo(base.dx, top)
          ..lineTo(base.dx + half, bottom)
          ..lineTo(base.dx - half, bottom)
          ..close(),
        green,
      );
    }
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(base.dx, base.dy - height * 0.04),
        width: height * 0.09,
        height: height * 0.1,
      ),
      Paint()..color = Palette.woodLight,
    );
    // Warm lights. Day 2 makes them blink.
    final light = Paint()..color = Palette.softGold;
    final glow = Paint()
      ..color = Palette.warmCream.withValues(alpha: 0.35)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
    final random = Random(7);
    for (var i = 0; i < 9; i++) {
      final t = 0.2 + random.nextDouble() * 0.7;
      final spread = (t - 0.1) * w * 0.7;
      final p = Offset(
        base.dx + (random.nextDouble() - 0.5) * spread,
        base.dy - height + t * height * 0.85,
      );
      canvas.drawCircle(p, height * 0.035, glow);
      canvas.drawCircle(p, height * 0.018, light);
    }
  }

  void _paintSnowman(Canvas canvas, Offset base, double height) {
    final body = Paint()..color = Palette.snowWhite;
    final shade = Paint()
      ..color = Palette.iceBlue.withValues(alpha: 0.5)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, height * 0.03);
    final bottom = Offset(base.dx, base.dy - height * 0.22);
    final middle = Offset(base.dx, base.dy - height * 0.52);
    final head = Offset(base.dx, base.dy - height * 0.76);
    canvas.drawCircle(
      bottom.translate(height * 0.03, height * 0.03),
      height * 0.24,
      shade,
    );
    canvas.drawCircle(bottom, height * 0.24, body);
    canvas.drawCircle(middle, height * 0.18, body);
    canvas.drawCircle(head, height * 0.13, body);

    // Scarf.
    final scarf = Paint()..color = Palette.mutedRed;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(head.dx, head.dy + height * 0.12),
          width: height * 0.28,
          height: height * 0.06,
        ),
        Radius.circular(height * 0.03),
      ),
      scarf,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          head.dx + height * 0.04,
          head.dy + height * 0.12,
          height * 0.06,
          height * 0.16,
        ),
        Radius.circular(height * 0.03),
      ),
      scarf,
    );

    final coal = Paint()..color = Palette.deepNight;
    canvas.drawCircle(
      head.translate(-height * 0.045, -height * 0.03),
      height * 0.018,
      coal,
    );
    canvas.drawCircle(
      head.translate(height * 0.045, -height * 0.03),
      height * 0.018,
      coal,
    );
    for (var i = 0; i < 3; i++) {
      canvas.drawCircle(
        middle.translate(0, -height * 0.08 + i * height * 0.08),
        height * 0.017,
        coal,
      );
    }
    // Carrot nose.
    canvas.drawPath(
      Path()
        ..moveTo(head.dx, head.dy - height * 0.005)
        ..lineTo(head.dx + height * 0.12, head.dy + height * 0.015)
        ..lineTo(head.dx, head.dy + height * 0.035)
        ..close(),
      Paint()..color = const Color(0xFFE38B3C),
    );
  }

  @override
  bool shouldRepaint(ScenePainter oldDelegate) => false;
}
