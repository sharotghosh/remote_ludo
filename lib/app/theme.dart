import 'package:flutter/material.dart';

import '../models/player.dart';

ThemeData buildTheme(Brightness brightness) => ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(
    seedColor: const Color(0xFF3949AB),
    brightness: brightness,
  ),
);

extension PlayerPaint on PlayerColor {
  Color get paint => switch (this) {
    PlayerColor.red => const Color(0xFFE53935),
    PlayerColor.green => const Color(0xFF1E9E4A),
    PlayerColor.yellow => const Color(0xFFF6B800),
    PlayerColor.blue => const Color(0xFF1E88E5),
  };
}
