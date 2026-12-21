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

  test('pixel-art layers exist with the declared size', () async {
    final layers = [
      for (final scene in Catalog.scenes)
        if (scene.pixelArt case final art?) ...[...art.back, ...art.front],
    ];
    expect(layers, isNotEmpty);
    for (final layer in layers) {
      final bytes = File(layer.asset).readAsBytesSync();
      final codec = await instantiateImageCodec(bytes);
      final image = (await codec.getNextFrame()).image;
      expect(
        (image.width, image.height),
        (layer.pixelWidth, layer.pixelHeight),
        reason: layer.asset,
      );
    }
  });
}
