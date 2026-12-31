import 'package:flutter/material.dart';

import '../app/routes.dart';
import '../app/theme.dart';
import '../models/player.dart';
import '../widgets/arcade.dart';
import '../widgets/game_background.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return GameBackground(
      child: Scaffold(
        appBar: AppBar(
          actions: [
            // The second phone's role lives in this menu.
            PopupMenuButton<String>(
              tooltip: 'More',
              onSelected: (route) => Navigator.pushNamed(context, route),
              itemBuilder: (_) => const [
                PopupMenuItem(
                  value: Routes.controller,
                  child: Text('Remote controller'),
                ),
              ],
            ),
          ],
        ),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (final c in PlayerColor.values)
                        Container(
                          width: 12,
                          height: 12,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          decoration: BoxDecoration(
                            color: c.paint,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text('Ludo', style: text.displaySmall),
                  const SizedBox(height: 40),
                  ArcadeButton(
                    label: 'Play',
                    onPressed: () => Navigator.pushNamed(context, Routes.setup),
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
