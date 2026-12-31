import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';

import '../connection/connection_transport.dart';
import '../connection/local_wifi_transport.dart';
import '../models/dice_request.dart';
import '../models/player.dart';
import 'protocol.dart';

enum ControllerStatus {
  disconnected,
  connecting,
  waitingApproval,
  connected,
  reconnecting,
}

typedef RemoteRequest = ({String requestId, DiceRequest dice});

/// Phone 2. It can only choose colours and send numbers.
class ControllerSession extends ChangeNotifier {
  ControllerSession({
    this.pingEvery = const Duration(seconds: 3),
    this.silenceLimit = const Duration(seconds: 10),
  });

  final Duration pingEvery;
  final Duration silenceLimit;

  ControllerStatus status = ControllerStatus.disconnected;
  Set<PlayerColor> players = {};
  Set<PlayerColor> controlled = {};
  bool allowChanges = true;
  RemoteRequest? request;

  /// What happened to the last thing we did.
  String note = '';
  bool awaitingAck = false;

  ConnectionTransport? _link;
  String _host = '';
  String _pin = '';
  int _port = LocalWifiTransport.defaultPort;
  String? _token;
  Timer? _ping;
  Timer? _retry;
  DateTime _lastHeard = DateTime.now();
  int _attempt = 0;
  bool _disposed = false;

  Future<void> connect(
    String host,
    String pin, {
    int port = LocalWifiTransport.defaultPort,
  }) async {
    disconnect();
    _host = host.trim();
    _pin = pin.trim();
    _port = port;
    note = '';
    await _open(ControllerStatus.connecting);
  }

  Future<void> _open(ControllerStatus while_) async {
    final attempt = ++_attempt;
    status = while_;
    notifyListeners();
    final ConnectionTransport link;
    try {
      link = await LocalWifiTransport.connect(_host, _port);
    } on SocketException {
      if (attempt == _attempt) _lost('Cannot reach Phone 1.');
      return;
    }
    if (attempt != _attempt || _disposed) {
      await link.disconnect();
      return;
    }
    _link = link;
    _lastHeard = DateTime.now();
    link.incomingMessages.listen(
      (m) {
        if (identical(link, _link)) _onMessage(m);
      },
      onDone: () {
        if (identical(link, _link)) _lost('Connection lost.');
      },
    );
    link.sendMessage(
      _token == null
          ? {'type': 'hello', 'pin': _pin}
          : {'type': 'hello', 'token': _token},
    );
    _ping?.cancel();
    _ping = Timer.periodic(pingEvery, (_) {
      if (status != ControllerStatus.connected) return;
      if (DateTime.now().difference(_lastHeard) > silenceLimit) {
        _lost('Phone 1 is not answering.');
      } else {
        _link?.sendMessage({'type': 'ping'});
      }
    });
  }

  /// Once approved we keep retrying; before that we stop and say why.
  void _lost(String why) {
    _ping?.cancel();
    final link = _link;
    _link = null;
    link?.disconnect();
    awaitingAck = false;
    note = why;
    if (_token == null) {
      status = ControllerStatus.disconnected;
    } else {
      status = ControllerStatus.reconnecting;
      _retry?.cancel();
      _retry = Timer(
        const Duration(seconds: 2),
        () => _open(ControllerStatus.reconnecting),
      );
    }
    notifyListeners();
  }

  void _onMessage(Map<String, dynamic> m) {
    _lastHeard = DateTime.now();
    switch (m['type']) {
      case 'pending':
        status = ControllerStatus.waitingApproval;
      case 'welcome':
        _token = m['token'] is String ? m['token'] as String : null;
        status = ControllerStatus.connected;
        note = 'Connected.';
      case 'rejected':
        _token = null;
        _lost('${m['reason']}');
        return;
      case 'state':
        players = colorsFrom(m['players']);
        controlled = colorsFrom(m['controlled']);
        allowChanges = m['allowChanges'] == true;
        if (m['pendingRequestId'] != request?.requestId) {
          request = null;
          awaitingAck = false;
        }
      case 'dice_request':
        final player = colorFromName(m['player']);
        final id = m['requestId'], turn = m['turnId'];
        if (player == null || id is! String || turn is! String) return;
        request = (
          requestId: id,
          dice: DiceRequest(turnId: turn, player: player),
        );
        awaitingAck = false;
        note = '';
      case 'ack':
        if (m['requestId'] != request?.requestId) return;
        awaitingAck = false;
        note = '${m['reason']}';
        if (m['accepted'] == true) request = null;
    }
    notifyListeners();
  }

  void setControlled(PlayerColor color, bool on) {
    if (status != ControllerStatus.connected || !allowChanges) return;
    controlled = {...controlled};
    on ? controlled.add(color) : controlled.remove(color);
    _link?.sendMessage({
      'type': 'set_controlled',
      'players': [for (final c in controlled) c.name],
    });
    notifyListeners();
  }

  void sendDice(int value) {
    final r = request;
    if (r == null || awaitingAck || status != ControllerStatus.connected) {
      return;
    }
    awaitingAck = true;
    note = 'Sent $value. Waiting for Phone 1...';
    _link?.sendMessage({
      'type': 'dice_response',
      'requestId': r.requestId,
      'turnId': r.dice.turnId,
      'player': r.dice.player.name,
      'result': value,
    });
    notifyListeners();
  }

  /// Simulates Wi-Fi dropping, keeping the approval token.
  @visibleForTesting
  Future<void> connectionDropForTest() async => _lost('Connection lost.');

  void disconnect() {
    _attempt++;
    _ping?.cancel();
    _retry?.cancel();
    final link = _link;
    _link = null;
    link?.disconnect();
    _token = null;
    request = null;
    awaitingAck = false;
    players = {};
    controlled = {};
    status = ControllerStatus.disconnected;
    note = '';
    notifyListeners();
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    disconnect();
    _disposed = true;
    super.dispose();
  }
}
