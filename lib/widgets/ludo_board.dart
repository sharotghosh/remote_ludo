import 'dart:math';

import 'package:flutter/material.dart';

import '../app/theme.dart';
import '../game/board_geometry.dart';
import '../game/game_controller.dart';
import '../game/game_rules.dart';
import '../models/player.dart';
import 'token_widget.dart';

class LudoBoard extends StatelessWidget {
  const LudoBoard({required this.game, super.key});

  final GameController game;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final cell = constraints.maxWidth / BoardGeometry.size;
          final tokens = _layoutTokens();
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapUp: (details) => _tap(details.localPosition / cell, tokens),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                const Positioned.fill(
                  child: CustomPaint(painter: _BoardPainter()),
                ),
                for (final t in tokens)
                  AnimatedPositioned(
                    key: ValueKey('${t.color.name}-${t.index}'),
                    duration: const Duration(milliseconds: 140),
                    left: (t.centre.dx - t.scale / 2) * cell,
                    // A pawn is taller than wide; its base sits on the square.
                    top: (t.centre.dy - t.scale * 0.85) * cell,
                    width: t.scale * cell,
                    height: t.scale * 1.25 * cell,
                    child: TokenWidget(
                      color: t.color,
                      number: t.index + 1,
                      movable: t.movable,
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Positions in grid units. Tokens sharing a square are fanned out.
  List<_Placed> _layoutTokens() {
    final groups = <Offset, List<(PlayerColor, int)>>{};
    for (final color in game.state.players) {
      for (var i = 0; i < GameRules.tokensPerPlayer; i++) {
        final p = BoardGeometry.tokenCentre(
          color,
          i,
          game.progressOf(color, i),
        );
        groups.putIfAbsent(Offset(p.x, p.y), () => []).add((color, i));
      }
    }
    final movable = game.movableTokens;
    final placed = <_Placed>[];
    groups.forEach((centre, members) {
      for (var n = 0; n < members.length; n++) {
        final (color, index) = members[n];
        final angle = 2 * pi * n / members.length;
        final spread = members.length == 1
            ? Offset.zero
            : Offset(cos(angle), sin(angle)) * 0.24;
        placed.add(
          _Placed(
            color,
            index,
            centre + spread,
            members.length == 1 ? 0.82 : 0.6,
            color == game.state.currentPlayer && movable.contains(index),
          ),
        );
      }
    });
    // Lower tokens overlap higher ones; movable tokens are drawn last.
    placed.sort((a, b) {
      if (a.movable != b.movable) return a.movable ? 1 : -1;
      return a.centre.dy.compareTo(b.centre.dy);
    });
    return placed;
  }

  /// Moves the movable token nearest the tap, if one is within one square.
  void _tap(Offset at, List<_Placed> tokens) {
    _Placed? best;
    for (final t in tokens.where((t) => t.movable)) {
      final distance = (t.centre - at).distance;
      if (distance <= 1 &&
          (best == null || distance < (best.centre - at).distance)) {
        best = t;
      }
    }
    if (best != null) game.move(best.index);
  }
}

class _Placed {
  const _Placed(this.color, this.index, this.centre, this.scale, this.movable);

  final PlayerColor color;
  final int index;
  final Offset centre;
  final double scale;
  final bool movable;
}

class _BoardPainter extends CustomPainter {
  const _BoardPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final u = size.width / BoardGeometry.size;
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = const Color(0xFFB7A98C);
    Paint fill(Color c) => Paint()..color = c;
    Color shade(Color c, double t) => Color.lerp(c, Colors.black, t)!;
    Color tint(Color c, double t) => Color.lerp(c, Colors.white, t)!;
    Paint glossy(Color c, Rect r) => Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [tint(c, 0.22), c, shade(c, 0.22)],
      ).createShader(r);
    Rect cellRect(Cell c) => Rect.fromLTWH(c.col * u, c.row * u, u, u);
    void square(Cell c, Color? colour) {
      final r = cellRect(c);
      canvas.drawRect(
        r,
        colour == null ? fill(const Color(0xFFFFFBF2)) : glossy(colour, r),
      );
      canvas.drawRect(r, line);
    }

    // Board base with a soft shadow and a gold frame.
    final board = Offset.zero & size;
    final frame = RRect.fromRectAndRadius(
      board.inflate(u * 0.18),
      Radius.circular(u * 0.35),
    );
    canvas.drawShadow(Path()..addRRect(frame), Colors.black, 8, false);
    canvas.drawRRect(frame, glossy(const Color(0xFFD9A93A), board));
    canvas.drawRect(board, fill(const Color(0xFFFFFBF2)));

    for (final cell in BoardGeometry.track) {
      square(cell, null);
    }
    for (final color in PlayerColor.values) {
      final o = BoardGeometry.yardOrigin(color);
      final yard = Rect.fromLTWH(o.col * u, o.row * u, 6 * u, 6 * u);
      canvas.drawRect(yard, glossy(color.paint, yard));
      final inner = RRect.fromRectAndRadius(
        yard.deflate(u * 0.8),
        Radius.circular(u * 0.9),
      );
      canvas.drawRRect(
        inner.shift(Offset(0, u * 0.12)),
        fill(shade(color.paint, 0.35)),
      );
      canvas.drawRRect(inner, fill(const Color(0xFFFFFBF2)));
      for (var i = 0; i < GameRules.tokensPerPlayer; i++) {
        final p = BoardGeometry.tokenCentre(color, i, GameRules.yard);
        final spot = Offset(p.x * u, p.y * u);
        canvas.drawCircle(spot, u * 0.68, fill(color.paint));
        canvas.drawCircle(spot, u * 0.52, fill(tint(color.paint, 0.55)));
      }
      final start = BoardGeometry.track[GameRules.startSquare[color]!];
      square(start, color.paint);
      for (final cell in BoardGeometry.homeColumn(color)) {
        square(cell, color.paint);
      }
    }
    for (final s in GameRules.safeSquares) {
      final onColour = GameRules.startSquare.containsValue(s);
      _star(
        canvas,
        cellRect(BoardGeometry.track[s]).center,
        u * 0.38,
        fill(onColour ? Colors.white : const Color(0xFFD9A93A)),
      );
    }

    // An arrow beside each home column shows where that colour turns in.
    for (final color in PlayerColor.values) {
      final entry = BoardGeometry
          .track[GameRules.trackSquare(color, GameRules.lastTrackProgress)!];
      final towards = BoardGeometry.homeColumn(color).first;
      _arrow(
        canvas,
        cellRect(entry).center,
        Offset(
          (towards.col - entry.col).toDouble(),
          (towards.row - entry.row).toDouble(),
        ),
        u,
        fill(color.paint),
      );
    }

    // Centre: one triangle per colour, with a gold medallion.
    final a = 6 * u, b = 9 * u;
    final mid = Offset(7.5 * u, 7.5 * u);
    final centre = Rect.fromLTRB(a, a, b, b);
    final corners = {
      PlayerColor.red: (Offset(a, b), Offset(a, a)),
      PlayerColor.green: (Offset(a, a), Offset(b, a)),
      PlayerColor.yellow: (Offset(b, a), Offset(b, b)),
      PlayerColor.blue: (Offset(b, b), Offset(a, b)),
    };
    corners.forEach((color, pair) {
      final path = Path()
        ..moveTo(pair.$1.dx, pair.$1.dy)
        ..lineTo(pair.$2.dx, pair.$2.dy)
        ..lineTo(mid.dx, mid.dy)
        ..close();
      canvas.drawPath(path, glossy(color.paint, centre));
      canvas.drawPath(path, line);
    });
    canvas.drawCircle(mid, u * 0.42, fill(const Color(0xFFD9A93A)));
    _star(canvas, mid, u * 0.3, fill(Colors.white));
  }

  void _arrow(
    Canvas canvas,
    Offset c,
    Offset direction,
    double u,
    Paint paint,
  ) {
    final side = Offset(-direction.dy, direction.dx);
    final tip = c + direction * (u * 0.32);
    final back = c - direction * (u * 0.22);
    canvas.drawPath(
      Path()
        ..moveTo(tip.dx, tip.dy)
        ..lineTo((back + side * (u * 0.28)).dx, (back + side * (u * 0.28)).dy)
        ..lineTo((back - side * (u * 0.28)).dx, (back - side * (u * 0.28)).dy)
        ..close(),
      paint,
    );
  }

  void _star(Canvas canvas, Offset c, double r, Paint paint) {
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final angle = -pi / 2 + i * pi / 5;
      final radius = i.isEven ? r : r * 0.45;
      final p = c + Offset(cos(angle), sin(angle)) * radius;
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(path..close(), paint);
  }

  @override
  bool shouldRepaint(_BoardPainter oldDelegate) => false;
}
