import 'package:flutter/material.dart';

import '../globe/snow_globe.dart';
import '../motion/motion_source.dart';
import '../scenes/catalog.dart';
import '../scenes/city_scene.dart';
import '../theme/palette.dart';
import 'scene_picker.dart';
import 'scene_store.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.motion, required this.store});

  final MotionSource motion;
  final SceneStore store;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _globe = SnowGlobeController();
  CityScene _scene = Catalog.scenes.first;

  @override
  void initState() {
    super.initState();
    _restoreScene();
  }

  /// Opens on the last city. Without storage (private browsing, a missing
  /// plugin) the globe simply starts on the first city.
  Future<void> _restoreScene() async {
    try {
      final id = await widget.store.load();
      if (!mounted || id == null) return;
      setState(() => _scene = Catalog.byId(id));
    } catch (_) {}
  }

  Future<void> _pickScene() async {
    final picked = await showScenePicker(context, _scene);
    if (picked == null || picked == _scene || !mounted) return;
    setState(() => _scene = picked);
    try {
      await widget.store.save(picked.id);
    } catch (_) {
      // Not remembering the city is fine; the switch already happened.
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          SnowGlobe(scene: _scene, motion: widget.motion, controller: _globe),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              child: Column(
                children: [
                  // The title only shows the city: taps go through to the
                  // globe, so dragging over it still stirs the snow.
                  IgnorePointer(
                    child: Column(
                      children: [
                        Text(_scene.city, style: text.headlineMedium),
                        Text(
                          _scene.country.toUpperCase(),
                          style: text.labelSmall?.copyWith(
                            color: Palette.iceBlue,
                            letterSpacing: 2.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _RoundButton(
                        icon: Icons.location_city,
                        label: 'Scenes',
                        onPressed: _pickScene,
                      ),
                      const SizedBox(width: 20),
                      _RoundButton(
                        icon: Icons.ac_unit,
                        label: 'Shake',
                        onPressed: () => _globe.shake(),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A frosted round button with a label underneath.
class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton.filled(
          onPressed: onPressed,
          tooltip: label,
          iconSize: 26,
          style: IconButton.styleFrom(
            backgroundColor: Palette.deepNight.withValues(alpha: 0.55),
            foregroundColor: Palette.snowWhite,
            fixedSize: const Size(56, 56),
            side: BorderSide(color: Palette.snowWhite.withValues(alpha: 0.35)),
          ),
          icon: Icon(icon),
        ),
        const SizedBox(height: 6),
        ExcludeSemantics(
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: Palette.deepNight,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
