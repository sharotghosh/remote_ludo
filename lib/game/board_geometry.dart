import '../models/player.dart';
import 'game_rules.dart';

typedef Cell = ({int col, int row});
typedef BoardPoint = ({double x, double y});

/// Maps token progress onto a 15 x 15 grid.
/// Red is top-left, Green top-right, Yellow bottom-right, Blue bottom-left.
abstract final class BoardGeometry {
  static const size = 15;

  /// The 52 shared squares, clockwise from Red's start square.
  static final List<Cell> track = List.unmodifiable([
    for (var c = 1; c <= 5; c++) (col: c, row: 6),
    for (var r = 5; r >= 0; r--) (col: 6, row: r),
    (col: 7, row: 0),
    for (var r = 0; r <= 5; r++) (col: 8, row: r),
    for (var c = 9; c <= 14; c++) (col: c, row: 6),
    (col: 14, row: 7),
    for (var c = 14; c >= 9; c--) (col: c, row: 8),
    for (var r = 9; r <= 14; r++) (col: 8, row: r),
    (col: 7, row: 14),
    for (var r = 14; r >= 9; r--) (col: 6, row: r),
    for (var c = 5; c >= 0; c--) (col: c, row: 8),
    (col: 0, row: 7),
    (col: 0, row: 6),
  ]);

  /// The five coloured squares leading to the centre.
  static List<Cell> homeColumn(PlayerColor color) => [
        for (var i = 1; i <= 5; i++)
          switch (color) {
            PlayerColor.red => (col: i, row: 7),
            PlayerColor.green => (col: 7, row: i),
            PlayerColor.yellow => (col: 14 - i, row: 7),
            PlayerColor.blue => (col: 7, row: 14 - i),
          },
      ];

  /// Top-left cell of a colour's 6 x 6 yard.
  static Cell yardOrigin(PlayerColor color) => switch (color) {
        PlayerColor.red => (col: 0, row: 0),
        PlayerColor.green => (col: 9, row: 0),
        PlayerColor.yellow => (col: 9, row: 9),
        PlayerColor.blue => (col: 0, row: 9),
      };

  /// Centre of a token, in grid units.
  static BoardPoint tokenCentre(PlayerColor color, int index, int progress) {
    if (progress == GameRules.yard) {
      final o = yardOrigin(color);
      return (x: o.col + 2.0 + (index % 2) * 2, y: o.row + 2.0 + (index ~/ 2) * 2);
    }
    if (progress == GameRules.home) {
      return switch (color) {
        PlayerColor.red => (x: 6.5, y: 7.5),
        PlayerColor.green => (x: 7.5, y: 6.5),
        PlayerColor.yellow => (x: 8.5, y: 7.5),
        PlayerColor.blue => (x: 7.5, y: 8.5),
      };
    }
    final square = GameRules.trackSquare(color, progress);
    final cell = square != null
        ? track[square]
        : homeColumn(color)[progress - GameRules.lastTrackProgress - 1];
    return (x: cell.col + 0.5, y: cell.row + 0.5);
  }
}
