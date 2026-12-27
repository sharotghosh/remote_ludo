import 'dart:math';

import '../models/dice_request.dart';

/// Where a dice value comes from. The game does not care whether the answer is
/// instant (random) or arrives later from another phone (Phase 8).
abstract interface class DiceSource {
  Future<int> roll(DiceRequest request);
}

class RandomDiceSource implements DiceSource {
  RandomDiceSource([Random? random]) : _random = random ?? Random.secure();

  final Random _random;

  @override
  Future<int> roll(DiceRequest request) async => _random.nextInt(6) + 1;
}
