import 'package:flutter/material.dart';

import 'home/home_screen.dart';
import 'motion/motion_source.dart';
import 'theme/palette.dart';

void main() {
  runApp(SnowGlobeApp(motion: SensorMotionSource()));
}

class SnowGlobeApp extends StatelessWidget {
  const SnowGlobeApp({super.key, required this.motion});

  final MotionSource motion;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Snow Globe',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Palette.deepNight,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Palette.iceBlue,
          brightness: Brightness.dark,
          primary: Palette.softGold,
          onPrimary: Palette.deepNight,
          surface: Palette.deepNight,
        ),
        textTheme: const TextTheme(
          headlineMedium: TextStyle(
            fontFamily: 'serif',
            color: Palette.snowWhite,
            fontWeight: FontWeight.w400,
            letterSpacing: 0.5,
          ),
        ),
      ),
      home: HomeScreen(motion: motion),
    );
  }
}
