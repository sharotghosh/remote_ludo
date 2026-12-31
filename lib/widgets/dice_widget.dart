import 'dart:math';

import 'package:flutter/material.dart';

import '../app/theme.dart';
import '../models/player.dart';

class DiceWidget extends StatefulWidget {
  const DiceWidget({
    required this.value,
    required this.rolling,
    required this.color,
    required this.onTap,
    super.key,
  });

  final int? value;
  final bool rolling;
  final PlayerColor color;
  final VoidCallback? onTap;

  @override
  State<DiceWidget> createState() => _DiceWidgetState();
}

class _DiceWidgetState extends State<DiceWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 500),
  );

  @override
  void initState() {
    super.initState();
    if (widget.rolling) _spin.repeat();
  }

  @override
  void didUpdateWidget(DiceWidget old) {
    super.didUpdateWidget(old);
    if (widget.rolling && !old.rolling) _spin.repeat();
    if (!widget.rolling && old.rolling) _spin.reset();
  }

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final value = widget.value;
    return Semantics(
      button: true,
      enabled: widget.onTap != null,
      label:
          'Roll dice for ${widget.color.label}'
          '${value == null ? '' : '. Last roll $value'}',
      child: InkWell(
        onTap: widget.onTap,
        borderRadius: BorderRadius.circular(16),
        child: RotationTransition(
          turns: _spin,
          child: CustomPaint(
            size: const Size.square(60),
            painter: _DicePainter(
              widget.rolling ? null : value,
              widget.color.paint,
            ),
          ),
        ),
      ),
    );
  }
}

class _DicePainter extends CustomPainter {
  const _DicePainter(this.value, this.colour);

  final int? value;
  final Color colour;

  static const _pips = {
    1: [(2, 2)],
    2: [(1, 1), (3, 3)],
    3: [(1, 1), (2, 2), (3, 3)],
    4: [(1, 1), (3, 1), (1, 3), (3, 3)],
    5: [(1, 1), (3, 1), (2, 2), (1, 3), (3, 3)],
    6: [(1, 1), (3, 1), (1, 2), (3, 2), (1, 3), (3, 3)],
  };

  @override
  void paint(Canvas canvas, Size size) {
    final face = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(size.width * 0.2),
    );
    canvas.drawRRect(face, Paint()..color = Colors.white);
    canvas.drawRRect(
      face.deflate(1),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = colour,
    );
    final pip = Paint()..color = const Color(0xFF17181A);
    final u = size.width / 4;
    if (value == null) {
      // No value yet, or still rolling.
      for (var i = 0; i < 3; i++) {
        canvas.drawCircle(Offset(u * (i + 1), u * 2), u * 0.2, pip);
      }
      return;
    }
    for (final (x, y) in _pips[value]!) {
      canvas.drawCircle(Offset(x * u, y * u), min(u * 0.34, 6), pip);
    }
  }

  @override
  bool shouldRepaint(_DicePainter old) =>
      old.value != value || old.colour != colour;
}
