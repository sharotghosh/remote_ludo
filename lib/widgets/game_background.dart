import 'package:flutter/material.dart';

import '../app/theme.dart';

/// Purple backdrop with a faint diamond pattern. Text on it is always light.
class GameBackground extends StatelessWidget {
  const GameBackground({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: dark
              ? const [Color(0xFF241047), Color(0xFF0D0822)]
              : const [Color(0xFF6A3BC0), Color(0xFF34206E)],
        ),
      ),
      child: CustomPaint(
        painter: const _DiamondPainter(),
        child: Theme(data: buildTheme(Brightness.dark), child: child),
      ),
    );
  }
}

class _DiamondPainter extends CustomPainter {
  const _DiamondPainter();

  @override
  void paint(Canvas canvas, Size size) {
    const gap = 56.0;
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.05);
    var row = 0;
    for (var y = 0.0; y < size.height + gap; y += gap / 2, row++) {
      for (var x = row.isEven ? 0.0 : gap / 2; x < size.width + gap; x += gap) {
        canvas.drawPath(
          Path()
            ..moveTo(x, y - 12)
            ..lineTo(x + 12, y)
            ..lineTo(x, y + 12)
            ..lineTo(x - 12, y)
            ..close(),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_DiamondPainter oldDelegate) => false;
}
