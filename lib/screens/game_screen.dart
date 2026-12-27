import 'package:flutter/material.dart';

import '../game/dice_logic.dart';
import '../game/game_controller.dart';
import '../game/game_rules.dart';
import '../models/game_state.dart';
import '../models/player.dart';
import '../widgets/game_background.dart';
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
    _game = GameController(players: widget.players, diceSourceFor: (_) => dice);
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
      child: GameBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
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
              builder: (context, _) => OrientationBuilder(builder: _layout),
            ),
          ),
        ),
      ),
    );
  }

  /// Each player sits at the corner of the board that matches their yard.
  Widget _layout(BuildContext context, Orientation orientation) {
    final board = Padding(
      padding: const EdgeInsets.all(10),
      child: Center(heightFactor: 1, child: LudoBoard(game: _game)),
    );
    if (orientation == Orientation.portrait) {
      return Column(
        children: [
          Expanded(
            child: Center(
              // Keeps the corner panels close to the board on tall phones.
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _corners(PlayerColor.red, PlayerColor.green),
                    Flexible(child: board),
                    _corners(PlayerColor.blue, PlayerColor.yellow),
                  ],
                ),
              ),
            ),
          ),
          _status(),
        ],
      );
    }
    Widget side(PlayerColor top, PlayerColor bottom) => Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [_seat(top), _seat(bottom)],
      ),
    );
    return Column(
      children: [
        Expanded(
          child: Row(
            children: [
              side(PlayerColor.red, PlayerColor.blue),
              board,
              side(PlayerColor.green, PlayerColor.yellow),
            ],
          ),
        ),
        _status(),
      ],
    );
  }

  Widget _corners(PlayerColor left, PlayerColor right) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    child: Row(
      children: [
        Expanded(
          child: Align(alignment: Alignment.centerLeft, child: _seat(left)),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Align(alignment: Alignment.centerRight, child: _seat(right)),
        ),
      ],
    ),
  );

  Widget _seat(PlayerColor color) {
    final state = _game.state;
    // Colours that are not playing leave their corner empty.
    if (!state.players.contains(color)) return const SizedBox.shrink();
    final active =
        state.phase != TurnPhase.gameOver && color == state.currentPlayer;
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: PlayerCard(
        color: color,
        homeCount: state.tokens[color]!
            .where((p) => p == GameRules.home)
            .length,
        active: active,
        place: state.ranking.indexOf(color) + 1,
        dice: _game.lastRoller == color ? _game.lastRoll : null,
        rolling: active && _game.rolling,
        onRoll: active && _game.canRoll ? _game.roll : null,
      ),
    );
  }

  Widget _status() {
    final over = _game.state.phase == TurnPhase.gameOver;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            liveRegion: true,
            child: Text(_game.message, textAlign: TextAlign.center),
          ),
          // Buttons as well as board taps, for easier and accessible control.
          SizedBox(
            height: 48,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                children: [
                  if (over)
                    FilledButton(
                      onPressed: _game.restart,
                      child: const Text('Play again'),
                    ),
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
          ),
        ],
      ),
    );
  }
}
