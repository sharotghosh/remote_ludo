import '../models/player.dart';

/// Fixed facts about the board. Change house rules here and in LudoEngine.
abstract final class GameRules {
  static const tokensPerPlayer = 4;
  static const trackLength = 52;
  static const yard = -1;
  static const lastTrackProgress = 50;
  static const home = 56;

  static const startSquare = {
    PlayerColor.red: 0,
    PlayerColor.green: 13,
    PlayerColor.yellow: 26,
    PlayerColor.blue: 39,
  };

  /// Four start squares and four star squares. No captures here.
  static const safeSquares = {0, 8, 13, 21, 26, 34, 39, 47};

  /// The diagonal colour: the team mate in a four player game.
  static PlayerColor partnerOf(PlayerColor color) =>
      PlayerColor.values[(color.index + 2) % PlayerColor.values.length];

  /// Shared-track square (0-51), or null if the token is not on the track.
  static int? trackSquare(PlayerColor color, int progress) {
    if (progress < 0 || progress > lastTrackProgress) return null;
    return (startSquare[color]! + progress) % trackLength;
  }
}
