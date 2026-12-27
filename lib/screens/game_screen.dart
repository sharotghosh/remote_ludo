import 'package:flutter/material.dart';

import '../game/dice_logic.dart';
import '../game/game_controller.dart';
import '../game/game_rules.dart';
import '../models/game_state.dart';
import '../models/player.dart';
import '../widgets/dice_widget.dart';
import '../widgets/ludo_board.dart';
import '../widgets/player_card.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({required this.players, super.key});

  final Set<PlayerColor> players;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final GameController _game;

  @override
  void initState() {
    super.initState();
    final dice = RandomDiceSource();
    _game = GameController(
      players: widget.players,
      diceSourceFor: (_) => dice,
    );
  }

  @override
  void dispose() {
    _game.dispose();
    super.dispose();
  }

  Future<bool> _confirm(String question) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(question),
        content: const Text('The current game will be lost.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep playing'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Yes'),
          ),
        ],
      ),
    );
    return yes ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<Object?>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final navigator = Navigator.of(context);
        if (await _confirm('Leave this game?')) navigator.pop();
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Ludo'),
          actions: [
            IconButton(
              tooltip: 'Restart game',
              icon: const Icon(Icons.restart_alt),
              onPressed: () async {
                if (await _confirm('Restart the game?')) _game.restart();
              },
            ),
          ],
        ),
        body: SafeArea(
          child: ListenableBuilder(
            listenable: _game,
            builder: (context, _) => OrientationBuilder(
              builder: (context, orientation) {
                final board = Padding(
                  padding: const EdgeInsets.all(8),
                  child: Center(child: LudoBoard(game: _game)),
                );
                final panel = _panel(context);
                return orientation == Orientation.portrait
                    ? Column(children: [Expanded(child: board), panel])
                    : Row(children: [
                        Expanded(child: board),
                        Expanded(child: Center(child: SingleChildScrollView(child: panel))),
                      ]);
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _panel(BuildContext context) {
    final state = _game.state;
    final over = state.phase == TurnPhase.gameOver;
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              for (final color in state.players)
                PlayerCard(
                  color: color,
                  homeCount:
                      state.tokens[color]!
                      .where((p) => p == GameRules.home)
                      .length,
                  active: !over && color == state.currentPlayer,
                  place: state.ranking.indexOf(color) + 1,
                ),
            ],
          ),
          const SizedBox(height: 8),
          Semantics(
            liveRegion: true,
            child: Text(_game.message, textAlign: TextAlign.center),
          ),
          const SizedBox(height: 8),
          if (over)
            FilledButton(
              onPressed: _game.restart,
              child: const Text('Play again'),
            )
          else
            DiceWidget(
              value: _game.lastRoll,
              rolling: _game.rolling,
              color: state.currentPlayer,
              onTap: _game.canRoll ? _game.roll : null,
            ),
          // Buttons as well as board taps, for easier and accessible control.
          SizedBox(
            height: 48,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final i in _game.movableTokens)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ActionChip(
                      label: Text('Token ${i + 1}'),
                      onPressed: () => _game.move(i),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
