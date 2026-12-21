import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:snow_globe/scenes/catalog.dart';
import 'package:snow_globe/scenes/scene_painter.dart';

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

  for (final scene in Catalog.scenes) {
    test('${scene.city} paints on a phone screen and as a thumbnail', () {
      for (final (size, foreground) in [
        (const Size(390, 844), true),
        (const Size(80, 154), false),
      ]) {
        final recorder = PictureRecorder();
        ScenePainter(
          scene,
          showForeground: foreground,
        ).paint(Canvas(recorder), size);
        expect(recorder.endRecording(), isNotNull);
      }
    });
  }

  test('pixel-art pictures exist with the declared size', () async {
    final pictures = [for (final scene in Catalog.scenes) ?scene.pixelArt];
    expect(pictures, isNotEmpty);
    for (final art in pictures) {
      final bytes = File(art.asset).readAsBytesSync();
      final codec = await instantiateImageCodec(bytes);
      final image = (await codec.getNextFrame()).image;
      expect(
        (image.width, image.height),
        (art.pixelWidth, art.pixelHeight),
        reason: art.asset,
      );
    }
  });
}
