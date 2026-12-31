import 'package:flutter/material.dart';

import '../app/theme.dart';
import '../models/player.dart';
import 'dice_widget.dart';

/// A corner panel: who the player is, their progress and their own dice.
class PlayerCard extends StatelessWidget {
  const PlayerCard({
    required this.color,
    required this.homeCount,
    required this.active,
    required this.place,
    required this.remote,
    required this.team,
    required this.dice,
    required this.rolling,
    required this.onRoll,
    super.key,
  });

  final PlayerColor color;
  final int homeCount;
  final bool active;

  /// 1, 2, 3... once finished, otherwise 0.
  final int place;

  /// 1 or 2 in a team game, otherwise null.
  final int? team;

  /// Dice chosen by the remote controller. Always shown to the players.
  final bool remote;

  /// This player's last roll, if theirs was the most recent.
  final int? dice;
  final bool rolling;
  final VoidCallback? onRoll;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ink = theme.colorScheme.onSurface;
    return Container(
      width: 164,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: active ? color.paint : theme.colorScheme.outlineVariant,
          width: 2,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(color.label, style: theme.textTheme.titleSmall),
                if (team != null)
                  Text('Team $team', style: theme.textTheme.bodySmall),
                // Players must be able to see whose dice are not random.
                if (remote) Text('Remote', style: theme.textTheme.bodySmall),
                const SizedBox(height: 4),
                if (place > 0)
                  Text('#$place', style: theme.textTheme.titleMedium)
                else
                  // One dot for each token that has reached home.
                  Semantics(
                    label: '$homeCount of 4 tokens home',
                    child: Row(
                      children: [
                        for (var i = 0; i < 4; i++)
                          Padding(
                            padding: const EdgeInsets.only(right: 3),
                            child: Icon(
                              i < homeCount
                                  ? Icons.circle
                                  : Icons.circle_outlined,
                              size: 10,
                              color: i < homeCount ? color.paint : ink,
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          // Waiting players see a dimmed dice.
          Opacity(
            opacity: active || dice != null ? 1 : 0.35,
            child: DiceWidget(
              value: dice,
              rolling: rolling,
              color: color,
              onTap: onRoll,
            ),
          ),
        ],
      ),
    );
  }
}
