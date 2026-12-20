import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:snow_globe/snow/snow_system.dart';

void main() {
  SnowSystem make() => SnowSystem(flakeCount: 120, random: Random(42));

  void run(SnowSystem snow, double seconds) {
    for (var t = 0.0; t < seconds; t += 1 / 60) {
      snow.update(1 / 60);
    }
  }

  double averageX(SnowSystem s) =>
      List.generate(s.flakeCount, s.x).reduce((a, b) => a + b) / s.flakeCount;
  double averageY(SnowSystem s) =>
      List.generate(s.flakeCount, s.y).reduce((a, b) => a + b) / s.flakeCount;
  double averageSpeed(SnowSystem s) =>
      List.generate(s.flakeCount, s.speed).reduce((a, b) => a + b) /
      s.flakeCount;

  test('flakes never leave the glass, even after hard shakes', () {
    final snow = make();
    for (var i = 0; i < 20; i++) {
      snow.stir(intensity: 2.5);
      run(snow, 0.5);
      for (var f = 0; f < snow.flakeCount; f++) {
        final d = sqrt(snow.x(f) * snow.x(f) + snow.y(f) * snow.y(f));
        expect(d, lessThanOrEqualTo(1.0 + 1e-9));
      }
    }
  });

  test('with the phone upright, snow settles at the bottom and stops', () {
    final snow = make()..stir(intensity: 1.5);
    run(snow, 20);
    expect(averageY(snow), greaterThan(0.6));
    expect(averageSpeed(snow), lessThan(0.05));
  });

  test('tilting the phone right slides the snow to the right', () {
    final snow = make();
    run(snow, 15);
    // Right edge down: the accelerometer reads negative x.
    snow.setGravityFromAccelerometer(-9.8, 0);
    run(snow, 15);
    expect(averageX(snow), greaterThan(0.6));
  });

  test('a phone lying flat keeps the default downward fall', () {
    final snow = make()..setGravityFromAccelerometer(0.3, 0.2);
    expect(snow.gravityX, 0);
    expect(snow.gravityY, 1);
  });

  test('shaking puts settled snow back in motion', () {
    final snow = make();
    run(snow, 20);
    final still = averageSpeed(snow);
    snow.stir();
    expect(averageSpeed(snow), greaterThan(still + 0.5));
  });

  test('shaking lifts the settled pile off the glass', () {
    final snow = make();
    run(snow, 20);
    double averageDistance() =>
        List.generate(
          snow.flakeCount,
          (f) => sqrt(snow.x(f) * snow.x(f) + snow.y(f) * snow.y(f)),
        ).reduce((a, b) => a + b) /
        snow.flakeCount;
    final settled = averageDistance();
    snow.stir(intensity: 2);
    run(snow, 0.6);
    expect(averageDistance(), lessThan(settled - 0.2));
  });

  test('a long frame is capped instead of throwing snow out of the globe', () {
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
}
