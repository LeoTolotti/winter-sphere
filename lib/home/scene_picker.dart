import 'package:flutter/material.dart';

import '../scenes/catalog.dart';
import '../scenes/city_scene.dart';
import '../scenes/pixel_art.dart';
import '../scenes/scene_painter.dart';
import '../theme/palette.dart';

/// Bottom sheet with a drawn thumbnail of every capital. Returns the chosen
/// scene, or null when dismissed.
Future<CityScene?> showScenePicker(BuildContext context, CityScene current) {
  return showModalBottomSheet<CityScene>(
    context: context,
    backgroundColor: Palette.deepNight.withValues(alpha: 0.96),
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Choose a city',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            // Scrolls on short screens instead of cutting the last row.
            Flexible(
              child: GridView.count(
                shrinkWrap: true,
                crossAxisCount: 4,
                mainAxisSpacing: 12,
                crossAxisSpacing: 10,
                childAspectRatio: 0.52,
                children: [
                  for (final scene in Catalog.scenes)
                    _SceneTile(
                      scene: scene,
                      selected: scene.id == current.id,
                      onTap: () => Navigator.of(context).pop(scene),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _SceneTile extends StatelessWidget {
  const _SceneTile({
    required this.scene,
    required this.selected,
    required this.onTap,
  });

  final CityScene scene;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      selected: selected,
      label: '${scene.city}, ${scene.country}',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Column(
          children: [
            Expanded(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: selected ? Palette.softGold : Colors.transparent,
                    width: 2,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: scene.pixelArt != null
                      ? PixelSceneView(scene: scene, thumbnail: true)
                      : CustomPaint(
                          painter: ScenePainter(scene, showForeground: false),
                          size: Size.infinite,
                        ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              scene.city,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.labelMedium?.copyWith(
                color: selected ? Palette.softGold : Palette.snowWhite,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
