import 'dart:math';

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
}
