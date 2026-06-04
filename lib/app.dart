import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/theme/app_theme.dart';
import 'controllers/game_controller.dart';
import 'controllers/settings_controller.dart';
import 'controllers/daily_challenge_controller.dart';
import 'data/repositories/game_repository.dart';
import 'ui/screens/splash_screen.dart';
import 'ui/screens/home_screen.dart';
import 'ui/screens/level_select_screen.dart';
import 'ui/screens/game_screen.dart';
import 'ui/screens/victory_screen.dart';
import 'ui/screens/settings_screen.dart';
import 'ui/screens/daily_challenge_screen.dart';

class WordShuffleApp extends StatelessWidget {
  final SharedPreferences prefs;

  const WordShuffleApp({super.key, required this.prefs});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Word Shuffle',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      initialBinding: AppBindings(prefs),
      initialRoute: '/splash',
      getPages: [
        GetPage(
          name: '/splash',
          page: () => const SplashScreen(),
          transition: Transition.fadeIn,
        ),
        GetPage(
          name: '/home',
          page: () => const HomeScreen(),
          transition: Transition.fadeIn,
        ),
        GetPage(
          name: '/levels',
          page: () => const LevelSelectScreen(),
          transition: Transition.rightToLeft,
        ),
        GetPage(
          name: '/game',
          page: () => const GameScreen(),
          transition: Transition.rightToLeft,
        ),
        GetPage(
          name: '/victory',
          page: () => const VictoryScreen(),
          transition: Transition.zoom,
        ),
        GetPage(
          name: '/settings',
          page: () => const SettingsScreen(),
          transition: Transition.downToUp,
        ),
        GetPage(
          name: '/daily',
          page: () => const DailyChallengeScreen(),
          transition: Transition.zoom,
        ),
      ],
    );
  }
}

class AppBindings extends Bindings {
  final SharedPreferences prefs;

  AppBindings(this.prefs);

  @override
  void dependencies() {
    final repo = GameRepository(prefs);

    Get.put<GameController>(GameController(repo), permanent: true);
    Get.put<SettingsController>(SettingsController(repo), permanent: true);
    Get.put<DailyChallengeController>(
      DailyChallengeController(repo),
      permanent: true,
    );
  }
}
