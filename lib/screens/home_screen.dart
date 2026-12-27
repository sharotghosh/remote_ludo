import 'package:flutter/material.dart';

import '../app/app.dart';
import '../app/routes.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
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
                Icon(Icons.casino,
                    size: 72, color: Theme.of(context).colorScheme.primary),
                const SizedBox(height: 12),
                Text('Remote Ludo',
                    style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 32),
                FilledButton.icon(
                  onPressed: () => Navigator.pushNamed(context, Routes.setup),
                  icon: const Icon(Icons.grid_view),
                  label: const Text('Play Ludo'),
                ),
                const SizedBox(height: 12),
                const OutlinedButton(
                  onPressed: null,
                  child: Text('Remote Controller'),
                ),
                const SizedBox(height: 8),
                const Text('Remote Controller is not built yet (Phase 2).'),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
