import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/constants.dart';
import 'core/game_palette.dart';
import 'screens/game/game_screen.dart';
import 'screens/hotseat/pass_and_play_setup_screen.dart';
import 'screens/lobby/host_lobby_screen.dart';
import 'screens/lobby/join_game_screen.dart';
import 'screens/multiplayer/local_multiplayer_screen.dart';
import 'screens/result/result_screen.dart';
import 'screens/settings/settings_screen.dart';
import 'screens/splash/splash_screen.dart';
import 'state/providers/dark_mode_provider.dart';

class LudoApp extends ConsumerWidget {
  const LudoApp({super.key});

  /// Both looks put light text on a deep backdrop, so both use the dark
  /// Material brightness; the palette is what tells them apart.
  static ThemeData _theme(GamePalette palette) => ThemeData(
    brightness: Brightness.dark,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.gold,
      brightness: Brightness.dark,
    ),
    scaffoldBackgroundColor: AppColors.background,
    fontFamily: AppFonts.ui,
    extensions: [palette],
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: AppInfo.name,
      debugShowCheckedModeBanner: false,
      theme: _theme(GamePalette.classic),
      darkTheme: _theme(GamePalette.dark),
      themeMode: ref.watch(darkModeProvider) ? ThemeMode.dark : ThemeMode.light,
      initialRoute: '/',
      routes: {
        '/': (_) => const SplashScreen(),
        '/hotseat': (_) => const PassAndPlaySetupScreen(),
        '/local': (_) => const LocalMultiplayerScreen(),
        '/host': (_) => const HostLobbyScreen(),
        '/join': (_) => const JoinGameScreen(),
        '/game': (_) => const GameScreen(),
        '/result': (_) => const ResultScreen(),
        '/settings': (_) => const SettingsScreen(),
      },
    );
  }
}
