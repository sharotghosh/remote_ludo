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

  /// Dice chosen by the remote controller. Always shown to the players.
  final bool remote;

  /// This player's last roll, if theirs was the most recent.
  final int? dice;
  final bool rolling;
  final VoidCallback? onRoll;

  static const _gold = Color(0xFFFFCA45);

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      width: 164,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.lerp(color.paint, Colors.black, 0.25)!,
            Color.lerp(color.paint, Colors.black, 0.55)!,
          ],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: active ? _gold : Colors.white24,
          width: active ? 3 : 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: active ? _gold.withValues(alpha: 0.55) : Colors.black38,
            blurRadius: active ? 14 : 6,
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                FittedBox(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        color.label,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      if (remote)
                        const Padding(
                          padding: EdgeInsets.only(left: 4),
                          child: Icon(
                            Icons.settings_remote,
                            size: 16,
                            color: _gold,
                            semanticLabel: 'Remote dice',
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                if (place > 0)
                  Text(
                    '#$place',
                    style: const TextStyle(
                      color: _gold,
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  )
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
                              size: 12,
                              color: i < homeCount ? _gold : Colors.white54,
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
