import '../models/game_state.dart';
import '../models/player.dart';
import 'game_rules.dart';

typedef TokenRef = ({PlayerColor color, int index});

abstract final class TokenLogic {
  /// Where a token would land, or null if it cannot use this roll.
  static int? destination(int progress, int dice) {
    if (progress == GameRules.yard) return dice == 6 ? 0 : null;
    final target = progress + dice;
    // The exact number is needed to reach home.
    return target <= GameRules.home ? target : null;
  }

  /// Opponent tokens sent back if [mover] lands on [progress].
  static List<TokenRef> capturedBy(
    GameState state,
    PlayerColor mover,
    int progress,
  ) {
    final square = GameRules.trackSquare(mover, progress);
    if (square == null || GameRules.safeSquares.contains(square)) return [];
    final partner = state.teamPlay ? GameRules.partnerOf(mover) : null;
    return [
      for (final color in state.players)
        if (color != mover && color != partner)
          for (var i = 0; i < GameRules.tokensPerPlayer; i++)
            if (GameRules.trackSquare(color, state.tokens[color]![i]) == square)
              (color: color, index: i),
    ];
  }
}
