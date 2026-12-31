import 'package:flutter/material.dart';

import '../models/player.dart';

ThemeData buildTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final ink = dark ? const Color(0xFFF2F2F2) : const Color(0xFF17181A);
  final scheme =
      ColorScheme.fromSeed(
        seedColor: const Color(0xFF4A4E57),
        brightness: brightness,
      ).copyWith(
        primary: ink,
        onPrimary: dark ? const Color(0xFF17181A) : Colors.white,
        surface: dark ? const Color(0xFF131416) : const Color(0xFFF7F7F5),
        onSurface: ink,
        outlineVariant: dark
            ? const Color(0xFF2E3034)
            : const Color(0xFFE1E1DD),
      );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      scrolledUnderElevation: 0,
    ),
  );
}

extension PlayerPaint on PlayerColor {
  Color get paint => switch (this) {
    PlayerColor.red => const Color(0xFFD2524C),
    PlayerColor.green => const Color(0xFF3E8E63),
    PlayerColor.yellow => const Color(0xFFD9A62E),
    PlayerColor.blue => const Color(0xFF3F76C0),
  };
}
