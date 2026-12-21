import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'city_scene.dart';

/// One layer of a pixel-art scene: an image the size of the whole canvas.
class PixelLayer {
  const PixelLayer(this.asset, {required this.depth});

  final String asset;

  /// How far the layer slides when the phone tilts, from 0 (stays put) to 1
  /// (uses all the spare width). Far layers move less, which reads as depth.
  final double depth;
}

/// A city painted in pixel art as stacked layers. Every layer shares one
/// portrait canvas, with transparency where the layers behind show through.
class PixelArt {
  const PixelArt(
    this.layers, {
    required this.canvasWidth,
    required this.canvasHeight,
    this.verticalBias = 0.3,
  });

  /// Back to front.
  final List<PixelLayer> layers;

  /// Size of the shared canvas in pixels.
  final int canvasWidth;
  final int canvasHeight;

  /// Where the crop sits when the canvas is taller than the screen: 0 keeps
  /// the top, 1 keeps the bottom. Below a half keeps more sky.
  final double verticalBias;
}

/// Draws a [CityScene] that has [CityScene.pixelArt].
///
/// All layers are scaled by one factor so the canvas covers the screen,
/// centred sideways. [tilt], from -1 to 1, slides each layer by its depth;
/// the thumbnails pass none and stay still.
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

  /// Extra size beyond covering the screen, so the front layer has room to
  /// slide without showing its edge.
  static const overscan = 1.06;

  @override
  Widget build(BuildContext context) {
    final art = scene.pixelArt!;
    final pixelRatio = MediaQuery.devicePixelRatioOf(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        final scale =
            max(size.width / art.canvasWidth, size.height / art.canvasHeight) *
            (thumbnail ? 1 : overscan);
        final width = art.canvasWidth * scale;
        final height = art.canvasHeight * scale;
        final spareX = (width - size.width) / 2;
        final top = -(height - size.height) * art.verticalBias;
        // Decode at the size drawn, not the full canvas: five full layers
        // would take about 90 MB of memory.
        final decodeWidth = (width * pixelRatio).round();
        final tilt = this.tilt;
        return ClipRect(
          child: Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              for (final layer in art.layers)
                Positioned(
                  left: -spareX,
                  top: top,
                  width: width,
                  height: height,
                  child: _slide(
                    tilt,
                    spareX * layer.depth,
                    Image.asset(
                      layer.asset,
                      fit: BoxFit.fill,
                      cacheWidth: decodeWidth,
                      // Pixel art stays crisp only without smoothing.
                      filterQuality: FilterQuality.none,
                      gaplessPlayback: true,
                      excludeFromSemantics: true,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _slide(ValueListenable<double>? tilt, double reach, Widget child) {
    if (tilt == null || reach == 0) return child;
    return ValueListenableBuilder<double>(
      valueListenable: tilt,
      builder: (context, t, child) =>
          Transform.translate(offset: Offset(t * reach, 0), child: child),
      child: child,
    );
  }
}
