import 'package:flutter_test/flutter_test.dart';
import 'package:snow_globe/motion/shake_detector.dart';

void main() {
  test('weak movement is not a shake, a hard one is', () async {
    var t = DateTime(2026);
    final shakes = await ShakeDetector.shakes(
      Stream.fromIterable([
        (x: 2.0, y: 1.0, z: 0.5),
        (x: 15.0, y: 4.0, z: 0.0),
      ]),
      now: () => t = t.add(const Duration(seconds: 1)),
    ).toList();
    expect(shakes, hasLength(1));
    expect(shakes.single, closeTo(15.52 / 18, 0.01));
  });

  test('samples inside the cooldown count as the same shake', () async {
    var t = DateTime(2026);
    final shakes = await ShakeDetector.shakes(
      Stream.fromIterable(List.filled(5, (x: 20.0, y: 0.0, z: 0.0))),
      now: () => t = t.add(const Duration(milliseconds: 50)),
    ).toList();
    // 50 ms apart with a 180 ms cooldown: shakes at 0, 200 ms.
    expect(shakes, hasLength(2));
  });

  test('strength is capped', () async {
    final shakes = await ShakeDetector.shakes(
      Stream.value((x: 100.0, y: 0.0, z: 0.0)),
    ).toList();
    expect(shakes.single, 2.2);
  });
}
