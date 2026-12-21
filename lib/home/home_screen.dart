import 'package:flutter/material.dart';

import '../gift/gift_link.dart';
import '../gift/gift_message.dart';
import '../gift/gift_sheet.dart';
import '../globe/snow_globe.dart';
import '../motion/motion_source.dart';
import '../scenes/catalog.dart';
import '../scenes/city_scene.dart';
import '../theme/palette.dart';
import 'scene_picker.dart';
import 'scene_store.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.motion,
    required this.store,
    this.gift,
    this.permission = const NoPermissionNeeded(),
  });

  final MotionSource motion;
  final MotionPermission permission;
  final SceneStore store;

  /// Set when the app was opened from a gift link.
  final Gift? gift;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _globe = SnowGlobeController();
  CityScene _scene = Catalog.scenes.first;
  String? _message;

  @override
  void initState() {
    super.initState();
    final gift = widget.gift;
    if (gift != null) {
      // A gift wins over the last city, and is not saved as the user's own
      // choice.
      _scene = Catalog.byId(gift.cityId);
      _message = gift.message;
    } else {
      _restoreScene();
    }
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

  Future<void> _enableMotion() async {
    final granted = await widget.permission.request();
    if (!mounted) return;
    setState(() {});
    if (granted) {
      _globe.shake(1.4);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Motion is off. You can still drag or tap Shake.'),
        ),
      );
    }
  }

  Future<void> _pickScene() async {
    final picked = await showScenePicker(context, _scene);
    if (picked == null || picked == _scene || !mounted) return;
    setState(() {
      _scene = picked;
      // A gift message belongs to the city it came with.
      _message = null;
    });
    try {
      await widget.store.save(picked.id);
    } catch (_) {
      // Not remembering the city is fine; the switch already happened.
    }
  }

  @override
  Widget build(BuildContext context) {
    // Pixel-art pictures run dark down to the bottom edge, with no snowy
    // ground behind the button labels.
    final onDark = _scene.pixelArt != null;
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
                  if (widget.permission.needsRequest) ...[
                    const SizedBox(height: 16),
                    FilledButton.tonalIcon(
                      onPressed: _enableMotion,
                      icon: const Icon(Icons.screen_rotation),
                      label: const Text('Enable motion'),
                    ),
                  ],
                  if (_message case final message?) ...[
                    const SizedBox(height: 20),
                    GiftMessage(
                      message: message,
                      onClose: () => setState(() => _message = null),
                    ),
                  ],
                  const Spacer(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _RoundButton(
                        icon: Icons.location_city,
                        label: 'Scenes',
                        onDark: onDark,
                        onPressed: _pickScene,
                      ),
                      const SizedBox(width: 20),
                      _RoundButton(
                        icon: Icons.card_giftcard,
                        label: 'Send',
                        onDark: onDark,
                        onPressed: () => showGiftSheet(context, _scene),
                      ),
                      const SizedBox(width: 20),
                      _RoundButton(
                        icon: Icons.ac_unit,
                        label: 'Shake',
                        onDark: onDark,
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
    this.onDark = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  /// The label sits on a dark picture instead of the snowy ground.
  final bool onDark;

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
              color: onDark ? Palette.snowWhite : Palette.deepNight,
              fontWeight: FontWeight.w600,
              shadows: onDark
                  ? const [Shadow(color: Color(0xCC000000), blurRadius: 4)]
                  : null,
            ),
          ),
        ),
      ],
    );
  }
}
