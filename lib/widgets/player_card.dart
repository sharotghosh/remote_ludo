import 'package:flutter/material.dart';

import '../app/theme.dart';
import '../models/player.dart';

class PlayerCard extends StatelessWidget {
  const PlayerCard({
    required this.color,
    required this.homeCount,
    required this.active,
    required this.place,
    super.key,
  });

  final PlayerColor color;
  final int homeCount;
  final bool active;

  /// 1, 2, 3... once finished, otherwise 0.
  final int place;

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: CircleAvatar(backgroundColor: color.paint),
      label: Text(
        place > 0
            ? '${color.label} - #$place'
            : '${color.label} $homeCount/4${active ? ' - turn' : ''}',
      ),
      side: BorderSide(
        color: active ? color.paint : Theme.of(context).dividerColor,
        width: active ? 3 : 1,
      ),
    );
  }
}
