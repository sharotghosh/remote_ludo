import 'package:flutter/material.dart';

import '../app/theme.dart';
import '../models/player.dart';

/// A glossy numbered pawn. A gold ring means it can move.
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
      child: CustomPaint(painter: _PawnPainter(color.paint, number, movable)),
    );
  }
}

class _PawnPainter extends CustomPainter {
  const _PawnPainter(this.colour, this.number, this.movable);

  final Color colour;
  final int number;
  final bool movable;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final dark = Color.lerp(colour, Colors.black, 0.4)!;
    final light = Color.lerp(colour, Colors.white, 0.45)!;
    final foot = Rect.fromLTWH(w * 0.08, h * 0.72, w * 0.84, h * 0.26);

    canvas.drawOval(
      foot.shift(Offset(0, h * 0.04)),
      Paint()..color = Colors.black38,
    );
    if (movable) {
      canvas.drawOval(
        foot.inflate(w * 0.08),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.12
          ..color = const Color(0xFFFFB300),
      );
    }

    Paint shaded(Rect r) => Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.4, -0.5),
        radius: 0.9,
        colors: [light, colour, dark],
      ).createShader(r);
    final edge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.06
      ..color = Colors.white;

    // Body: a cone with a rounded base.
    final body = Path()
      ..moveTo(w * 0.36, h * 0.36)
      ..lineTo(w * 0.64, h * 0.36)
      ..quadraticBezierTo(w * 0.7, h * 0.66, w * 0.9, h * 0.82)
      ..quadraticBezierTo(w * 0.5, h * 1.02, w * 0.1, h * 0.82)
      ..quadraticBezierTo(w * 0.3, h * 0.66, w * 0.36, h * 0.36)
      ..close();
    canvas.drawPath(body, edge);
    canvas.drawPath(body, shaded(body.getBounds()));

    final head = Rect.fromCircle(
      center: Offset(w / 2, h * 0.27),
      radius: w * 0.25,
    );
    canvas.drawOval(head, edge);
    canvas.drawOval(head, shaded(head));

    final label = TextPainter(
      text: TextSpan(
        text: '$number',
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w900,
          fontSize: w * 0.38,
          shadows: const [Shadow(color: Colors.black87, blurRadius: 2)],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    label.paint(
      canvas,
      Offset((w - label.width) / 2, h * 0.68 - label.height / 2),
    );
    label.dispose();
  }

  @override
  bool shouldRepaint(_PawnPainter old) =>
      old.colour != colour || old.number != number || old.movable != movable;
}
