import 'package:flutter/material.dart';

import '../app/routes.dart';
import '../app/theme.dart';
import '../models/player.dart';
import '../widgets/arcade.dart';
import '../widgets/game_background.dart';
import '../widgets/token_widget.dart';

/// Two steps: how many players, then which colours.
class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  int _count = 2;
  bool _pickingColours = false;
  final _chosen = <PlayerColor>[];

  void _start(Iterable<PlayerColor> colours) => Navigator.pushReplacementNamed(
    context,
    Routes.game,
    arguments: colours.toSet(),
  );

  void _next() {
    if (_count == 4) return _start(PlayerColor.values);
    setState(() {
      _pickingColours = true;
      _chosen.clear();
    });
  }

  void _toggle(PlayerColor c) {
    setState(() {
      if (_chosen.remove(c)) return;
      // With 2 players one choice is enough: the opponent sits opposite.
      final limit = _count == 2 ? 1 : _count;
      if (_chosen.length == limit) _chosen.removeAt(0);
      _chosen.add(c);
    });
  }

  bool get _ready => _chosen.length == (_count == 2 ? 1 : _count);

  List<PlayerColor> get _colours => _count == 2
      ? [_chosen.first, PlayerColor.values[(_chosen.first.index + 2) % 4]]
      : _chosen;

  @override
  Widget build(BuildContext context) {
    return PopScope<Object?>(
      canPop: !_pickingColours,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _pickingColours = false);
      },
      child: GameBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    _pickingColours ? _colourPanel() : _countPanel(),
                    const SizedBox(height: 20),
                    Wrap(
                      spacing: 16,
                      runSpacing: 12,
                      alignment: WrapAlignment.center,
                      children: [
                        ArcadeButton(
                          label: 'BACK',
                          onPressed: () => Navigator.maybePop(context),
                        ),
                        ArcadeButton(
                          label: _pickingColours ? 'PLAY' : 'NEXT',
                          onPressed: !_pickingColours
                              ? _next
                              : (_ready ? () => _start(_colours) : null),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _countPanel() => ArcadePanel(
    title: 'SELECT PLAYERS',
    child: Column(
      children: [
        for (final n in [2, 3, 4])
          ListTile(
            onTap: () => setState(() => _count = n),
            selected: _count == n,
            leading: Icon(
              _count == n ? Icons.check_circle : Icons.circle_outlined,
              color: gold,
              size: 36,
            ),
            title: Text(
              '$n PLAYERS',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
      ],
    ),
  );

  Widget _colourPanel() => ArcadePanel(
    title: _count == 2 ? 'SELECT YOUR COLOUR' : 'SELECT $_count COLOURS',
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        for (final c in PlayerColor.values)
          Expanded(
            child: Semantics(
              button: true,
              selected: _chosen.contains(c),
              label: c.label,
              child: InkWell(
                key: ValueKey('pick-${c.name}'),
                onTap: () => _toggle(c),
                child: Column(
                  children: [
                    SizedBox(
                      width: 44,
                      height: 55,
                      child: ExcludeSemantics(
                        child: TokenWidget(color: c, number: 1, movable: false),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Icon(
                      _chosen.contains(c)
                          ? Icons.check_circle
                          : Icons.circle_outlined,
                      color: Color.lerp(c.paint, Colors.white, 0.25),
                      size: 46,
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    ),
  );
}
