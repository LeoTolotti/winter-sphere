import 'dart:typed_data';

import '../scenes/pixel_art.dart';
import '../snow/snow_system.dart';

/// Maps a layer's outline from canvas pixels to the snow's width units, on
/// a screen [screenWidth] wide where the canvas sits at [box].
///
/// Each sample sits at the middle of its column, and empty columns become
/// gaps that snow falls through. The parallax shift is not applied here: the
/// globe moves the whole surface with [SnowSystem.surfaceShift].
SnowSurface snowSurfaceFor(
  PixelSurface surface,
  PixelLayout box,
  double screenWidth,
) {
  final tops = surface.tops;
  final heights = Float64List(tops.length);
  for (var k = 0; k < tops.length; k++) {
    final top = tops[k];
    heights[k] = top < 0
        ? double.nan
        : (box.top + top * box.scale) / screenWidth;
  }
  final column = box.width / tops.length;
  return SnowSurface(
    heights,
    left: (box.left + column / 2) / screenWidth,
    width: (box.width - column) / screenWidth,
  );
}
