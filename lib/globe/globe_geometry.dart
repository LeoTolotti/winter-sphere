import 'dart:ui';

/// Where the glass sphere and its base sit inside the globe widget.
///
/// The widget is 1 wide by [aspectRatio] tall: the sphere fills the top and
/// the wooden base sits underneath.
class GlobeGeometry {
  GlobeGeometry(Size size)
    : radius = size.width * 0.46,
      center = Offset(size.width / 2, size.width * 0.48),
      width = size.width;

  static const double aspectRatio = 1.22;

  final double radius;
  final Offset center;
  final double width;

  Rect get sphere => Rect.fromCircle(center: center, radius: radius);

  /// Globe units (unit disk) to canvas pixels.
  Offset toCanvas(double x, double y) =>
      Offset(center.dx + x * radius, center.dy + y * radius);
}
