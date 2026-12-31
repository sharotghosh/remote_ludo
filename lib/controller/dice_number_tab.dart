import 'package:flutter/material.dart';

import '../app/theme.dart';
import '../remote/controller_session.dart';
import '../widgets/arcade.dart';

class DiceNumberTab extends StatefulWidget {
  const DiceNumberTab({required this.session, super.key});

  final ControllerSession session;

  @override
  State<DiceNumberTab> createState() => _DiceNumberTabState();
}

class _DiceNumberTabState extends State<DiceNumberTab> {
  int? _value;
  String? _requestId;

  @override
  Widget build(BuildContext context) {
    final session = widget.session;
    final request = session.request;
    // A new request starts with nothing selected.
    if (request?.requestId != _requestId) {
      _requestId = request?.requestId;
      _value = null;
    }
    final canSend =
        request != null &&
        !session.awaitingAck &&
        session.status == ControllerStatus.connected;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color:
                request?.dice.player.paint ??
                Theme.of(context).colorScheme.outlineVariant,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            request == null
                ? 'Waiting for a controlled turn...'
                : "${request.dice.player.label.toUpperCase()}'S TURN",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: request == null ? null : Colors.white,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          alignment: WrapAlignment.center,
          children: [
            for (var n = 1; n <= 6; n++)
              SizedBox.square(
                dimension: 84,
                child: ChoiceChip(
                  label: SizedBox(
                    width: 48,
                    child: Text(
                      '$n',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 30),
                    ),
                  ),
                  showCheckmark: false,
                  selected: _value == n,
                  onSelected: canSend
                      ? (_) => setState(() => _value = n)
                      : null,
                ),
              ),
          ],
        ),
        const SizedBox(height: 20),
        Center(
          child: ArcadeButton(
            label: 'Send dice',
            onPressed: canSend && _value != null
                ? () => session.sendDice(_value!)
                : null,
          ),
        ),
        const SizedBox(height: 12),
        Semantics(
          liveRegion: true,
          child: Text(session.note, textAlign: TextAlign.center),
        ),
      ],
    );
  }
}
