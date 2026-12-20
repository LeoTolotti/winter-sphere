import 'package:flutter/rendering.dart';

import '../theme/palette.dart';
import 'globe_geometry.dart';

/// The glass in front of the scene and the wooden base below it.
class GlassPainter extends CustomPainter {
  const GlassPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final g = GlobeGeometry(size);
    final r = g.radius;
    final c = g.center;

    // Base: a wooden plinth with a thin gold band.
    final baseTop = c.dy + r * 0.82;
    final base = Path()
      ..moveTo(c.dx - r * 0.78, baseTop)
      ..lineTo(c.dx + r * 0.78, baseTop)
      ..lineTo(c.dx + r * 0.95, baseTop + r * 0.42)
      ..lineTo(c.dx - r * 0.95, baseTop + r * 0.42)
      ..close();
    canvas.drawPath(
      base,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Palette.woodLight, Palette.woodDark],
        ).createShader(base.getBounds()),
    );
    canvas.drawRect(
      Rect.fromLTWH(c.dx - r * 0.84, baseTop + r * 0.12, r * 1.68, r * 0.035),
      Paint()..color = Palette.softGold.withValues(alpha: 0.85),
    );

    // Glass: faint tint at the edge, a soft reflection, and a thin rim.
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0x00FFFFFF),
            Palette.iceBlue.withValues(alpha: 0.10),
            Palette.iceBlue.withValues(alpha: 0.28),
          ],
          stops: const [0.0, 0.82, 1.0],
        ).createShader(g.sphere),
    );
    final highlight = Rect.fromCircle(
      center: c.translate(-r * 0.12, -r * 0.12),
      radius: r * 0.78,
    );
    canvas.drawArc(
      highlight,
      3.55,
      1.0,
      false,
      Paint()
        ..color = Palette.snowWhite.withValues(alpha: 0.32)
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.06
        ..strokeCap = StrokeCap.round
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.02),
    );
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..color = Palette.snowWhite.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(GlassPainter oldDelegate) => false;
}
