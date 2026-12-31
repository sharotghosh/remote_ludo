import 'package:flutter/foundation.dart';

import '../models/dice_request.dart';
import '../models/game_state.dart';
import '../models/player.dart';
import 'game_rules.dart';
import 'ludo_engine.dart';

import 'dice_logic.dart';

/// Connects the rules to the screen: asks for dice, animates moves.
class GameController extends ChangeNotifier {
  GameController({
    required Iterable<PlayerColor> players,
    required this.diceSourceFor,
    this.rollDelay = const Duration(milliseconds: 600),
    this.stepDelay = const Duration(milliseconds: 160),
    this.engine = const LudoEngine(),
  }) : _colors = List.of(players) {
    _reset();
  }

  /// Phase 8 returns a remote source here for remotely controlled colours.
  final DiceSource Function(PlayerColor color) diceSourceFor;
  final Duration rollDelay;
  final Duration stepDelay;
  final LudoEngine engine;
  final List<PlayerColor> _colors;

  late GameState _state;
  int _games = 0;
  bool _busy = false;
  bool _disposed = false;
  bool _rolling = false;
  int? _lastRoll;
  PlayerColor? _lastRoller;
  String _message = '';
  ({int index, int progress})? _walking;

  GameState get state => _state;
  bool get rolling => _rolling;
  int? get lastRoll => _lastRoll;
  PlayerColor? get lastRoller => _lastRoller;
  String get message => _message;
  bool get canRoll => !_busy && _state.phase == TurnPhase.awaitingRoll;
  List<int> get movableTokens => _busy ? const [] : engine.legalMoves(_state);

  /// Whose tokens the current turn moves (the partner, once you finish).
  PlayerColor get movingColor => engine.movingColor(_state);

  /// Token position to draw, including the in-between steps of a move.
  int progressOf(PlayerColor color, int index) {
    final walk = _walking;
    if (walk != null && color == movingColor && index == walk.index) {
      return walk.progress;
    }
    return _state.tokens[color]![index];
  }

  void restart() {
    _reset();
    notifyListeners();
  }

  Future<void> roll() async {
    if (!canRoll) return;
    final game = _games;
    final player = _state.currentPlayer;
    final request = DiceRequest(turnId: _state.turnId, player: player);
    _busy = true;
    _rolling = true;
    _message = '${player.label} is rolling...';
    notifyListeners();

    final TurnResult result;
    final int value;
    try {
      value = await diceSourceFor(player).roll(request);
      await Future<void>.delayed(rollDelay);
      // The game was restarted or closed while we waited: drop this result.
      if (_isStale(game)) return;
      result = engine.applyRoll(_state, value);
    } catch (_) {
      if (_isStale(game)) return;
      _busy = false;
      _rolling = false;
      // Never substitute a random value for a failed request.
      _message = 'No valid dice result. Tap the dice to try again.';
      notifyListeners();
      return;
    }

    _state = result.state;
    _lastRoll = value;
    _lastRoller = player;
    _rolling = false;
    _busy = false;
    _message = switch (result.event) {
      GameEvent.threeSixes =>
        'Three sixes in a row. ${player.label} loses the turn.',
      GameEvent.noMove => '${player.label} rolled $value: no move possible.',
      _ => '${player.label} rolled $value. Choose a token.',
    };
    notifyListeners();

    // If every choice does the same thing, do not make the player tap.
    final moves = engine.legalMoves(_state);
    if (moves.isNotEmpty &&
        moves.map((i) => _state.tokens[movingColor]![i]).toSet().length == 1) {
      await move(moves.first);
    }
  }

  Future<void> move(int tokenIndex) async {
    if (!movableTokens.contains(tokenIndex)) return;
    final game = _games;
    final player = _state.currentPlayer;
    final from = _state.tokens[movingColor]![tokenIndex];
    final dice = _state.dice!;
    _busy = true;

    final steps = from == GameRules.yard
        ? const [0]
        : [for (var p = from + 1; p <= from + dice; p++) p];
    for (final p in steps) {
      _walking = (index: tokenIndex, progress: p);
      notifyListeners();
      await Future<void>.delayed(stepDelay);
      if (_isStale(game)) return;
    }

    final result = engine.applyMove(_state, tokenIndex);
    _walking = null;
    _busy = false;
    _state = result.state;
    _message = switch (result.event) {
      GameEvent.captured => '${player.label} captured a token and rolls again!',
      GameEvent.reachedHome =>
        '${player.label} got a token home and rolls again!',
      GameEvent.playerFinished => '${player.label} has finished!',
      GameEvent.gameOver =>
        _state.teamPlay
            ? '${_state.ranking[0].label} and ${_state.ranking[1].label} '
                  'win the game!'
            : '${_state.ranking.first.label} wins the game!',
      _ => '${_state.currentPlayer.label} to roll.',
    };
    notifyListeners();
  }

  bool _isStale(int game) => _disposed || game != _games;

  void _reset() {
    _games++;
    _state = engine.newGame(
      _colors,
      gameId: '${DateTime.now().microsecondsSinceEpoch}-$_games',
    );
    _busy = false;
    _rolling = false;
    _walking = null;
    _lastRoll = null;
    _lastRoller = null;
    _message = '${_state.currentPlayer.label} to roll.';
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
