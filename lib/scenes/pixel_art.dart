import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'city_scene.dart';
import 'scene_painter.dart';

/// A city painted as one full-screen pixel-art picture, portrait.
class PixelArt {
  const PixelArt(
    this.asset, {
    required this.pixelWidth,
    required this.pixelHeight,
  });

  final String asset;

  /// Size of the picture in pixels, so the layout needs no image decoding.
  final int pixelWidth;
  final int pixelHeight;
}

/// Draws a [CityScene] that has [CityScene.pixelArt].
///
/// The picture spans the width and rests on the bottom of the screen. A
/// phone taller than the picture shows the scene's sky above it, so nothing
/// on the sides is cut off.
///
/// [tilt], from -1 to 1, slides the picture a little sideways. The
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

  /// Extra width, so the sliding picture never shows its edge.
  static const overscan = 1.06;

  /// How far, in screen widths, the picture slides at full tilt.
  static const slide = 0.025;

  @override
  Widget build(BuildContext context) {
    final art = scene.pixelArt!;
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        final width = size.width * (thumbnail ? 1 : overscan);
        final height = width * art.pixelHeight / art.pixelWidth;
        final picture = Image.asset(
          art.asset,
          width: width,
          height: height,
          fit: BoxFit.fill,
          // The picture is soft-edged already, and it slides by fractions of
          // a pixel; smoothing keeps it from shimmering as it moves.
          filterQuality: FilterQuality.medium,
          gaplessPlayback: true,
          excludeFromSemantics: true,
        );
        final tilt = this.tilt;
        return Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(painter: ScenePainter(scene, part: ScenePart.sky)),
            Positioned(
              left: (size.width - width) / 2,
              top: size.height - height,
              width: width,
              height: height,
              child: tilt == null
                  ? picture
                  : ValueListenableBuilder<double>(
                      valueListenable: tilt,
                      builder: (context, t, child) => Transform.translate(
                        offset: Offset(t * slide * size.width, 0),
                        child: child,
                      ),
                      child: picture,
                    ),
            ),
          ],
        );
      },
    );
  }
}
