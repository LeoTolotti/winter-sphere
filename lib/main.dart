import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'gift/gift_link.dart';
import 'home/home_screen.dart';
import 'home/scene_store.dart';
import 'motion/motion_source.dart';
import 'theme/palette.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Portrait only: if the screen rotated, "down" on screen would stop
  // matching the direction the accelerometer reports.
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(
    SnowGlobeApp(
      motion: MotionSource.platform(),
      permission: MotionPermission.platform(),
      store: PrefsSceneStore(),
      // On the web, a gift link carries the city and message in the address.
      gift: GiftLink.parse(Uri.base),
    ),
  );
}

class SnowGlobeApp extends StatelessWidget {
  const SnowGlobeApp({
    super.key,
    required this.motion,
    required this.store,
    this.gift,
    this.permission = const NoPermissionNeeded(),
  });

  final MotionSource motion;
  final MotionPermission permission;
  final SceneStore store;
  final Gift? gift;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WinterSphere',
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
      home: HomeScreen(
        motion: motion,
        permission: permission,
        store: store,
        gift: gift,
      ),
    );
  }
}
