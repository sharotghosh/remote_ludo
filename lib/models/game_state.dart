import 'player.dart';

enum TurnPhase { awaitingRoll, awaitingMove, gameOver }

/// An immutable snapshot of a game. Only LudoEngine creates new ones.
class GameState {
  GameState({
    required this.gameId,
    required List<PlayerColor> players,
    required Map<PlayerColor, List<int>> tokens,
    this.currentIndex = 0,
    this.turnNumber = 1,
    this.phase = TurnPhase.awaitingRoll,
    this.dice,
    this.consecutiveSixes = 0,
    List<PlayerColor> ranking = const [],
  }) : players = List.unmodifiable(players),
       tokens = Map.unmodifiable({
         for (final e in tokens.entries) e.key: List<int>.unmodifiable(e.value),
       }),
       ranking = List.unmodifiable(ranking);

  final String gameId;
  final List<PlayerColor> players;

  /// Progress of each token: -1 yard, 0-50 track, 51-55 home column, 56 home.
  final Map<PlayerColor, List<int>> tokens;

  final int currentIndex;

  /// Goes up before every roll, including extra rolls.
  final int turnNumber;
  final TurnPhase phase;

  /// The rolled value, only while waiting for a token to be chosen.
  final int? dice;
  final int consecutiveSixes;

  /// Finishing order. The first entry is the winner.
  final List<PlayerColor> ranking;

  PlayerColor get currentPlayer => players[currentIndex];

  /// Four players always play as two diagonal teams.
  bool get teamPlay => players.length == 4;

  /// Unique for every roll. A dice result is only valid for one turnId.
  String get turnId => '$gameId-$turnNumber';

  GameState copyWith({
    Map<PlayerColor, List<int>>? tokens,
    int? currentIndex,
    int? turnNumber,
    TurnPhase? phase,
    int? dice,
    bool clearDice = false,
    int? consecutiveSixes,
    List<PlayerColor>? ranking,
  }) {
    return GameState(
      gameId: gameId,
      players: players,
      tokens: tokens ?? this.tokens,
      currentIndex: currentIndex ?? this.currentIndex,
      turnNumber: turnNumber ?? this.turnNumber,
      phase: phase ?? this.phase,
      dice: clearDice ? null : (dice ?? this.dice),
      consecutiveSixes: consecutiveSixes ?? this.consecutiveSixes,
      ranking: ranking ?? this.ranking,
    );
  }
}
