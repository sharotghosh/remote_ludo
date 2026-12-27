import 'package:flutter/material.dart';

import '../app/routes.dart';
import '../app/theme.dart';
import '../models/player.dart';
import '../widgets/game_background.dart';

/// Choose which colours play (2, 3 or 4 players).
class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  final _chosen = {...PlayerColor.values};

  @override
  Widget build(BuildContext context) {
    return GameBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          title: const Text('Choose players'),
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              for (final color in PlayerColor.values)
                CheckboxListTile(
                  value: _chosen.contains(color),
                  title: Text(color.label),
                  secondary: CircleAvatar(backgroundColor: color.paint),
                  onChanged: (on) => setState(
                    () => on! ? _chosen.add(color) : _chosen.remove(color),
                  ),
                ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _chosen.length < 2
                    ? null
                    : () => Navigator.pushReplacementNamed(
                        context,
                        Routes.game,
                        arguments: {..._chosen},
                      ),
                child: const Text('Start game'),
              ),
              if (_chosen.length < 2)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text('Pick at least two colours.'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
