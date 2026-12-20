import 'dart:math';
import 'dart:ui';

import '../theme/palette.dart';
import 'paint_kit.dart';

/// Stylised silhouettes of each capital's landmark.
///
/// Every function draws on the ground line [g], centred on [cx], with [s] (the
/// screen width) as the unit. Heights are written as fractions of [s], so a
/// shape reads as "0.3 screen widths tall".
abstract final class Landmarks {
  // ---------------------------------------------------------------- Paris
  static void eiffelTower(Canvas c, double s, double cx, double g) {
    _lattice(
      c,
      s,
      cx,
      g,
      color: Kit.landmark,
      height: 0.98,
      baseHalf: 0.27,
      lights: true,
    );
  }

  // ---------------------------------------------------------------- Tokyo
  static void tokyoTower(Canvas c, double s, double cx, double g) {
    _lattice(
      c,
      s,
      cx,
      g,
      color: const Color(0xFFC8623E),
      height: 0.86,
      baseHalf: 0.2,
      bands: true,
      lights: false,
    );
  }

  /// Mount Fuji behind Tokyo, drawn before the skyline.
  static void mountFuji(Canvas c, Size size, double g) {
    final s = size.width;
    final peak = Offset(s * 0.34, g - s * 0.72);
    final mountain = Path()
      ..moveTo(-s * 0.3, g)
      ..lineTo(peak.dx - s * 0.08, peak.dy)
      ..lineTo(peak.dx + s * 0.08, peak.dy)
      ..lineTo(s * 1.05, g)
      ..close();
    c.drawPath(mountain, Kit.fill(const Color(0xFF2A4763)));
    final snow = Path()
      ..moveTo(peak.dx - s * 0.08, peak.dy)
      ..lineTo(peak.dx + s * 0.08, peak.dy)
      ..lineTo(peak.dx + s * 0.27, peak.dy + s * 0.25)
      ..lineTo(peak.dx + s * 0.17, peak.dy + s * 0.21)
      ..lineTo(peak.dx + s * 0.09, peak.dy + s * 0.27)
      ..lineTo(peak.dx, peak.dy + s * 0.2)
      ..lineTo(peak.dx - s * 0.09, peak.dy + s * 0.28)
      ..lineTo(peak.dx - s * 0.17, peak.dy + s * 0.22)
      ..lineTo(peak.dx - s * 0.27, peak.dy + s * 0.26)
      ..close();
    c.drawPath(snow, Kit.fill(Palette.snowWhite.withValues(alpha: 0.92)));
  }

  /// Shared shape of the Eiffel Tower and Tokyo Tower: arched legs, two
  /// platforms, a tapering top and an antenna.
  static void _lattice(
    Canvas c,
    double s,
    double cx,
    double g, {
    required Color color,
    required double height,
    required double baseHalf,
    bool bands = false,
    bool lights = false,
  }) {
    double y(double h) => g - h * height * s;
    double x(double d) => cx + d * s;
    final paint = Kit.fill(color);
    final k = baseHalf / 0.27;

    // Legs with the arch cut out between them.
    final legs = Path()
      ..fillType = PathFillType.evenOdd
      ..moveTo(x(-0.27 * k), g)
      ..quadraticBezierTo(x(-0.2 * k), y(0.12), x(-0.13 * k), y(0.25))
      ..lineTo(x(0.13 * k), y(0.25))
      ..quadraticBezierTo(x(0.2 * k), y(0.12), x(0.27 * k), g)
      ..close()
      ..moveTo(x(-0.18 * k), g)
      ..quadraticBezierTo(x(0), y(0.3), x(0.18 * k), g)
      ..close();
    c.drawPath(legs, paint);

    // First platform.
    c.drawRect(
      Rect.fromLTRB(x(-0.155 * k), y(0.275), x(0.155 * k), y(0.25)),
      paint,
    );
    // Middle section.
    c.drawPath(
      Path()
        ..moveTo(x(-0.115 * k), y(0.275))
        ..lineTo(x(-0.05 * k), y(0.56))
        ..lineTo(x(0.05 * k), y(0.56))
        ..lineTo(x(0.115 * k), y(0.275))
        ..close(),
      paint,
    );
    // Second platform.
    c.drawRect(
      Rect.fromLTRB(x(-0.068 * k), y(0.585), x(0.068 * k), y(0.56)),
      paint,
    );
    // Upper section and top cabin.
    c.drawPath(
      Path()
        ..moveTo(x(-0.044 * k), y(0.585))
        ..lineTo(x(-0.012 * k), y(0.89))
        ..lineTo(x(0.012 * k), y(0.89))
        ..lineTo(x(0.044 * k), y(0.585))
        ..close(),
      paint,
    );
    c.drawRect(
      Rect.fromLTRB(x(-0.02 * k), y(0.925), x(0.02 * k), y(0.89)),
      paint,
    );
    c.drawRect(Rect.fromLTRB(x(-0.003), y(1.0), x(0.003), y(0.925)), paint);

    if (bands) {
      final white = Kit.fill(Palette.snowWhite.withValues(alpha: 0.85));
      for (final h in [0.4, 0.7, 0.8]) {
        final half = 0.044 + (0.115 - 0.044) * (1 - (h - 0.275) / 0.31);
        final w = h < 0.56 ? half : 0.03;
        c.drawRect(
          Rect.fromLTRB(x(-w * k), y(h + 0.02), x(w * k), y(h)),
          white,
        );
      }
      Kit.light(
        c,
        Offset(x(0), y(1.0)),
        s * 0.006,
        color: const Color(0xFFE05A4E),
      );
    }

    // Snow on the platforms and the cabin roof.
    Kit.snowCap(c, x(-0.155 * k), x(0.155 * k), y(0.275), s);
    Kit.snowCap(c, x(-0.068 * k), x(0.068 * k), y(0.585), s);
    Kit.snowCap(c, x(-0.02 * k), x(0.02 * k), y(0.925), s, thickness: 0.008);

    if (lights) {
      // Sparkles along the edges, like the tower's night lights.
      final random = Random(11);
      for (var i = 0; i < 34; i++) {
        final t = random.nextDouble();
        final side = random.nextBool() ? 1 : -1;
        final h = t * 0.9;
        final half = h < 0.25
            ? 0.27 - (0.27 - 0.13) * (h / 0.25)
            : h < 0.56
            ? 0.115 - (0.115 - 0.05) * ((h - 0.275) / 0.285)
            : 0.044 - (0.044 - 0.012) * ((h - 0.585) / 0.305);
        Kit.light(
          c,
          Offset(x(side * half * k * (0.7 + random.nextDouble() * 0.3)), y(h)),
          s * 0.0045,
        );
      }
    }
  }

  // ---------------------------------------------------------------- London
  static void bigBen(Canvas c, double s, double cx, double g) {
    final paint = Kit.fill(Kit.landmark);
    final dark = Kit.fill(Kit.landmarkDark);
    double y(double h) => g - h * s;

    // Palace of Westminster to the left: long, low, with small pinnacles.
    final palace = Rect.fromLTRB(-s * 0.02, y(0.24), cx - s * 0.07, g);
    c.drawRect(palace, dark);
    for (var x = palace.left + s * 0.02; x < palace.right; x += s * 0.045) {
      c.drawPath(
        Path()
          ..moveTo(x - s * 0.008, palace.top)
          ..lineTo(x, palace.top - s * 0.045)
          ..lineTo(x + s * 0.008, palace.top)
          ..close(),
        dark,
      );
    }
    Kit.snowCap(c, palace.left, palace.right, palace.top, s, thickness: 0.009);
    Kit.windows(c, palace.deflate(s * 0.012), s, Random(3), litChance: 0.55);

    // Clock tower.
    final body = Rect.fromLTRB(cx - s * 0.065, y(0.62), cx + s * 0.065, g);
    c.drawRect(body, paint);
    final belfry = Rect.fromLTRB(
      cx - s * 0.078,
      y(0.74),
      cx + s * 0.078,
      y(0.6),
    );
    c.drawRect(belfry, paint);
    Kit.snowCap(c, belfry.left, belfry.right, belfry.top, s);
    // Clock face, glowing.
    final clock = Offset(cx, y(0.67));
    c.drawCircle(
      clock,
      s * 0.07,
      Paint()
        ..color = Palette.warmCream.withValues(alpha: 0.35)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, s * 0.02),
    );
    c.drawCircle(clock, s * 0.05, Kit.fill(Palette.warmCream));
    final hand = Paint()
      ..color = Palette.deepNight
      ..strokeWidth = s * 0.005
      ..strokeCap = StrokeCap.round;
    c.drawLine(clock, clock.translate(0, -s * 0.035), hand);
    c.drawLine(clock, clock.translate(s * 0.025, s * 0.01), hand);
    // Roof and spire.
    c.drawPath(
      Path()
        ..moveTo(belfry.left, belfry.top)
        ..lineTo(cx - s * 0.03, y(0.88))
        ..lineTo(cx + s * 0.03, y(0.88))
        ..lineTo(belfry.right, belfry.top)
        ..close(),
      paint,
    );
    c.drawPath(
      Path()
        ..moveTo(cx - s * 0.03, y(0.88))
        ..lineTo(cx, y(0.99))
        ..lineTo(cx + s * 0.03, y(0.88))
        ..close(),
      paint,
    );
    c.drawPath(
      Path()
        ..moveTo(cx - s * 0.05, y(0.8))
        ..lineTo(cx, y(0.75))
        ..lineTo(cx + s * 0.05, y(0.8))
        ..lineTo(cx + s * 0.065, y(0.765))
        ..lineTo(cx - s * 0.065, y(0.765))
        ..close(),
      Kit.fill(Palette.snowWhite.withValues(alpha: 0.85)),
    );
    // Tall windows down the tower.
    Kit.windows(
      c,
      Rect.fromLTRB(
        body.left + s * 0.02,
        y(0.55),
        body.right - s * 0.02,
        g - s * 0.03,
      ),
      s,
      Random(5),
      litChance: 0.5,
    );
  }

  // ---------------------------------------------------------------- Rome
  static void colosseum(Canvas c, double s, double cx, double g) {
    double y(double h) => g - h * s;
    final left = cx - s * 0.42;
    final right = cx + s * 0.42;

    // Outer wall: full height on the left, broken down towards the right.
    final outer = Path()
      ..moveTo(left, g)
      ..lineTo(left, y(0.36))
      ..lineTo(cx + s * 0.12, y(0.36))
      ..lineTo(cx + s * 0.16, y(0.31))
      ..lineTo(cx + s * 0.2, y(0.32))
      ..lineTo(cx + s * 0.25, y(0.25))
      ..lineTo(cx + s * 0.3, y(0.26))
      ..lineTo(cx + s * 0.35, y(0.19))
      ..lineTo(right, y(0.18))
      ..lineTo(right, g)
      ..close();
    // Inner wall, visible where the outer one is broken.
    c.drawRect(
      Rect.fromLTRB(cx, y(0.33), right - s * 0.04, g),
      Kit.fill(Kit.landmarkDark),
    );
    c.drawPath(outer, Kit.fill(Kit.landmark));

    c.save();
    c.clipPath(outer);
    // Three tiers of arches, many of them lit from inside.
    final random = Random(9);
    final archW = s * 0.05;
    for (var tier = 0; tier < 3; tier++) {
      final bottom = y(0.02 + tier * 0.1);
      final top = bottom - s * 0.07;
      for (var x = left + s * 0.02; x + archW < right; x += s * 0.068) {
        final arch = Path()
          ..moveTo(x, bottom)
          ..lineTo(x, top + archW / 2)
          ..arcToPoint(
            Offset(x + archW, top + archW / 2),
            radius: Radius.circular(archW / 2),
          )
          ..lineTo(x + archW, bottom)
          ..close();
        final lit = random.nextDouble() < 0.6;
        c.drawPath(
          arch,
          Kit.fill(
            lit
                ? Palette.softGold.withValues(
                    alpha: 0.75 + random.nextDouble() * 0.25,
                  )
                : Kit.buildingFar,
          ),
        );
      }
      // Cornice between tiers, with snow on it.
      Kit.snowCap(c, left, right, bottom - s * 0.085, s, thickness: 0.008);
    }
    c.restore();
    Kit.snowCap(c, left, cx + s * 0.12, y(0.36), s);

    // An Italian stone pine to the left.
    final trunk = Paint()
      ..color = Palette.woodLight
      ..strokeWidth = s * 0.012
      ..strokeCap = StrokeCap.round;
    final base = Offset(cx - s * 0.47, g);
    c.drawLine(base, base.translate(s * 0.03, -s * 0.3), trunk);
    final crown = Rect.fromCenter(
      center: base.translate(s * 0.03, -s * 0.33),
      width: s * 0.26,
      height: s * 0.09,
    );
    c.drawOval(crown, Kit.fill(Palette.forestGreen));
    c.drawOval(
      Rect.fromLTWH(
        crown.left + s * 0.03,
        crown.top - s * 0.006,
        crown.width - s * 0.06,
        crown.height * 0.45,
      ),
      Kit.fill(Palette.snowWhite.withValues(alpha: 0.88)),
    );
  }

  // ---------------------------------------------------------------- Washington
  static void capitol(Canvas c, double s, double cx, double g) {
    double y(double h) => g - h * s;
    final paint = Kit.fill(Kit.landmark);

    // Washington Monument, far left and behind.
    final mx = s * 0.13;
    c.drawPath(
      Path()
        ..moveTo(mx - s * 0.03, g)
        ..lineTo(mx - s * 0.022, y(0.86))
        ..lineTo(mx, y(0.93))
        ..lineTo(mx + s * 0.022, y(0.86))
        ..lineTo(mx + s * 0.03, g)
        ..close(),
      Kit.fill(Kit.landmarkDark),
    );
    Kit.light(c, Offset(mx, y(0.9)), s * 0.006, color: const Color(0xFFE05A4E));

    // Wings.
    final wings = Rect.fromLTRB(cx - s * 0.4, y(0.15), cx + s * 0.4, g);
    c.drawRect(wings, paint);
    Kit.snowCap(c, wings.left, wings.right, wings.top, s);
    Kit.windows(c, wings.deflate(s * 0.015), s, Random(13), litChance: 0.6);
    // Portico with pediment.
    final portico = Rect.fromLTRB(cx - s * 0.13, y(0.2), cx + s * 0.13, g);
    c.drawRect(portico, paint);
    c.drawPath(
      Path()
        ..moveTo(portico.left - s * 0.01, portico.top)
        ..lineTo(cx, y(0.26))
        ..lineTo(portico.right + s * 0.01, portico.top)
        ..close(),
      paint,
    );
    final column = Kit.fill(Palette.warmCream.withValues(alpha: 0.35));
    for (var i = 0; i < 8; i++) {
      final x = portico.left + s * 0.018 + i * s * 0.032;
      c.drawRect(
        Rect.fromLTWH(
          x,
          portico.top + s * 0.015,
          s * 0.008,
          portico.height - s * 0.02,
        ),
        column,
      );
    }
    // Drum with columns.
    final drum = Rect.fromLTRB(cx - s * 0.12, y(0.37), cx + s * 0.12, y(0.24));
    c.drawRect(drum, paint);
    for (var i = 0; i < 9; i++) {
      final x = drum.left + s * 0.012 + i * s * 0.027;
      c.drawRect(
        Rect.fromLTWH(
          x,
          drum.top + s * 0.012,
          s * 0.007,
          drum.height - s * 0.02,
        ),
        Kit.fill(Palette.softGold.withValues(alpha: 0.7)),
      );
    }
    Kit.snowCap(c, drum.left, drum.right, drum.top, s);
    // Dome, lantern and statue.
    final dome = Rect.fromLTRB(
      cx - s * 0.105,
      y(0.53),
      cx + s * 0.105,
      y(0.21),
    );
    c.drawArc(dome, pi, pi, true, paint);
    c.save();
    c.clipPath(Path()..addArc(dome, pi, pi));
    c.drawOval(
      Rect.fromCenter(
        center: Offset(cx, dome.top + s * 0.02),
        width: s * 0.17,
        height: s * 0.07,
      ),
      Kit.fill(Palette.snowWhite.withValues(alpha: 0.9)),
    );
    c.restore();
    c.drawRect(
      Rect.fromLTRB(cx - s * 0.018, y(0.6), cx + s * 0.018, y(0.52)),
      paint,
    );
    Kit.light(c, Offset(cx, y(0.56)), s * 0.007);
    c.drawRect(
      Rect.fromLTRB(cx - s * 0.004, y(0.65), cx + s * 0.004, y(0.6)),
      paint,
    );
  }

  // ---------------------------------------------------------------- Moscow
  static void stBasils(Canvas c, double s, double cx, double g) {
    double y(double h) => g - h * s;
    const brick = Color(0xFF8C4A45);
    final brickPaint = Kit.fill(brick);

    final base = Rect.fromLTRB(cx - s * 0.36, y(0.17), cx + s * 0.36, g);
    c.drawRect(base, brickPaint);
    Kit.snowCap(c, base.left, base.right, base.top, s);
    Kit.windows(c, base.deflate(s * 0.015), s, Random(17), litChance: 0.5);

    // Central tent tower.
    final centre = Rect.fromLTRB(
      cx - s * 0.055,
      y(0.52),
      cx + s * 0.055,
      base.top,
    );
    c.drawRect(centre, brickPaint);
    c.drawPath(
      Path()
        ..moveTo(centre.left - s * 0.01, centre.top)
        ..lineTo(cx, y(0.8))
        ..lineTo(centre.right + s * 0.01, centre.top)
        ..close(),
      Kit.fill(const Color(0xFF4F7F6A)),
    );
    Kit.onionDome(
      c,
      Offset(cx, y(0.79)),
      s * 0.05,
      s * 0.08,
      Palette.softGold,
      s,
    );

    // Side towers with onion domes of different colours.
    const towers = [
      (dx: -0.27, top: 0.36, w: 0.07, color: Color(0xFF4A6FA5)),
      (dx: -0.15, top: 0.42, w: 0.08, color: Color(0xFFB5544C)),
      (dx: 0.15, top: 0.44, w: 0.08, color: Color(0xFF4F7F6A)),
      (dx: 0.27, top: 0.34, w: 0.07, color: Color(0xFFD9B26A)),
    ];
    for (final t in towers) {
      final x = cx + t.dx * s;
      final body = Rect.fromLTRB(
        x - t.w * s / 2,
        y(t.top),
        x + t.w * s / 2,
        base.top,
      );
      c.drawRect(body, brickPaint);
      Kit.windows(
        c,
        body.deflate(s * 0.012),
        s,
        Random(t.dx.hashCode),
        litChance: 0.5,
      );
      Kit.onionDome(
        c,
        Offset(x, body.top),
        t.w * s * 1.3,
        t.w * s * 1.6,
        t.color,
        s,
      );
    }
  }

  // ---------------------------------------------------------------- Berlin
  static void brandenburgGate(Canvas c, double s, double cx, double g) {
    double y(double h) => g - h * s;
    final paint = Kit.fill(Kit.landmark);

    // TV tower behind, to the right.
    final tx = cx + s * 0.33;
    final shaft = Path()
      ..moveTo(tx - s * 0.022, g)
      ..lineTo(tx - s * 0.012, y(0.66))
      ..lineTo(tx + s * 0.012, y(0.66))
      ..lineTo(tx + s * 0.022, g)
      ..close();
    c.drawPath(shaft, Kit.fill(Kit.landmarkDark));
    final sphere = Offset(tx, y(0.7));
    c.drawCircle(sphere, s * 0.055, Kit.fill(const Color(0xFF4D6A88)));
    c.drawRect(
      Rect.fromCenter(center: sphere, width: s * 0.11, height: s * 0.012),
      Kit.fill(Palette.warmCream.withValues(alpha: 0.8)),
    );
    c.drawOval(
      Rect.fromCenter(
        center: sphere.translate(0, -s * 0.038),
        width: s * 0.07,
        height: s * 0.022,
      ),
      Kit.fill(Palette.snowWhite.withValues(alpha: 0.85)),
    );
    c.drawRect(
      Rect.fromLTRB(tx - s * 0.006, y(0.97), tx + s * 0.006, y(0.75)),
      Kit.fill(Kit.landmarkDark),
    );
    Kit.light(
      c,
      Offset(tx, y(0.97)),
      s * 0.006,
      color: const Color(0xFFE05A4E),
    );

    // The gate: steps, six columns lit from below, entablature and attic.
    c.drawRect(Rect.fromLTRB(cx - s * 0.31, y(0.03), cx + s * 0.31, g), paint);
    final colTop = y(0.24);
    for (var i = 0; i < 6; i++) {
      final x = cx - s * 0.27 + i * s * 0.106;
      c.drawRect(Rect.fromLTWH(x, colTop, s * 0.034, y(0.03) - colTop), paint);
      if (i < 5) {
        // Warm light in each passage.
        c.drawRect(
          Rect.fromLTWH(
            x + s * 0.034,
            colTop + s * 0.02,
            s * 0.072,
            y(0.03) - colTop - s * 0.02,
          ),
          Kit.fill(Palette.softGold.withValues(alpha: 0.28)),
        );
      }
    }
    final entablature = Rect.fromLTRB(
      cx - s * 0.3,
      y(0.3),
      cx + s * 0.3,
      colTop,
    );
    c.drawRect(entablature, paint);
    Kit.snowCap(c, entablature.left, entablature.right, entablature.top, s);
    final attic = Rect.fromLTRB(cx - s * 0.16, y(0.35), cx + s * 0.16, y(0.3));
    c.drawRect(attic, paint);
    Kit.snowCap(c, attic.left, attic.right, attic.top, s);
    // Quadriga, simplified.
    final quadriga = Path()
      ..moveTo(cx - s * 0.07, attic.top)
      ..lineTo(cx - s * 0.06, y(0.39))
      ..lineTo(cx - s * 0.02, y(0.4))
      ..lineTo(cx, y(0.45))
      ..lineTo(cx + s * 0.02, y(0.4))
      ..lineTo(cx + s * 0.06, y(0.39))
      ..lineTo(cx + s * 0.07, attic.top)
      ..close();
    c.drawPath(quadriga, Kit.fill(const Color(0xFF4E7A6E)));
  }

  // ---------------------------------------------------------------- Brasília
  static void congresso(Canvas c, double s, double cx, double g) {
    double y(double h) => g - h * s;
    final paint = Kit.fill(Kit.landmark);

    // Twin towers, joined by a bridge.
    for (final dx in [-0.045, 0.045]) {
      final tower = Rect.fromLTRB(
        cx + (dx - 0.036) * s,
        y(0.66),
        cx + (dx + 0.036) * s,
        g,
      );
      c.drawRect(tower, paint);
      final random = Random((dx * 100).round());
      for (var h = 0.1; h < 0.64; h += 0.035) {
        if (random.nextDouble() < 0.4) continue;
        c.drawRect(
          Rect.fromLTRB(
            tower.left + s * 0.008,
            y(h + 0.012),
            tower.right - s * 0.008,
            y(h),
          ),
          Kit.fill(Palette.warmCream.withValues(alpha: 0.75)),
        );
      }
      Kit.snowCap(c, tower.left, tower.right, tower.top, s);
    }
    c.drawRect(
      Rect.fromLTRB(cx - s * 0.01, y(0.47), cx + s * 0.01, y(0.43)),
      paint,
    );

    // Long flat platform.
    final slab = Rect.fromLTRB(cx - s * 0.44, y(0.07), cx + s * 0.44, g);
    c.drawRect(slab, paint);
    Kit.snowCap(c, slab.left, slab.right, slab.top, s);

    // Chamber of Deputies: a bowl facing up, full of snow.
    final bowlX = cx - s * 0.25;
    final bowl = Path()
      ..moveTo(bowlX - s * 0.15, y(0.16))
      ..quadraticBezierTo(bowlX, y(0.03), bowlX + s * 0.15, y(0.16))
      ..close();
    c.drawPath(bowl, paint);
    c.drawOval(
      Rect.fromCenter(
        center: Offset(bowlX, y(0.16)),
        width: s * 0.3,
        height: s * 0.03,
      ),
      Kit.fill(Palette.snowWhite),
    );
    c.drawRect(
      Rect.fromLTRB(bowlX - s * 0.02, y(0.09), bowlX + s * 0.02, slab.top),
      paint,
    );

    // Federal Senate: a dome.
    final domeX = cx + s * 0.25;
    final dome = Rect.fromCenter(
      center: Offset(domeX, slab.top),
      width: s * 0.2,
      height: s * 0.17,
    );
    c.drawArc(dome, pi, pi, true, paint);
    c.save();
    c.clipPath(Path()..addArc(dome, pi, pi));
    c.drawOval(
      Rect.fromCenter(
        center: Offset(domeX, dome.top + s * 0.01),
        width: s * 0.13,
        height: s * 0.05,
      ),
      Kit.fill(Palette.snowWhite.withValues(alpha: 0.92)),
    );
    c.restore();
  }

  // ---------------------------------------------------------------- Madrid
  static void puertaDeAlcala(Canvas c, double s, double cx, double g) {
    double y(double h) => g - h * s;
    final paint = Kit.fill(Kit.landmark);

    // Metrópolis building behind, to the left, with its dark dome.
    final mx = cx - s * 0.33;
    final tower = Rect.fromLTRB(mx - s * 0.07, y(0.38), mx + s * 0.07, g);
    c.drawRect(tower, Kit.fill(Kit.landmarkDark));
    Kit.windows(c, tower.deflate(s * 0.014), s, Random(23), litChance: 0.55);
    final drum = Rect.fromLTRB(
      mx - s * 0.045,
      y(0.45),
      mx + s * 0.045,
      tower.top,
    );
    c.drawRect(drum, Kit.fill(Kit.landmarkDark));
    final dome = Rect.fromCenter(
      center: Offset(mx, drum.top),
      width: s * 0.11,
      height: s * 0.12,
    );
    c.drawArc(dome, pi, pi, true, Kit.fill(const Color(0xFF223346)));
    c.drawOval(
      Rect.fromCenter(
        center: Offset(mx, dome.top + s * 0.012),
        width: s * 0.07,
        height: s * 0.03,
      ),
      Kit.fill(Palette.snowWhite.withValues(alpha: 0.88)),
    );
    Kit.light(c, Offset(mx, dome.top - s * 0.02), s * 0.008);

    // The gate: five openings, three arched in the middle, square at the
    // sides, under a cornice and a central pediment.
    final body = Rect.fromLTRB(cx - s * 0.34, y(0.27), cx + s * 0.34, g);
    final gate = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(body);
    final opening = s * 0.07;
    for (var i = -2; i <= 2; i++) {
      final ox = cx + i * s * 0.13;
      if (i.abs() == 2) {
        gate.addRect(
          Rect.fromLTRB(ox - opening * 0.4, y(0.13), ox + opening * 0.4, g),
        );
      } else {
        gate
          ..moveTo(ox - opening / 2, g)
          ..lineTo(ox - opening / 2, y(0.15))
          ..arcToPoint(
            Offset(ox + opening / 2, y(0.15)),
            radius: Radius.circular(opening / 2),
          )
          ..lineTo(ox + opening / 2, g)
          ..close();
      }
    }
    c.drawPath(gate, paint);
    // Warm light through the arches, from the street behind.
    for (var i = -1; i <= 1; i++) {
      final ox = cx + i * s * 0.13;
      c.drawRect(
        Rect.fromLTRB(ox - opening / 2, y(0.12), ox + opening / 2, g),
        Kit.fill(Palette.softGold.withValues(alpha: 0.22)),
      );
    }
    Kit.snowCap(c, body.left, body.right, body.top, s);
    final pediment = Path()
      ..moveTo(cx - s * 0.13, body.top)
      ..lineTo(cx, y(0.35))
      ..lineTo(cx + s * 0.13, body.top)
      ..close();
    c.drawPath(pediment, paint);
    c.drawPath(
      Path()
        ..moveTo(cx - s * 0.06, y(0.312))
        ..lineTo(cx, y(0.35))
        ..lineTo(cx + s * 0.06, y(0.312))
        ..close(),
      Kit.fill(Palette.snowWhite.withValues(alpha: 0.9)),
    );
    // Statues on the corners.
    for (final dx in [-0.3, 0.3]) {
      c.drawRect(
        Rect.fromCenter(
          center: Offset(cx + dx * s, y(0.29)),
          width: s * 0.03,
          height: s * 0.045,
        ),
        paint,
      );
    }
  }

  // ---------------------------------------------------------------- Beijing
  static void templeOfHeaven(Canvas c, double s, double cx, double g) {
    // Drawn at its natural proportions, then enlarged from its base so it
    // reads as tall as the other landmarks.
    c.save();
    c.translate(cx, g);
    c.scale(1.45);
    c.translate(-cx, -g);
    _templeOfHeaven(c, s, cx, g);
    c.restore();
  }

  static void _templeOfHeaven(Canvas c, double s, double cx, double g) {
    double y(double h) => g - h * s;
    const roof = Color(0xFF2F5C8F);
    const wall = Color(0xFF8E3B36);

    // Three white marble terraces.
    for (var i = 0; i < 3; i++) {
      final half = (0.42 - i * 0.07) * s;
      final top = y(0.03 + i * 0.03);
      c.drawRect(
        Rect.fromLTRB(cx - half, top, cx + half, y(i * 0.03)),
        Kit.fill(const Color(0xFFB9C6D3)),
      );
      Kit.snowCap(c, cx - half, cx + half, top, s, thickness: 0.008);
    }

    // Hall: three round walls, each under a blue conical roof.
    var base = y(0.09);
    const tiers = [
      (wall: 0.2, roof: 0.27, h: 0.09),
      (wall: 0.15, roof: 0.21, h: 0.08),
      (wall: 0.1, roof: 0.15, h: 0.08),
    ];
    for (final t in tiers) {
      final wallRect = Rect.fromLTRB(
        cx - t.wall * s,
        base - t.h * s * 0.55,
        cx + t.wall * s,
        base,
      );
      c.drawRect(wallRect, Kit.fill(wall));
      // Lit lattice windows.
      for (
        var x = wallRect.left + s * 0.02;
        x < wallRect.right - s * 0.02;
        x += s * 0.035
      ) {
        c.drawRect(
          Rect.fromLTWH(
            x,
            wallRect.top + s * 0.01,
            s * 0.018,
            wallRect.height - s * 0.02,
          ),
          Kit.fill(Palette.softGold.withValues(alpha: 0.7)),
        );
      }
      final roofTop = wallRect.top - t.h * s * 0.45;
      final roofPath = Path()
        ..moveTo(cx - t.roof * s, wallRect.top + s * 0.006)
        ..quadraticBezierTo(
          cx - t.roof * s * 0.55,
          roofTop + s * 0.01,
          cx,
          roofTop,
        )
        ..quadraticBezierTo(
          cx + t.roof * s * 0.55,
          roofTop + s * 0.01,
          cx + t.roof * s,
          wallRect.top + s * 0.006,
        )
        ..close();
      c.drawPath(roofPath, Kit.fill(roof));
      // Snow lying on the upper half of each roof.
      c.save();
      c.clipPath(roofPath);
      c.drawRect(
        Rect.fromLTRB(
          cx - t.roof * s,
          roofTop,
          cx + t.roof * s,
          roofTop + (wallRect.top - roofTop) * 0.5,
        ),
        Kit.fill(Palette.snowWhite.withValues(alpha: 0.9)),
      );
      c.restore();
      base = roofTop + s * 0.012;
    }
    // Gold finial.
    c.drawCircle(
      Offset(cx, base - s * 0.02),
      s * 0.014,
      Kit.fill(Palette.softGold),
    );
    c.drawRect(
      Rect.fromCenter(
        center: Offset(cx, base - s * 0.045),
        width: s * 0.006,
        height: s * 0.035,
      ),
      Kit.fill(Palette.softGold),
    );
  }

  // ---------------------------------------------------------------- Ottawa
  static void peaceTower(Canvas c, double s, double cx, double g) {
    double y(double h) => g - h * s;
    final paint = Kit.fill(Kit.landmark);
    const copper = Color(0xFF5E8F80);

    // Centre Block: a long gothic building with a copper roof.
    final block = Rect.fromLTRB(cx - s * 0.44, y(0.2), cx + s * 0.44, g);
    c.drawRect(block, Kit.fill(Kit.landmarkDark));
    c.drawPath(
      Path()
        ..moveTo(block.left, block.top)
        ..lineTo(block.left + s * 0.03, block.top - s * 0.05)
        ..lineTo(block.right - s * 0.03, block.top - s * 0.05)
        ..lineTo(block.right, block.top)
        ..close(),
      Kit.fill(copper),
    );
    Kit.snowCap(
      c,
      block.left + s * 0.03,
      block.right - s * 0.03,
      block.top - s * 0.05,
      s,
    );
    Kit.windows(c, block.deflate(s * 0.014), s, Random(31), litChance: 0.6);

    // Peace Tower, with a clock and a green pyramid roof.
    final tower = Rect.fromLTRB(cx - s * 0.06, y(0.62), cx + s * 0.06, g);
    c.drawRect(tower, paint);
    Kit.windows(
      c,
      Rect.fromLTRB(
        tower.left + s * 0.02,
        y(0.42),
        tower.right - s * 0.02,
        y(0.22),
      ),
      s,
      Random(37),
      litChance: 0.7,
    );
    final clock = Offset(cx, y(0.52));
    c.drawCircle(
      clock,
      s * 0.055,
      Paint()
        ..color = Palette.warmCream.withValues(alpha: 0.3)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, s * 0.018),
    );
    c.drawCircle(clock, s * 0.036, Kit.fill(Palette.warmCream));
    final hand = Paint()
      ..color = Palette.deepNight
      ..strokeWidth = s * 0.004
      ..strokeCap = StrokeCap.round;
    c.drawLine(clock, clock.translate(0, -s * 0.025), hand);
    c.drawLine(clock, clock.translate(-s * 0.018, s * 0.008), hand);
    Kit.snowCap(c, tower.left, tower.right, tower.top, s);
    final pyramid = Path()
      ..moveTo(tower.left - s * 0.008, tower.top)
      ..lineTo(cx, y(0.84))
      ..lineTo(tower.right + s * 0.008, tower.top)
      ..close();
    c.drawPath(pyramid, Kit.fill(copper));
    c.drawPath(
      Path()
        ..moveTo(cx - s * 0.03, y(0.74))
        ..lineTo(cx, y(0.84))
        ..lineTo(cx + s * 0.03, y(0.74))
        ..close(),
      Kit.fill(Palette.snowWhite.withValues(alpha: 0.88)),
    );
    c.drawRect(
      Rect.fromLTRB(cx - s * 0.003, y(0.9), cx + s * 0.003, y(0.84)),
      paint,
    );
    Kit.light(c, Offset(cx, y(0.9)), s * 0.005);
  }

  // ---------------------------------------------------------------- Buenos Aires
  static void obelisco(Canvas c, double s, double cx, double g) {
    double y(double h) => g - h * s;

    // Avenida 9 de Julio: rows of street lights leading to the obelisk.
    for (var i = 0; i < 6; i++) {
      final dx = (0.12 + i * 0.065) * s;
      for (final side in [-1, 1]) {
        final base = Offset(cx + side * dx, g);
        c.drawLine(
          base,
          base.translate(0, -s * 0.09),
          Paint()
            ..color = Kit.landmarkDark
            ..strokeWidth = s * 0.004,
        );
        Kit.light(c, base.translate(0, -s * 0.09), s * 0.006);
      }
    }

    // The obelisk: white, tall, with a small window near the top.
    final shaft = Path()
      ..moveTo(cx - s * 0.05, g)
      ..lineTo(cx - s * 0.03, y(0.78))
      ..lineTo(cx, y(0.86))
      ..lineTo(cx + s * 0.03, y(0.78))
      ..lineTo(cx + s * 0.05, g)
      ..close();
    c.drawPath(shaft, Kit.fill(const Color(0xFF9FB1C4)));
    // A soft floodlight from the base.
    c.drawPath(
      shaft,
      Paint()
        ..shader = Gradient.linear(Offset(cx, g), Offset(cx, y(0.86)), [
          Palette.warmCream.withValues(alpha: 0.45),
          Palette.warmCream.withValues(alpha: 0),
        ]),
    );
    c.drawRect(
      Rect.fromCenter(
        center: Offset(cx, y(0.76)),
        width: s * 0.014,
        height: s * 0.02,
      ),
      Kit.fill(Palette.softGold),
    );
    // Snow on the pyramid tip.
    c.drawPath(
      Path()
        ..moveTo(cx - s * 0.018, y(0.81))
        ..lineTo(cx, y(0.86))
        ..lineTo(cx + s * 0.018, y(0.81))
        ..close(),
      Kit.fill(Palette.snowWhite.withValues(alpha: 0.92)),
    );
  }
}
