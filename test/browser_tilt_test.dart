import 'package:flutter_test/flutter_test.dart';
import 'package:snow_globe/motion/browser_tilt.dart';
import 'package:snow_globe/snow/snow_system.dart';

void main() {
  const iPhoneSafari =
      'Mozilla/5.0 (iPhone; CPU iPhone OS 18_2 like Mac OS X) '
      'AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.2 Mobile/15E148 '
      'Safari/604.1';
  const iPhoneChrome =
      'Mozilla/5.0 (iPhone; CPU iPhone OS 18_2 like Mac OS X) '
      'AppleWebKit/605.1.15 (KHTML, like Gecko) CriOS/131.0 Mobile/15E148 '
      'Safari/604.1';
  const iPadDesktopSite =
      'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 '
      '(KHTML, like Gecko) Version/18.2 Safari/605.1.15';
  const androidChrome =
      'Mozilla/5.0 (Linux; Android 15; Pixel 9) AppleWebKit/537.36 '
      '(KHTML, like Gecko) Chrome/131.0 Mobile Safari/537.36';

  bool apple(String ua, {String platform = 'iPhone', int touch = 5}) =>
      isAppleTouch(userAgent: ua, platform: platform, maxTouchPoints: touch);

  test('every browser on iPhone and iPad counts as Apple touch', () {
    expect(apple(iPhoneSafari), isTrue);
    expect(apple(iPhoneChrome), isTrue);
    expect(apple(iPadDesktopSite, platform: 'MacIntel'), isTrue);
  });

  test('Android and a Mac without touch do not', () {
    expect(apple(androidChrome, platform: 'Linux armv8l'), isFalse);
    expect(apple(iPadDesktopSite, platform: 'MacIntel', touch: 0), isFalse);
    // A phone emulator on a Mac: Android user agent, Mac platform, touch.
    expect(apple(androidChrome, platform: 'MacIntel'), isFalse);
  });

  test('an upright iPhone in the browser makes the snow fall down', () {
    // What Safari on an upright iPhone reports.
    final t = browserTilt(0, -9.8, appleTouch: true);
    final snow = SnowSystem()..setGravityFromAccelerometer(t.x, t.y);
    expect(snow.gravityY, closeTo(1, 1e-9));
  });

  test('tilting an iPhone right in the browser sends snow right', () {
    // Right edge down: Safari reports positive x.
    final t = browserTilt(9.8, 0, appleTouch: true);
    final snow = SnowSystem()..setGravityFromAccelerometer(t.x, t.y);
    expect(snow.gravityX, closeTo(1, 1e-9));
  });

  test('Android browsers already use the native convention', () {
    final t = browserTilt(0, 9.8, appleTouch: false);
    final snow = SnowSystem()..setGravityFromAccelerometer(t.x, t.y);
    expect(snow.gravityY, closeTo(1, 1e-9));
  });
}
