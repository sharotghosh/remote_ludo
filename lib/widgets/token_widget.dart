import 'package:flutter/material.dart';

import '../app/theme.dart';
import '../models/player.dart';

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
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color.paint,
          shape: BoxShape.circle,
          border: Border.all(
            color: movable ? Colors.black : Colors.white,
            width: movable ? 3 : 1.5,
          ),
          boxShadow: const [BoxShadow(blurRadius: 3, color: Colors.black45)],
        ),
        child: FittedBox(
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: ExcludeSemantics(
              child: Text(
                '$number',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
