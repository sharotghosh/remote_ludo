import 'package:flutter/material.dart';

import '../controller/dice_number_tab.dart';
import '../controller/player_selection_tab.dart';
import '../remote/controller_session.dart';
import '../widgets/arcade.dart';
import '../widgets/connection_indicator.dart';
import '../widgets/game_background.dart';

/// Phone 2: join form first, then exactly two tabs.
class ControllerScreen extends StatefulWidget {
  const ControllerScreen({super.key});

  @override
  State<ControllerScreen> createState() => _ControllerScreenState();
}

class _ControllerScreenState extends State<ControllerScreen> {
  final _session = ControllerSession();
  final _address = TextEditingController();
  final _pin = TextEditingController();

  @override
  void dispose() {
    _session.dispose();
    _address.dispose();
    _pin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GameBackground(
      child: ListenableBuilder(
        listenable: _session,
        builder: (context, _) {
          final joined =
              _session.status == ControllerStatus.connected ||
              _session.status == ControllerStatus.reconnecting;
          return DefaultTabController(
            length: 2,
            child: Scaffold(
              backgroundColor: Colors.transparent,
              appBar: AppBar(
                backgroundColor: Colors.transparent,
                title: const Text('Remote Controller'),
                actions: [
                  ConnectionIndicator(
                    connected: _session.status == ControllerStatus.connected,
                  ),
                  if (joined)
                    IconButton(
                      tooltip: 'Disconnect',
                      icon: const Icon(Icons.link_off),
                      onPressed: _session.disconnect,
                    ),
                ],
                bottom: joined
                    ? const TabBar(
                        tabs: [
                          Tab(text: 'SELECT PLAYER'),
                          Tab(text: 'DICE NUMBER'),
                        ],
                      )
                    : null,
              ),
              body: SafeArea(child: joined ? _tabs() : _joinForm()),
            ),
          );
        },
      ),
    );
  }

  Widget _tabs() => Column(
    children: [
      if (_session.status == ControllerStatus.reconnecting)
        const MaterialBanner(
          content: Text('Connection lost. Reconnecting...'),
          actions: [
            SizedBox.square(dimension: 24, child: CircularProgressIndicator()),
          ],
        ),
      if (_session.request case final request?)
        Builder(
          builder: (context) => Padding(
            padding: const EdgeInsets.all(8),
            child: ArcadeButton(
              label: "${request.dice.player.label.toUpperCase()}'S TURN",
              onPressed: () => DefaultTabController.of(context).animateTo(1),
            ),
          ),
        ),
      Expanded(
        child: TabBarView(
          children: [
            PlayerSelectionTab(session: _session),
            DiceNumberTab(session: _session),
          ],
        ),
      ),
    ],
  );

  Widget _joinForm() {
    final busy = _session.status != ControllerStatus.disconnected;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: ArcadePanel(
          title: 'JOIN GAME',
          child: Column(
            children: [
              const Text(
                'Both phones must be on the same Wi-Fi. On Phone 1, start a '
                'game and tap the remote button.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _address,
                enabled: !busy,
                keyboardType: TextInputType.url,
                decoration: const InputDecoration(
                  labelText: 'Phone 1 address',
                  hintText: '192.168.0.10',
                ),
              ),
              TextField(
                controller: _pin,
                enabled: !busy,
                keyboardType: TextInputType.number,
                maxLength: 6,
                decoration: const InputDecoration(labelText: 'PIN'),
              ),
              ArcadeButton(
                label: 'CONNECT',
                onPressed: busy
                    ? null
                    : () => _session.connect(_address.text, _pin.text),
              ),
              const SizedBox(height: 12),
              Semantics(
                liveRegion: true,
                child: Text(switch (_session.status) {
                  ControllerStatus.connecting => 'Connecting...',
                  ControllerStatus.waitingApproval => 'Tap ALLOW on Phone 1.',
                  _ => _session.note,
                }, textAlign: TextAlign.center),
              ),
              if (busy)
                TextButton(
                  onPressed: _session.disconnect,
                  child: const Text('Cancel'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
