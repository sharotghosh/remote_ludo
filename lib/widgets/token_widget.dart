import 'package:flutter/material.dart';

import '../app/theme.dart';
import '../models/player.dart';

/// A flat numbered token. A dark ring means it can move.
class TokenWidget extends StatelessWidget {
  const TokenWidget({
    required this.color,
    required this.number,
    required this.movable,
    super.key,
  });

  final PlayerColor color;
  final int number;
  final bool movable;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '${color.label} token $number${movable ? ', can move' : ''}',
      child: Center(
        child: AspectRatio(
          aspectRatio: 1,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: color.paint,
              shape: BoxShape.circle,
              border: Border.all(
                color: movable ? const Color(0xFF17181A) : Colors.white,
                width: movable ? 3 : 2,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(3),
              child: FittedBox(
                child: ExcludeSemantics(
                  child: Text(
                    '$number',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
