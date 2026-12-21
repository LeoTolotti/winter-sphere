import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:snow_globe/globe/snow_ground.dart';
import 'package:snow_globe/scenes/pixel_art.dart';

void main() {
  // A phone screen and a canvas laid out the way the globe draws it.
  const screen = Size(390, 844);
  const art = PixelArt(
    [],
    canvasWidth: 1440,
    canvasHeight: 3200,
    thumbnail: '',
  );
  final box = art.layout(screen);

  // A flat roof across the canvas at y = 1600, with one empty column.
  final tops = List<int>.filled(360, 1600)..[300] = -1;
  final surface = snowSurfaceFor(
    PixelSurface(tops, snowLayer: 1),
    box,
    screen.width,
  );

  test('the roof lands where the picture draws it on screen', () {
    // Canvas y 1600 on screen, in width units.
    final expected = (box.top + 1600 * box.scale) / screen.width;
    // The middle of the canvas is the middle of the screen.
    expect(surface.heightAt(0.5), closeTo(expected, 1e-9));
    expect(surface.heightAt(0.1), closeTo(expected, 1e-9));
  });

  test('the outline spans the whole drawn canvas, past the screen edges', () {
    expect(surface.left, lessThan(0));
    expect(surface.left + surface.width, greaterThan(1));
    // Symmetric around the middle of the screen.
    expect(surface.left + surface.width / 2, closeTo(0.5, 1e-9));
  });

  test('an empty column is a gap snow falls through', () {
    // Screen x of the middle of canvas column 300.
    final x = (box.left + (300.5 / 360) * box.width) / screen.width;
    expect(surface.heightAt(x), double.infinity);
  });
}
