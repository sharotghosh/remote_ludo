import 'package:flutter/material.dart';

import '../models/player.dart';
import '../screens/controller_screen.dart';
import '../screens/game_screen.dart';
import '../screens/home_screen.dart';
import '../screens/setup_screen.dart';

abstract final class Routes {
  static const home = '/';
  static const setup = '/setup';
  static const game = '/game';
  static const controller = '/controller';

  static Route<void> generate(RouteSettings settings) {
    final Widget screen = switch (settings.name) {
      setup => const SetupScreen(),
      controller => const ControllerScreen(),
      game => GameScreen(players: settings.arguments! as Set<PlayerColor>),
      _ => const HomeScreen(),
    };
    return MaterialPageRoute<void>(builder: (_) => screen, settings: settings);
  }
}
