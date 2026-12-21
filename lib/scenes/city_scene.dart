import 'dart:ui';

import 'pixel_art.dart';

/// Draws a city's landmark standing on the ground.
///
/// [s] is the screen width (the drawing unit), [cx] the horizontal centre of
/// the landmark and [ground] the y of the ground line.
typedef LandmarkPainter =
    void Function(Canvas canvas, double s, double cx, double ground);

/// Draws something far away, behind the city (a mountain, for example).
typedef BackdropPainter =
    void Function(Canvas canvas, Size size, double ground);

/// One snowy capital: the sky, the city behind and the landmark in front.
class CityScene {
  const CityScene({
    required this.id,
    required this.city,
    required this.country,
    required this.skyTop,
    required this.skyBottom,
    this.landmark,
    this.landmarkX = 0.5,
    this.moonX = 0.78,
    this.skylineSeed = 1,
    this.skylineHeight = 0.22,
    this.backdrop,
    this.pixelArt,
    this.snowLine = groundLevel,
  }) : assert(
         landmark != null || pixelArt != null,
         'A painted scene needs a landmark.',
       );

  /// Stable id, used to remember the last scene.
  final String id;
  final String city;
  final String country;
  final Color skyTop;
  final Color skyBottom;

  /// The drawn monument. Pixel-art scenes carry theirs in the picture.
  final LandmarkPainter? landmark;

  /// Landmark centre, as a fraction of the screen width.
  final double landmarkX;

  /// Moon position, as a fraction of the screen width.
  final double moonX;

  /// Seed and height (in screen widths) of the generic buildings behind.
  final int skylineSeed;
  final double skylineHeight;

  /// Optional scenery behind the city, drawn before the skyline.
  final BackdropPainter? backdrop;

  /// When set, the city is drawn from layered pixel art instead of
  /// [landmark], [backdrop], the generic skyline and the snowy ground.
  final PixelArt? pixelArt;

  /// Where settled snow rests, as a fraction of the screen height. The
  /// painted scenes keep it on their drawn ground.
  final double snowLine;
}

/// Where the ground starts, as a fraction of the screen height. The snow
/// physics uses the same value, so flakes settle on the drawn ground.
const double groundLevel = 0.84;
