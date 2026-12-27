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
        PlayerColor.red => const Color(0xFFD32F2F),
        PlayerColor.green => const Color(0xFF2E7D32),
        PlayerColor.yellow => const Color(0xFFF9A825),
        PlayerColor.blue => const Color(0xFF1565C0),
      };
}
