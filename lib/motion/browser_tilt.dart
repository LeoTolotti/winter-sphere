import 'motion_source.dart';

/// Turns a browser's `accelerationIncludingGravity` into the convention the
/// snow expects (Android and the native sensors: upright portrait reads
/// y ≈ +9.8).
///
/// Browsers on iPhone and iPad, Safari and every other one (they all run on
/// WebKit there), report both axes with the opposite sign: upright reads
/// y ≈ −9.8. Left as is, that turns gravity upside down and the snow falls
/// up.
Tilt browserTilt(double x, double y, {required bool appleTouch}) =>
    appleTouch ? (x: -x, y: -y) : (x: x, y: y);

/// Whether a browser runs on an iPhone, iPod or iPad. iPadOS asks for the
/// desktop site and says "Macintosh", so a Mac that reports touch points is
/// an iPad. A user agent that names Android wins over the platform, which
/// device emulators on a Mac leave as "MacIntel".
bool isAppleTouch({
  required String userAgent,
  required String platform,
  required int maxTouchPoints,
}) {
  if (userAgent.contains('Android')) return false;
  return RegExp('iPhone|iPad|iPod').hasMatch(userAgent) ||
      (platform == 'MacIntel' && maxTouchPoints > 1);
}
