import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'city_scene.dart';
import 'scene_painter.dart';

/// One strip of a pixel-art scene, drawn across the whole width.
class PixelLayer {
  const PixelLayer(
    this.asset, {
    required this.pixelWidth,
    required this.pixelHeight,
    required this.bottom,
    required this.depth,
  });

  final String asset;

  /// Size of the image in pixels, so the layout needs no image decoding.
  final int pixelWidth;
  final int pixelHeight;

  /// Where the strip's bottom edge sits, in screen widths from the ground
  /// line (negative is above it).
  final double bottom;

  /// How much the strip slides when the phone tilts: 0 stays put, 1 moves
  /// the most. Far layers move less, which reads as depth.
  final double depth;
}

/// A scene made of pixel-art strips, back to front, in front of the sky.
class PixelArt {
  const PixelArt(this.back, this.front);

  /// Strips behind the snowy ground.
  final List<PixelLayer> back;

  /// Strips in front of the snowy ground.
  final List<PixelLayer> front;
}

/// Draws a [CityScene] that has [CityScene.pixelArt].
///
/// [tilt] is the sideways tilt, from -1 to 1, that slides the strips. The
/// thumbnails pass none and stay still.
class PixelSceneView extends StatelessWidget {
  const PixelSceneView({
    super.key,
    required this.scene,
    this.tilt,
    this.thumbnail = false,
  });

  final CityScene scene;
  final ValueListenable<double>? tilt;
  final bool thumbnail;

  /// Extra width, so a sliding strip never shows its edge.
  static const overscan = 1.12;

  /// How far, in screen widths, a layer with depth 1 slides at full tilt.
  static const slide = 0.05;

  @override
  Widget build(BuildContext context) {
    final art = scene.pixelArt!;
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        return Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(painter: ScenePainter(scene, part: ScenePart.sky)),
            for (final layer in art.back) _layer(layer, size),
            CustomPaint(painter: ScenePainter(scene, part: ScenePart.ground)),
            if (!thumbnail)
              for (final layer in art.front) _layer(layer, size),
          ],
        );
      },
    );
  }

  Widget _layer(PixelLayer layer, Size size) {
    final s = size.width;
    final width = s * overscan;
    final height = width * layer.pixelHeight / layer.pixelWidth;
    final top = size.height * groundLevel + layer.bottom * s - height;
    final image = Image.asset(
      layer.asset,
      width: width,
      height: height,
      fit: BoxFit.fill,
      // Scaled up, pixel art stays sharp only without smoothing. Scaled down
      // in a thumbnail, smoothing avoids jagged noise.
      filterQuality: thumbnail ? FilterQuality.medium : FilterQuality.none,
      gaplessPlayback: true,
      excludeFromSemantics: true,
    );
    final tilt = this.tilt;
    return Positioned(
      left: (s - width) / 2,
      top: top,
      width: width,
      height: height,
      child: tilt == null
          ? image
          : ValueListenableBuilder<double>(
              valueListenable: tilt,
              builder: (context, t, child) => Transform.translate(
                offset: Offset(t * layer.depth * slide * s, 0),
                child: child,
              ),
              child: image,
            ),
    );
  }
}
