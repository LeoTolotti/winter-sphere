import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:snow_globe/scenes/catalog.dart';
import 'package:snow_globe/scenes/pixel_art.dart';

void main() {
  test('scene ids are unique', () {
    final ids = Catalog.scenes.map((s) => s.id).toList();
    expect(ids.toSet().length, ids.length);
  });

  test('unknown or missing ids fall back to the first scene', () {
    expect(Catalog.byId(null), Catalog.scenes.first);
    expect(Catalog.byId('atlantis'), Catalog.scenes.first);
    expect(Catalog.byId('rome').city, 'Rome');
  });

  test('gift links sent before the pixel art still open their city', () {
    for (final id in [
      'paris', 'london', 'rome', 'tokyo', 'washington', 'moscow', 'berlin', //
      'brasilia', 'madrid', 'beijing', 'ottawa', 'buenos-aires',
    ]) {
      expect(Catalog.byId(id).id, id);
    }
  });

  test('every city folder is bundled, and every bundled folder is a city', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final bundled = RegExp(
      r'- assets/scenes/([\w-]+)/',
    ).allMatches(pubspec).map((m) => m[1]).toSet();
    expect(bundled, Catalog.scenes.map((s) => s.id).toSet());
  });

  for (final scene in Catalog.scenes) {
    group(scene.city, () {
      final art = scene.pixelArt;

      test('has five layers on the shared canvas and a thumbnail', () async {
        expect(art.layers, hasLength(5));
        for (final PixelLayer(:asset) in art.layers) {
          final size = await _imageSize(asset);
          expect(size, (art.canvasWidth, art.canvasHeight), reason: asset);
        }
        final thumb = await _imageSize(art.thumbnail);
        expect(thumb.$1 / thumb.$2, closeTo(1440 / 3200, 0.01));
      });

      test('gives each depth of snow exactly one outline', () {
        final surfaces = [for (final l in art.layers) ?l.surface];
        expect(surfaces.map((s) => s.snowLayer), unorderedEquals([0, 1, 2]));
        for (final s in surfaces) {
          expect(s.tops, hasLength(360));
          expect(s.tops.where((y) => y >= 0), isNotEmpty);
          expect(s.tops.every((y) => y < art.canvasHeight), isTrue);
        }
      });
    });
  }
}

Future<(int, int)> _imageSize(String asset) async {
  final codec = await instantiateImageCodec(File(asset).readAsBytesSync());
  final image = (await codec.getNextFrame()).image;
  return (image.width, image.height);
}
