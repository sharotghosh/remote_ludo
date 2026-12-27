import 'package:flutter/material.dart';

import 'routes.dart';
import 'theme.dart';

/// Light / dark choice. Follows the phone until the user taps the toggle.
final themeMode = ValueNotifier<ThemeMode>(ThemeMode.system);

class LudoApp extends StatelessWidget {
  const LudoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeMode,
      builder: (context, mode, _) => MaterialApp(
        title: 'Remote Ludo',
        theme: buildTheme(Brightness.light),
        darkTheme: buildTheme(Brightness.dark),
        themeMode: mode,
        onGenerateRoute: Routes.generate,
      ),
    );
  }
}
