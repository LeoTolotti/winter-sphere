import 'package:flutter/material.dart';

import '../globe/snow_globe.dart';
import '../motion/motion_source.dart';
import '../theme/palette.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.motion});

  final MotionSource motion;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _globe = SnowGlobeController();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Palette.deepNight,
              Palette.softMidnight,
              Palette.nightBlue,
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    const SizedBox(height: 24),
                    Text('Snow Globe', style: text.headlineMedium),
                    const SizedBox(height: 4),
                    Text(
                      'Tilt or shake your phone',
                      style: text.bodyMedium?.copyWith(color: Palette.iceBlue),
                    ),
                    Expanded(
                      child: Center(
                        child: SnowGlobe(
                          motion: widget.motion,
                          controller: _globe,
                        ),
                      ),
                    ),
                    FilledButton.icon(
                      onPressed: () => _globe.shake(),
                      icon: const Icon(Icons.ac_unit),
                      label: const Text('Shake'),
                    ),
                    const SizedBox(height: 28),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
