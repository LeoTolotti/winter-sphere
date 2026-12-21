import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'city_scene.dart';
import 'scene_contours.dart';

/// One layer of a pixel-art scene: an image the size of the whole canvas.
class PixelLayer {
  const PixelLayer(this.asset, {required this.depth, this.surface});

  final String asset;

  /// How far and which way the layer slides when the phone tilts, from -1
  /// to 1 of the spare width. Layers behind the middle of the picture move
  /// against the tilt and layers in front move with it, which reads as
  /// depth.
  final double depth;

  /// Where snow lands on this layer, if any.
  final PixelSurface? surface;
}

/// The top outline of a layer, which one depth layer of snow lands on.
class PixelSurface {
  const PixelSurface(this.tops, {required this.snowLayer});

  /// For columns spread evenly across the canvas, the canvas y of the first
  /// solid pixel, or -1 where the column is empty. Made by
  /// tool/prepare_scenes.py.
  final List<int> tops;

  /// The snow depth layer (0 far, 1 middle, 2 near) that lands here.
  final int snowLayer;
}

/// Where a [PixelArt] canvas sits on a screen, in logical pixels.
class PixelLayout {
  const PixelLayout({
    required this.scale,
    required this.width,
    required this.height,
    required this.top,
    required this.spareX,
  });

  /// Canvas pixels to screen pixels.
  final double scale;

  /// Size of the drawn canvas.
  final double width;
  final double height;

  /// Top edge of the canvas; above the screen when it is cropped.
  final double top;

  /// Canvas width past each side of the screen: the most a layer can slide
  /// without showing its edge.
  final double spareX;

  double get left => -spareX;

  /// How far [layer] is slid sideways at [tilt] (-1 to 1).
  double slide(PixelLayer layer, double tilt) => tilt * spareX * layer.depth;
}

/// A city painted in pixel art as stacked layers. Every layer shares one
/// portrait canvas, with transparency where the layers behind show through.
class PixelArt {
  const PixelArt(
    this.layers, {
    required this.canvasWidth,
    required this.canvasHeight,
    required this.thumbnail,
    this.verticalBias = 0.3,
  });

  /// A city from the standard pack in assets/scenes/[folder]: five layers
  /// on a 1440x3200 canvas, sky to foreground, and a thumbnail.
  ///
  /// The middle of the picture, between the landmarks and the city, stays
  /// put on a tilt: what is behind it slides one way and what is in front
  /// the other. Far snow lands on the landmarks, middle snow on the city's
  /// roofs and near snow on the foreground.
  PixelArt.pack(String folder, SceneOutlines outlines)
    : this(
        [
          PixelLayer('assets/scenes/$folder/01_sky.png', depth: -0.8),
          PixelLayer('assets/scenes/$folder/02_clouds.png', depth: -0.6),
          PixelLayer(
            'assets/scenes/$folder/03_landmarks.png',
            depth: -0.25,
            surface: PixelSurface(outlines.landmarks, snowLayer: 0),
          ),
          PixelLayer(
            'assets/scenes/$folder/04_city_water.png',
            depth: 0.2,
            surface: PixelSurface(outlines.cityWater, snowLayer: 1),
          ),
          PixelLayer(
            'assets/scenes/$folder/05_foreground.png',
            depth: 1,
            surface: PixelSurface(outlines.foreground, snowLayer: 2),
          ),
        ],
        canvasWidth: 1440,
        canvasHeight: 3200,
        thumbnail: 'assets/scenes/$folder/thumb.jpg',
      );

  /// Back to front.
  final List<PixelLayer> layers;

  /// Size of the shared canvas in pixels.
  final int canvasWidth;
  final int canvasHeight;

  /// A small picture of all the layers together, for the scene menu.
  final String thumbnail;

  /// Where the crop sits when the canvas is taller than the screen: 0 keeps
  /// the top, 1 keeps the bottom. Below a half keeps more sky.
  final double verticalBias;

  /// Extra size beyond covering the screen, so layers have room to slide
  /// without showing their edges.
  static const overscan = 1.15;

  /// Places the canvas on a screen of [size]: one scale covers the screen,
  /// centred sideways.
  PixelLayout layout(Size size) {
    final scale =
        max(size.width / canvasWidth, size.height / canvasHeight) * overscan;
    final width = canvasWidth * scale;
    final height = canvasHeight * scale;
    return PixelLayout(
      scale: scale,
      width: width,
      height: height,
      top: -(height - size.height) * verticalBias,
      spareX: (width - size.width) / 2,
    );
  }
}

/// Draws a [CityScene].
///
/// All layers are scaled by one factor so the canvas covers the screen,
/// centred sideways. [tilt], from -1 to 1, slides each layer by its depth.
/// A [thumbnail] shows the city's small picture instead of its layers.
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

  @override
  Widget build(BuildContext context) {
    final art = scene.pixelArt;
    if (thumbnail) {
      return Image.asset(
        art.thumbnail,
        fit: BoxFit.cover,
        // The same vertical crop as the full view.
        alignment: Alignment(0, art.verticalBias * 2 - 1),
        excludeFromSemantics: true,
      );
    }
    final pixelRatio = MediaQuery.devicePixelRatioOf(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final box = art.layout(constraints.biggest);
        // Decode at the size drawn, not the full canvas: five full layers
        // would take about 90 MB of memory.
        final decodeWidth = (box.width * pixelRatio).round();
        final tilt = this.tilt;
        return ClipRect(
          child: Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              for (final layer in art.layers)
                Positioned(
                  left: box.left,
                  top: box.top,
                  width: box.width,
                  height: box.height,
                  child: _slide(
                    tilt,
                    box.slide(layer, 1),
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
