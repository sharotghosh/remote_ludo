import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:remote_ludo/game/dice_logic.dart';
import 'package:remote_ludo/game/game_controller.dart';
import 'package:remote_ludo/models/dice_request.dart';
import 'package:remote_ludo/models/player.dart';

/// Answers only when the test says so, like a remote phone would.
class ManualDice implements DiceSource {
  final requests = <DiceRequest>[];
  late Completer<int> pending;

  @override
  Future<int> roll(DiceRequest request) {
    requests.add(request);
    pending = Completer<int>();
    return pending.future;
  }
}

GameController make(DiceSource dice) => GameController(
      players: [PlayerColor.red, PlayerColor.green],
      diceSourceFor: (_) => dice,
      rollDelay: Duration.zero,
      stepDelay: Duration.zero,
    );

void main() {
  test('waits for the dice and ignores extra taps', () async {
    final dice = ManualDice();
    final game = make(dice);
    final first = game.roll();
    await game.roll();
    expect(dice.requests.length, 1);
    expect(game.rolling, isTrue);
    dice.pending.complete(3);
    await first;
    expect(game.state.currentPlayer, PlayerColor.green);
  });

  test('a result that arrives after restart is dropped', () async {
    final dice = ManualDice();
    final game = make(dice);
    final old = game.roll();
    game.restart();
    final turnId = game.state.turnId;
    dice.pending.complete(6);
    await old;
    expect(game.state.turnId, turnId);
    expect(game.lastRoll, isNull);
  });

  test('a failed or invalid result never becomes a random one', () async {
    final dice = ManualDice();
    final game = make(dice);
    final turnId = game.state.turnId;

    var roll = game.roll();
    dice.pending.completeError(Exception('connection lost'));
    await roll;
    expect(game.state.turnId, turnId);
    expect(game.lastRoll, isNull);

    roll = game.roll();
    dice.pending.complete(9);
    await roll;
    expect(game.state.turnId, turnId);
    expect(game.canRoll, isTrue);
    expect(dice.requests.last.turnId, turnId);
  });

  test('identical choices move automatically', () async {
    final dice = ManualDice();
    final game = make(dice);
    final roll = game.roll();
    dice.pending.complete(6);
    await roll;
    expect(game.state.tokens[PlayerColor.red], [0, -1, -1, -1]);
    expect(game.canRoll, isTrue);
  });
}
