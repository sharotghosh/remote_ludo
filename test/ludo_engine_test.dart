import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:remote_ludo/game/board_geometry.dart';
import 'package:remote_ludo/game/game_rules.dart';
import 'package:remote_ludo/game/ludo_engine.dart';
import 'package:remote_ludo/models/game_state.dart';
import 'package:remote_ludo/models/player.dart';

const engine = LudoEngine();
const red = PlayerColor.red;
const green = PlayerColor.green;

/// Red to roll, with tokens placed where the test needs them.
GameState position({
  List<int> r = const [-1, -1, -1, -1],
  List<int> g = const [-1, -1, -1, -1],
}) => GameState(gameId: 't', players: [red, green], tokens: {red: r, green: g});

void main() {
  group('setup', () {
    test('two, three and four players in clockwise order', () {
      final g = engine.newGame([
        PlayerColor.blue,
        red,
        PlayerColor.yellow,
      ], gameId: 'a');
      expect(g.players, [red, PlayerColor.yellow, PlayerColor.blue]);
      expect(engine.newGame(PlayerColor.values, gameId: 'b').players.length, 4);
      expect(() => engine.newGame([red], gameId: 'c'), throwsArgumentError);
    });
  });

  group('entering and moving', () {
    test('only a six leaves the yard', () {
      for (var v = 1; v <= 5; v++) {
        final r = engine.applyRoll(position(), v);
        expect(r.event, GameEvent.noMove);
        expect(r.state.currentPlayer, green);
      }
      final six = engine.applyRoll(position(), 6);
      expect(engine.legalMoves(six.state), [0, 1, 2, 3]);
      final moved = engine.applyMove(six.state, 0);
      expect(moved.state.tokens[red]![0], 0);
      expect(moved.state.currentPlayer, red);
    });

    test('a normal move passes the turn', () {
      final rolled = engine.applyRoll(position(r: [3, -1, -1, -1]), 4);
      final moved = engine.applyMove(rolled.state, 0);
      expect(moved.state.tokens[red]![0], 7);
      expect(moved.state.currentPlayer, green);
      expect(moved.state.dice, isNull);
    });

    test('home needs the exact number and gives another roll', () {
      final over = engine.applyRoll(position(r: [54, -1, -1, -1]), 3);
      expect(over.event, GameEvent.noMove);
      final exact = engine.applyRoll(position(r: [54, -1, -1, -1]), 2);
      final moved = engine.applyMove(exact.state, 0);
      expect(moved.event, GameEvent.reachedHome);
      expect(moved.state.currentPlayer, red);
    });

    test('a third six in a row is forfeited', () {
      var s = position(r: [0, -1, -1, -1]);
      for (var i = 0; i < 2; i++) {
        s = engine.applyMove(engine.applyRoll(s, 6).state, 0).state;
      }
      final third = engine.applyRoll(s, 6);
      expect(third.event, GameEvent.threeSixes);
      expect(third.state.tokens[red]![0], 12);
      expect(third.state.currentPlayer, green);
    });
  });

  group('capture and safe squares', () {
    // Green progress 44 is shared square (13 + 44) % 52 = 5 = Red progress 5.
    test('landing on an opponent sends it home and rolls again', () {
      final s = position(r: [2, -1, -1, -1], g: [44, 44, -1, -1]);
      final r = engine.applyMove(engine.applyRoll(s, 3).state, 0);
      expect(r.event, GameEvent.captured);
      expect(r.state.tokens[green], [-1, -1, -1, -1]);
      expect(r.state.currentPlayer, red);
    });

    test('no capture on any safe square', () {
      for (final square in GameRules.safeSquares) {
        // Choose Red progress so that a roll of 1 lands on the square.
        var target = square;
        if (target == 0) continue; // Red only reaches 0 by entering.
        final greenProgress = (square - 13 + 52) % 52;
        if (greenProgress > 50) continue;
        final s = position(
          r: [target - 1, -1, -1, -1],
          g: [greenProgress, -1, -1, -1],
        );
        final r = engine.applyMove(engine.applyRoll(s, 1).state, 0);
        expect(r.event, GameEvent.moved);
        expect(r.state.tokens[green]![0], greenProgress);
      }
    });

    test('entering does not capture on the start square', () {
      // Green progress 39 stands on Red's start square.
      final s = position(g: [39, -1, -1, -1]);
      final r = engine.applyMove(engine.applyRoll(s, 6).state, 0);
      expect(r.state.tokens[green]![0], 39);
    });
  });

  group('winning', () {
    test('last token home ends a two player game', () {
      final s = position(r: [56, 56, 56, 55]);
      final r = engine.applyMove(engine.applyRoll(s, 1).state, 3);
      expect(r.event, GameEvent.gameOver);
      expect(r.state.ranking, [red, green]);
      expect(() => engine.applyRoll(r.state, 1), throwsStateError);
    });

    test('a finished player is skipped in a longer game', () {
      var s = GameState(
        gameId: 't',
        players: [red, green, PlayerColor.yellow],
        tokens: {
          red: [56, 56, 56, 55],
          green: [-1, -1, -1, -1],
          PlayerColor.yellow: [-1, -1, -1, -1],
        },
      );
      s = engine.applyMove(engine.applyRoll(s, 1).state, 3).state;
      expect(s.ranking, [red]);
      for (var i = 0; i < 4; i++) {
        expect(s.currentPlayer == red, isFalse);
        s = engine.applyRoll(s, 1).state;
      }
    });
  });

  group('teams of two', () {
    const yellow = PlayerColor.yellow;
    const blue = PlayerColor.blue;
    const home = [56, 56, 56, 56];
    const yard = [-1, -1, -1, -1];
    GameState four({
      List<int> r = yard,
      List<int> g = yard,
      List<int> y = yard,
    }) => GameState(
      gameId: 't',
      players: PlayerColor.values,
      tokens: {red: r, green: g, yellow: y, blue: yard},
    );

    test('partners are diagonal and cannot capture each other', () {
      expect(GameRules.partnerOf(red), yellow);
      expect(GameRules.partnerOf(green), blue);
      // Yellow progress 31 is shared square (26 + 31) % 52 = 5 = Red 5.
      final s = four(r: [2, -1, -1, -1], y: [31, -1, -1, -1]);
      final r = engine.applyMove(engine.applyRoll(s, 3).state, 0);
      expect(r.event, GameEvent.moved);
      expect(r.state.tokens[yellow]![0], 31);
    });

    test('a finished player moves the partner, and both must finish', () {
      var r = engine.applyMove(
        engine.applyRoll(four(r: [56, 56, 56, 55]), 1).state,
        3,
      );
      expect(r.event, GameEvent.reachedHome);
      expect(r.state.ranking.length, 0);
      expect(engine.movingColor(r.state), yellow);
      r = engine.applyMove(engine.applyRoll(r.state, 6).state, 0);
      expect(r.state.tokens[yellow]![0], 0);
    });

    test('the last token of the team wins it', () {
      final s = four(r: home, y: [56, 56, 56, 55]);
      final r = engine.applyMove(engine.applyRoll(s, 1).state, 3);
      expect(r.event, GameEvent.gameOver);
      expect(r.state.ranking, [red, yellow, green, blue]);
    });
  });

  group('validation', () {
    test('rejects bad dice, wrong phase and illegal tokens', () {
      expect(() => engine.applyRoll(position(), 0), throwsArgumentError);
      expect(() => engine.applyRoll(position(), 7), throwsArgumentError);
      expect(() => engine.applyMove(position(), 0), throwsStateError);
      final rolled = engine.applyRoll(position(r: [3, -1, -1, -1]), 2);
      expect(() => engine.applyRoll(rolled.state, 2), throwsStateError);
      expect(() => engine.applyMove(rolled.state, 1), throwsStateError);
    });
  });

  group('complete games', () {
    test('1000 random games finish and every turnId is new', () {
      final random = Random(7);
      for (var n = 0; n < 1000; n++) {
        final count = 2 + n % 3;
        var s = engine.newGame(PlayerColor.values.take(count), gameId: '$n');
        final ids = <String>{};
        var rolls = 0;
        while (s.phase != TurnPhase.gameOver) {
          expect(ids.add(s.turnId), isTrue);
          s = engine.applyRoll(s, random.nextInt(6) + 1).state;
          final moves = engine.legalMoves(s);
          if (moves.isNotEmpty) {
            s = engine.applyMove(s, moves[random.nextInt(moves.length)]).state;
          }
          expect(++rolls < 20000, isTrue);
        }
        expect(s.ranking.toSet().length, count);
      }
    });
  });

  group('board', () {
    test('52 unique squares, each touching the next', () {
      final t = BoardGeometry.track;
      expect(t.length, 52);
      expect(t.toSet().length, 52);
      for (var i = 0; i < 52; i++) {
        final a = t[i], b = t[(i + 1) % 52];
        expect(
          (a.col - b.col).abs() <= 1 && (a.row - b.row).abs() <= 1,
          isTrue,
        );
      }
    });

    test('each home column starts beside the last track square', () {
      for (final c in PlayerColor.values) {
        final last = BoardGeometry.track[GameRules.trackSquare(c, 50)!];
        final first = BoardGeometry.homeColumn(c).first;
        expect((last.col - first.col).abs() + (last.row - first.row).abs(), 1);
      }
    });
  });
}
