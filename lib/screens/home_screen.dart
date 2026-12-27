import 'package:flutter/material.dart';

import '../app/app.dart';
import '../app/routes.dart';
import '../widgets/game_background.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return GameBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          actions: [
            IconButton(
              tooltip: dark ? 'Use light mode' : 'Use dark mode',
              icon: Icon(dark ? Icons.light_mode : Icons.dark_mode),
              onPressed: () =>
                  themeMode.value = dark ? ThemeMode.light : ThemeMode.dark,
            ),
          ],
        ),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Icon(Icons.casino, size: 72, color: const Color(0xFFFFCA45)),
                  const SizedBox(height: 12),
                  Text(
                    'Remote Ludo',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 32),
                  FilledButton.icon(
                    onPressed: () => Navigator.pushNamed(context, Routes.setup),
                    icon: const Icon(Icons.grid_view),
                    label: const Text('Play Ludo'),
                  ),
                  const SizedBox(height: 12),
                  const FilledButton.tonal(
                    onPressed: null,
                    child: Text('Remote Controller'),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Remote Controller is not built yet (Phase 2).',
                    style: TextStyle(color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
