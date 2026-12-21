import 'pixel_art.dart';

/// One snowy city: its name and the layered pixel art the globe shows.
class CityScene {
  const CityScene({
    required this.id,
    required this.city,
    required this.country,
    required this.pixelArt,
    this.snowLine = 0.95,
  });

  /// Stable id, used to remember the last scene and in gift links.
  final String id;
  final String city;
  final String country;
  final PixelArt pixelArt;

  /// The lowest snow can fall, as a fraction of the screen height. Most
  /// snow settles higher, on the outlines of the picture; this catches the
  /// columns with nothing to land on, along the bottom edge.
  final double snowLine;
}
