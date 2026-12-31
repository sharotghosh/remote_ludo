import 'package:flutter/material.dart';

const gold = Color(0xFFFFC53D);
const deepBlue = Color(0xFF0B3C91);

/// A blue panel with a gold edge and a big title.
class ArcadePanel extends StatelessWidget {
  const ArcadePanel({required this.title, required this.child, super.key});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 420),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const RadialGradient(
          radius: 1.1,
          colors: [Color(0xFF1668D8), deepBlue],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: gold, width: 3),
        boxShadow: [
          BoxShadow(color: gold.withValues(alpha: 0.45), blurRadius: 18),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: gold,
                fontSize: 26,
                fontWeight: FontWeight.w900,
                shadows: [Shadow(offset: Offset(0, 3), color: Colors.black54)],
              ),
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }
}

class ArcadeButton extends StatelessWidget {
  const ArcadeButton({required this.label, required this.onPressed, super.key});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: const Color(0xFF1668D8),
        foregroundColor: Colors.white,
        minimumSize: const Size(160, 52),
        side: const BorderSide(color: gold, width: 3),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
      ),
      child: Text(label),
    );
  }
}
