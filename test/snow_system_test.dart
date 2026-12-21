import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:snow_globe/snow/snow_system.dart';

void main() {
  SnowSystem make() =>
      SnowSystem(flakeCount: 150, height: 2, random: Random(42));

  void run(SnowSystem snow, double seconds) {
    for (var t = 0.0; t < seconds; t += 1 / 60) {
      snow.update(1 / 60);
    }
  }

  double average(SnowSystem s, double Function(int) f) =>
      List.generate(s.flakeCount, f).reduce((a, b) => a + b) / s.flakeCount;

  test('flakes stay on screen and above the ground after hard shakes', () {
    final snow = make();
    for (var i = 0; i < 20; i++) {
      snow.stir(intensity: 3);
      run(snow, 0.5);
      for (var f = 0; f < snow.flakeCount; f++) {
        expect(snow.x(f), inInclusiveRange(0, 1));
        expect(snow.y(f), inInclusiveRange(0, snow.floor));
      }
    }
  });

  test('with the phone upright, snow settles on the ground and stops', () {
    final snow = make()..stir(intensity: 1.5);
    run(snow, 25);
    expect(average(snow, snow.y), greaterThan(snow.floor - 0.05));
    expect(average(snow, snow.speed), lessThan(0.02));
  });

  test('tilting the phone right slides the snow to the right edge', () {
    final snow = make();
    run(snow, 20);
    // Right edge down: the accelerometer reads negative x.
    snow.setGravityFromAccelerometer(-9.8, 0);
    run(snow, 15);
    expect(average(snow, snow.x), greaterThan(0.9));
  });

  test('a phone lying flat keeps the default downward fall', () {
    final snow = make()..setGravityFromAccelerometer(0.3, 0.2);
    expect(snow.gravityX, 0);
    expect(snow.gravityY, 1);
  });

  test('shaking throws the settled snow back up into the air', () {
    final snow = make();
    run(snow, 25);
    final settled = average(snow, snow.y);
    snow.stir(intensity: 2);
    run(snow, 0.6);
    expect(average(snow, snow.y), lessThan(settled - 0.3));
  });

  test('resizing keeps flakes above the new ground', () {
    final snow = make();
    run(snow, 25);
    snow.resize(height: 1.2);
    for (var f = 0; f < snow.flakeCount; f++) {
      expect(snow.y(f), lessThanOrEqualTo(snow.floor));
    }
  });

  test('a long frame is capped instead of throwing snow off screen', () {
    final snow = make()..stir(intensity: 2);
    snow.update(5);
    for (var f = 0; f < snow.flakeCount; f++) {
      expect(snow.x(f).isFinite && snow.y(f).isFinite, isTrue);
    }
  });

  test('every flake is drawn in exactly one size class', () {
    final snow = make();
    final total = [
      0,
      1,
      2,
    ].map((l) => snow.positionsForLayer(l).length ~/ 2).reduce((a, b) => a + b);
    expect(total, snow.flakeCount);
  });

  test('snow near the bottom of a tall screen is still within the floor', () {
    final snow = SnowSystem(flakeCount: 50, height: 2.2, random: Random(1));
    expect(snow.floor, closeTo(2.2 * 0.84, 1e-9));
    expect(snow.groundLevel, 0.84);
    for (var f = 0; f < snow.flakeCount; f++) {
      expect(snow.y(f), lessThanOrEqualTo(snow.floor));
      expect(sqrt(snow.x(f) * snow.x(f)), lessThanOrEqualTo(1));
    }
  });

  group('depth layers', () {
    // A tall screen, so no flake reaches the ground during these checks.
    SnowSystem tall() =>
        SnowSystem(flakeCount: 600, height: 20, random: Random(7));

    List<double> perLayer(SnowSystem s, double Function(int) f) {
      final sums = [0.0, 0.0, 0.0];
      final counts = [0, 0, 0];
      for (var i = 0; i < s.flakeCount; i++) {
        sums[s.layer[i]] += f(i);
        counts[s.layer[i]]++;
      }
      return [for (var l = 0; l < 3; l++) sums[l] / counts[l]];
    }

    test('the far layer has the most flakes and the near one the fewest', () {
      final counts = [0, 0, 0];
      for (final l in tall().layer) {
        counts[l]++;
      }
      expect(counts[0], greaterThan(counts[1]));
      expect(counts[1], greaterThan(counts[2]));
    });

    test('near flakes fall faster than far ones', () {
      final snow = tall();
      final start = List.generate(snow.flakeCount, snow.y);
      run(snow, 1);
      final fall = perLayer(snow, (i) => snow.y(i) - start[i]);
      // Clear gaps, not just an order that chance could produce.
      expect(fall[2], greaterThan(fall[1] * 1.2));
      expect(fall[1], greaterThan(fall[0] * 1.3));
    });

    test('a sideways tilt swings near flakes more than far ones', () {
      final snow = tall()..setGravityFromAccelerometer(-9.8, 0);
      final start = List.generate(snow.flakeCount, snow.x);
      run(snow, 0.5);
      final swing = perLayer(snow, (i) => snow.x(i) - start[i]);
      expect(swing[2], greaterThan(swing[1] * 1.3));
      expect(swing[1], greaterThan(swing[0] * 1.5));
    });

    test('a shake throws near flakes harder than far ones', () {
      final snow = tall()..stir(intensity: 1, swirl: 0);
      final speed = perLayer(snow, snow.speed);
      expect(speed[2], greaterThan(speed[1] * 1.1));
      expect(speed[1], greaterThan(speed[0] * 1.1));
    });
  });

  group('outlines', () {
    // A building from x 0.3 to 0.7 whose roof is at height 1; open floor
    // (1.68 on a screen 2 tall) on both sides.
    SnowSurface building() => SnowSurface(
      Float64List.fromList([
        for (var k = 0; k <= 100; k++) k >= 30 && k <= 70 ? 1.0 : double.nan,
      ]),
      left: 0,
      width: 1,
    );

    bool overRoof(SnowSystem s, int i) => s.x(i) > 0.32 && s.x(i) < 0.68;

    test('snow lands on the roof and on the floor beside it', () {
      final snow = make()..setSurfaces([building(), building(), building()]);
      run(snow, 25);
      for (var i = 0; i < snow.flakeCount; i++) {
        if (overRoof(snow, i)) {
          expect(snow.y(i), inInclusiveRange(0.98, 1.0), reason: 'flake $i');
        } else if (snow.x(i) < 0.28 || snow.x(i) > 0.72) {
          expect(snow.y(i), greaterThan(snow.floor - 0.04));
        }
      }
    });

    test('each depth lands only on its own outline', () {
      final snow = make()..setSurfaces([null, building(), null]);
      run(snow, 25);
      for (var i = 0; i < snow.flakeCount; i++) {
        if (!overRoof(snow, i)) continue;
        if (snow.layer[i] == 1) {
          expect(snow.y(i), lessThanOrEqualTo(1.0));
        } else {
          expect(snow.y(i), greaterThan(snow.floor - 0.04));
        }
      }
    });

    test('a tilt piles snow against the wall instead of up it', () {
      final snow = make()..setSurfaces([building(), building(), building()]);
      run(snow, 25);
      final leftOnFloor = [
        for (var i = 0; i < snow.flakeCount; i++)
          if (snow.x(i) < 0.29 && snow.y(i) > 1.5) i,
      ];
      expect(leftOnFloor, isNotEmpty);
      snow.setGravityFromAccelerometer(-9.8, 0); // right edge down
      run(snow, 10);
      for (final i in leftOnFloor) {
        expect(snow.x(i), lessThan(0.31), reason: 'flake $i');
        expect(snow.y(i), greaterThan(1.5));
      }
    });

    test('settled snow rides along when the outline slides', () {
      final snow = make()..setSurfaces([building(), building(), building()]);
      run(snow, 25);
      final onRoof = [
        for (var i = 0; i < snow.flakeCount; i++)
          if (snow.x(i) > 0.4 && snow.x(i) < 0.6 && snow.y(i) < 1.01) i,
      ];
      expect(onRoof, isNotEmpty);
      final before = [for (final i in onRoof) snow.x(i)];
      for (var f = 1; f <= 30; f++) {
        for (var l = 0; l < 3; l++) {
          snow.surfaceShift[l] = 0.05 * f / 30;
        }
        snow.update(1 / 60);
      }
      for (var k = 0; k < onRoof.length; k++) {
        expect(snow.x(onRoof[k]) - before[k], closeTo(0.05, 0.01));
        expect(snow.y(onRoof[k]), lessThanOrEqualTo(1.0));
      }
    });

    test('a new outline lifts flakes that would start inside it', () {
      final snow = make()..setSurfaces([building(), building(), building()]);
      for (var i = 0; i < snow.flakeCount; i++) {
        if (overRoof(snow, i)) expect(snow.y(i), lessThanOrEqualTo(1.0));
      }
    });
  });
}
