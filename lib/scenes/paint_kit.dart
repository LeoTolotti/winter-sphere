import 'dart:math';
import 'dart:ui';

import '../theme/palette.dart';

/// Small drawing helpers shared by every scene.
abstract final class Kit {
  /// Silhouettes are a little lighter than the sky, as if lit by the city.
  static const building = Color(0xFF2C4560);
  static const buildingFar = Color(0xFF223850);
  static const landmark = Color(0xFF3A5674);
  static const landmarkDark = Color(0xFF2E4862);
  static const window = Palette.warmCream;

  static Paint fill(Color color) => Paint()..color = color;

  /// A strip of snow on a ledge or roof between [left] and [right] at [y].
  static void snowCap(
    Canvas canvas,
    double left,
    double right,
    double y,
    double s, {
    double thickness = 0.012,
  }) {
    final t = thickness * s;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(
          left - t * 0.3,
          y - t * 0.9,
          right + t * 0.3,
          y + t * 0.3,
        ),
        Radius.circular(t * 0.6),
      ),
      fill(Palette.snowWhite),
    );
  }

  /// A warm light with a soft glow around it.
  static void light(
    Canvas canvas,
    Offset at,
    double radius, {
    Color color = Palette.softGold,
  }) {
    canvas.drawCircle(
      at,
      radius * 2.6,
      Paint()
        ..color = Palette.warmCream.withValues(alpha: 0.28)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, radius * 1.6),
    );
    canvas.drawCircle(at, radius, fill(color));
  }

  /// Lit and dark windows in a grid inside [area].
  static void windows(
    Canvas canvas,
    Rect area,
    double s,
    Random random, {
    double litChance = 0.45,
  }) {
    final w = s * 0.012;
    final h = s * 0.016;
    final gapX = s * 0.022;
    final gapY = s * 0.03;
    for (var y = area.top + gapY * 0.6; y + h < area.bottom; y += gapY) {
      for (var x = area.left + gapX * 0.5; x + w < area.right; x += gapX) {
        if (random.nextDouble() > litChance) continue;
        final alpha = 0.55 + random.nextDouble() * 0.45;
        canvas.drawRect(
          Rect.fromLTWH(x, y, w, h),
          fill(window.withValues(alpha: alpha)),
        );
      }
    }
  }

  /// A row of generic buildings across the screen, behind the landmark.
  static void skyline(
    Canvas canvas,
    Size size,
    double ground,
    int seed,
    double maxHeight,
    Color color,
  ) {
    final s = size.width;
    final random = Random(seed);
    var x = -s * 0.02;
    while (x < size.width) {
      final w = s * (0.07 + random.nextDouble() * 0.09);
      final h = s * maxHeight * (0.35 + random.nextDouble() * 0.65);
      final rect = Rect.fromLTWH(x, ground - h, w, h + 1);
      canvas.drawRect(rect, fill(color));
      // Some roofs are pitched, most are flat with snow on top.
      if (random.nextDouble() < 0.3) {
        final roof = Path()
          ..moveTo(rect.left, rect.top)
          ..lineTo(rect.center.dx, rect.top - w * 0.35)
          ..lineTo(rect.right, rect.top)
          ..close();
        canvas.drawPath(roof, fill(color));
        canvas.drawPath(
          Path()
            ..moveTo(rect.center.dx - w * 0.18, rect.top - w * 0.17)
            ..lineTo(rect.center.dx, rect.top - w * 0.35)
            ..lineTo(rect.center.dx + w * 0.18, rect.top - w * 0.17)
            ..close(),
          fill(Palette.snowWhite.withValues(alpha: 0.9)),
        );
      } else {
        snowCap(canvas, rect.left, rect.right, rect.top, s, thickness: 0.009);
      }
      windows(canvas, rect.deflate(s * 0.006), s, random, litChance: 0.3);
      x += w + s * (random.nextDouble() * 0.012);
    }
  }

  /// An onion dome sitting on [base] (bottom centre), [w] wide, [h] tall.
  static void onionDome(
    Canvas canvas,
    Offset base,
    double w,
    double h,
    Color color,
    double s,
  ) {
    final x = base.dx;
    final y = base.dy;
    final dome = Path()
      ..moveTo(x - w * 0.42, y)
      ..cubicTo(
        x - w * 0.75,
        y - h * 0.35,
        x - w * 0.45,
        y - h * 0.62,
        x,
        y - h * 0.86,
      )
      ..cubicTo(
        x + w * 0.45,
        y - h * 0.62,
        x + w * 0.75,
        y - h * 0.35,
        x + w * 0.42,
        y,
      )
      ..close();
    canvas.drawPath(dome, fill(color));
    // Snow on the shoulders of the dome.
    canvas.save();
    canvas.clipPath(dome);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(x, y - h * 0.62),
        width: w * 1.1,
        height: h * 0.34,
      ),
      fill(Palette.snowWhite.withValues(alpha: 0.92)),
    );
    canvas.restore();
    // Spike and small gold cross on top.
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(x, y - h * 0.93),
        width: s * 0.004,
        height: h * 0.16,
      ),
      fill(Palette.softGold),
    );
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(x, y - h * 0.96),
        width: s * 0.014,
        height: s * 0.003,
      ),
      fill(Palette.softGold),
    );
  }

  /// A small snowy pine, [height] tall, standing on [base].
  static void pine(
    Canvas canvas,
    Offset base,
    double height, {
    bool lights = false,
  }) {
    final w = height * 0.6;
    for (var i = 0; i < 3; i++) {
      final top = base.dy - height + i * height * 0.24;
      final bottom = base.dy - height * 0.1 - (2 - i) * height * 0.18;
      final half = w * (0.3 + i * 0.18);
      final tier = Path()
        ..moveTo(base.dx, top)
        ..lineTo(base.dx + half, bottom)
        ..lineTo(base.dx - half, bottom)
        ..close();
      canvas.drawPath(tier, fill(Palette.forestGreen));
      // Snow resting on the upper part of each tier.
      canvas.drawPath(
        Path()
          ..moveTo(base.dx, top)
          ..lineTo(base.dx + half * 0.45, top + (bottom - top) * 0.45)
          ..lineTo(base.dx - half * 0.45, top + (bottom - top) * 0.45)
          ..close(),
        fill(Palette.snowWhite.withValues(alpha: 0.85)),
      );
    }
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(base.dx, base.dy - height * 0.06),
        width: height * 0.09,
        height: height * 0.12,
      ),
      fill(Palette.woodLight),
    );
    if (!lights) return;
    final random = Random(7);
    for (var i = 0; i < 8; i++) {
      final t = 0.25 + random.nextDouble() * 0.65;
      final spread = (t - 0.1) * w * 0.65;
      light(
        canvas,
        Offset(
          base.dx + (random.nextDouble() - 0.5) * spread,
          base.dy - height + t * height * 0.85,
        ),
        height * 0.018,
      );
    }
  }

  /// The snowman, [height] tall, standing on [base].
  static void snowman(Canvas canvas, Offset base, double height) {
    final body = fill(Palette.snowWhite);
    final shade = Paint()
      ..color = Palette.iceBlue.withValues(alpha: 0.55)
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

    final scarf = fill(Palette.mutedRed);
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
    final coal = fill(Palette.deepNight);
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
    canvas.drawPath(
      Path()
        ..moveTo(head.dx, head.dy - height * 0.005)
        ..lineTo(head.dx + height * 0.12, head.dy + height * 0.015)
        ..lineTo(head.dx, head.dy + height * 0.035)
        ..close(),
      fill(const Color(0xFFE38B3C)),
    );
  }
}
