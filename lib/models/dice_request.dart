import 'player.dart';

/// "Phone 1 needs a dice value for this colour, for this exact roll."
///
/// Phase 3 adds requestId, roomId and timestamp for network use.
class DiceRequest {
  const DiceRequest({required this.turnId, required this.player});

  final String turnId;
  final PlayerColor player;
}
