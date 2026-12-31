import 'package:flutter/material.dart';

class ConnectionIndicator extends StatelessWidget {
  const ConnectionIndicator({required this.connected, super.key});

  final bool connected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Tooltip(
        message: connected ? 'Connected' : 'Not connected',
        child: Icon(
          connected ? Icons.wifi : Icons.wifi_off,
          color: connected ? Colors.greenAccent : Colors.white54,
        ),
      ),
    );
  }
}
