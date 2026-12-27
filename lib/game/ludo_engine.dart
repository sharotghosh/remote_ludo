import '../models/game_state.dart';
import '../models/player.dart';
import 'game_rules.dart';
import 'token_logic.dart';

enum GameEvent {
  chooseToken,
  noMove,
  threeSixes,
  moved,
  captured,
  reachedHome,
  playerFinished,
  gameOver,
}

typedef TurnResult = ({GameState state, GameEvent event});

/// All Ludo rules. Pure Dart: no UI, no networking, no randomness.
class LudoEngine {
  const LudoEngine();

  GameState newGame(Iterable<PlayerColor> colors, {required String gameId}) {
    final chosen = colors.toSet();
    if (chosen.length < 2) {
      throw ArgumentError('A game needs at least two different colours.');
    }
    // Keep the clockwise order whatever order the colours were picked in.
    final players = PlayerColor.values.where(chosen.contains).toList();
    return GameState(
      gameId: gameId,
      players: players,
      tokens: {
        for (final p in players)
          p: List.filled(GameRules.tokensPerPlayer, GameRules.yard),
      },
    );
  }

  /// Token indexes that may move with the current dice value.
  List<int> legalMoves(GameState state) {
    if (state.phase != TurnPhase.awaitingMove) return const [];
    return _movable(state, state.dice!);
  }

  TurnResult applyRoll(GameState state, int value) {
    if (state.phase != TurnPhase.awaitingRoll) {
      throw StateError('A roll is not expected now.');
    }
    if (value < 1 || value > 6) {
      throw ArgumentError.value(value, 'value', 'Dice must be 1 to 6');
    }
    final sixes = value == 6 ? state.consecutiveSixes + 1 : 0;
    if (sixes == 3) {
      return (state: _passTurn(state), event: GameEvent.threeSixes);
    }
    if (_movable(state, value).isEmpty) {
      final next = value == 6
          ? _rollAgain(state.copyWith(consecutiveSixes: sixes))
          : _passTurn(state);
      return (state: next, event: GameEvent.noMove);
    }
    return (
      state: state.copyWith(
        phase: TurnPhase.awaitingMove,
        dice: value,
        consecutiveSixes: sixes,
      ),
      event: GameEvent.chooseToken,
    );
  }

  TurnResult applyMove(GameState state, int tokenIndex) {
    if (!legalMoves(state).contains(tokenIndex)) {
      throw StateError('Token $tokenIndex cannot move now.');
    }
    final mover = state.currentPlayer;
    final dice = state.dice!;
    final target = TokenLogic.destination(
      state.tokens[mover]![tokenIndex],
      dice,
    )!;
    final captured = TokenLogic.capturedBy(state, mover, target);

    final tokens = {
      for (final e in state.tokens.entries) e.key: List<int>.of(e.value),
    };
    tokens[mover]![tokenIndex] = target;
    for (final t in captured) {
      tokens[t.color]![t.index] = GameRules.yard;
    }
    var next = state.copyWith(tokens: tokens);

    if (tokens[mover]!.every((p) => p == GameRules.home)) {
      final ranking = [...state.ranking, mover];
      final left = state.players.where((p) => !ranking.contains(p)).toList();
      if (left.length == 1) {
        return (
          state: next.copyWith(
            phase: TurnPhase.gameOver,
            clearDice: true,
            ranking: [...ranking, left.single],
          ),
          event: GameEvent.gameOver,
        );
      }
      return (
        state: _passTurn(next.copyWith(ranking: ranking)),
        event: GameEvent.playerFinished,
      );
    }

    final reachedHome = target == GameRules.home;
    next = (dice == 6 || captured.isNotEmpty || reachedHome)
        ? _rollAgain(next)
        : _passTurn(next);
    final event = captured.isNotEmpty
        ? GameEvent.captured
        : reachedHome
        ? GameEvent.reachedHome
        : GameEvent.moved;
    return (state: next, event: event);
  }

  List<int> _movable(GameState state, int dice) {
    final progress = state.tokens[state.currentPlayer]!;
    return [
      for (var i = 0; i < progress.length; i++)
        if (TokenLogic.destination(progress[i], dice) != null) i,
    ];
  }

  GameState _rollAgain(GameState s) => s.copyWith(
    phase: TurnPhase.awaitingRoll,
    clearDice: true,
    turnNumber: s.turnNumber + 1,
  );

  GameState _passTurn(GameState s) {
    var index = s.currentIndex;
    do {
      index = (index + 1) % s.players.length;
    } while (s.ranking.contains(s.players[index]));
    return _rollAgain(s).copyWith(currentIndex: index, consecutiveSixes: 0);
  }
}
