import 'package:flutter/material.dart';

import '../app/theme.dart';
import '../models/player.dart';
import '../remote/controller_session.dart';

class PlayerSelectionTab extends StatelessWidget {
  const PlayerSelectionTab({required this.session, super.key});

  final ControllerSession session;

  @override
  Widget build(BuildContext context) {
    final enabled =
        session.allowChanges && session.status == ControllerStatus.connected;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Choose the colours whose dice you control.'),
        if (!session.allowChanges)
          const Text('Phone 1 has locked the selection.'),
        for (final color in PlayerColor.values)
          if (session.players.contains(color))
            SwitchListTile(
              value: session.controlled.contains(color),
              onChanged: enabled
                  ? (on) => session.setControlled(color, on)
                  : null,
              secondary: CircleAvatar(backgroundColor: color.paint),
              title: Text(color.label),
              subtitle: Text(
                session.controlled.contains(color)
                    ? 'Controlled by this phone'
                    : 'Normal random dice',
              ),
            ),
      ],
    );
  }
}
