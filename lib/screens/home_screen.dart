import 'package:flutter/material.dart';

import '../app/routes.dart';
import '../app/theme.dart';
import '../models/player.dart';
import '../widgets/arcade.dart';
import '../widgets/game_background.dart';
import '../widgets/token_widget.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GameBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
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
                        SizedBox(
                          width: 48,
                          height: 60,
                          child: TokenWidget(
                            color: c,
                            number: c.index + 1,
                            movable: false,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'REMOTE LUDO',
                    style: TextStyle(
                      color: gold,
                      fontSize: 36,
                      fontWeight: FontWeight.w900,
                      shadows: [
                        Shadow(offset: Offset(0, 4), color: Colors.black54),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  _MenuCard(
                    icon: Icons.grid_view_rounded,
                    label: 'PLAY LUDO',
                    colour: PlayerColor.blue.paint,
                    onTap: () => Navigator.pushNamed(context, Routes.setup),
                  ),
                  const SizedBox(height: 20),
                  _MenuCard(
                    icon: Icons.settings_remote,
                    label: 'REMOTE CONTROLLER',
                    colour: PlayerColor.green.paint,
                    onTap: () =>
                        Navigator.pushNamed(context, Routes.controller),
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

class _MenuCard extends StatelessWidget {
  const _MenuCard({
    required this.icon,
    required this.label,
    required this.colour,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color colour;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: gold,
      elevation: 10,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          width: 240,
          padding: const EdgeInsets.all(8),
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 18),
                decoration: BoxDecoration(
                  color: colour,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(icon, size: 56, color: Colors.white),
              ),
              const SizedBox(height: 8),
              FittedBox(
                child: Text(
                  label,
                  style: const TextStyle(
                    color: deepBlue,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
