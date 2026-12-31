import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../connection/connection_transport.dart';
import '../connection/local_wifi_transport.dart';
import '../game/dice_logic.dart';
import '../models/dice_request.dart';
import '../models/player.dart';
import 'protocol.dart';

class _Pending {
  _Pending(this.requestId, this.request);

  final String requestId;
  final DiceRequest request;
  final result = Completer<int>();
}

/// Phone 1. Accepts one approved controller and waits for its dice numbers.
class HostSession extends ChangeNotifier implements DiceSource {
  HostSession({
    required Iterable<PlayerColor> players,
    this.silenceLimit = const Duration(seconds: 10),
    Random? random,
  }) : players = Set.of(players),
       _random = random ?? Random.secure() {
    pin = _digits(6);
  }

  final Set<PlayerColor> players;
  final Duration silenceLimit;
  final Random _random;

  late String pin;
  ServerSocket? _server;
  ConnectionTransport? _link;
  ConnectionTransport? _waiting;
  String? _token;
  _Pending? _pending;
  final _answered = <String>{};
  Set<PlayerColor> _controlled = {};
  Timer? _silence;
  DateTime _lastHeard = DateTime.now();
  bool _allowChanges = true;
  int _wrongPins = 0;
  int _requests = 0;
  bool _closed = false;

  bool get hosting => _server != null;
  int? get port => _server?.port;
  bool get connected => _link != null;
  bool get approvalWaiting => _waiting != null;
  bool get allowChanges => _allowChanges;
  Set<PlayerColor> get controlled => Set.unmodifiable(_controlled);

  /// The colour whose dice we are waiting for, if any.
  PlayerColor? get waitingFor => _pending?.request.player;

  bool controls(PlayerColor color) => _controlled.contains(color);

  Future<void> start({int port = LocalWifiTransport.defaultPort}) async {
    if (_server != null || _closed) return;
    final server = await ServerSocket.bind(InternetAddress.anyIPv4, port);
    if (_closed || _server != null) {
      await server.close();
      return;
    }
    _server = server;
    server.listen((s) => _accept(LocalWifiTransport(s)));
    _silence = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_link != null &&
          DateTime.now().difference(_lastHeard) > silenceLimit) {
        _dropLink();
      }
    });
    notifyListeners();
  }

  void approve() {
    final link = _waiting;
    if (link == null) return;
    _waiting = null;
    _token = _digits(24);
    _adopt(link);
  }

  void reject() {
    final link = _waiting;
    _waiting = null;
    link?.sendMessage({'type': 'rejected', 'reason': 'The host said no.'});
    link?.disconnect();
    notifyListeners();
  }

  set allowChanges(bool value) {
    _allowChanges = value;
    _sendState();
    notifyListeners();
  }

  /// The host takes control back: every colour returns to normal dice.
  void releaseControl() {
    _controlled = {};
    cancelPending();
    _sendState();
    notifyListeners();
  }

  /// Drops the open request, for example when the game restarts.
  void cancelPending() {
    final pending = _pending;
    if (pending == null) return;
    _pending = null;
    pending.result.completeError(StateError('Request cancelled'));
    _sendState();
    notifyListeners();
  }

  @override
  Future<int> roll(DiceRequest request) {
    cancelPending();
    final pending = _Pending('${request.turnId}-r${++_requests}', request);
    _pending = pending;
    _sendRequest();
    notifyListeners();
    return pending.result.future;
  }

  void _accept(ConnectionTransport link) {
    var greeted = false;
    final greeting = Timer(const Duration(seconds: 5), () {
      if (!greeted) link.disconnect();
    });
    link.incomingMessages.listen(
      (m) {
        if (identical(link, _link)) {
          _onMessage(m);
        } else if (!greeted && m['type'] == 'hello') {
          greeted = true;
          greeting.cancel();
          _onHello(link, m);
        }
      },
      onDone: () {
        greeting.cancel();
        if (identical(link, _link)) _dropLink();
        if (identical(link, _waiting)) {
          _waiting = null;
          notifyListeners();
        }
      },
    );
  }

  void _onHello(ConnectionTransport link, Map<String, dynamic> m) {
    // A controller approved earlier reconnects with its secret token.
    if (_token != null && m['token'] == _token) {
      _adopt(link);
      return;
    }
    if (_link != null || _waiting != null) {
      link.sendMessage({
        'type': 'rejected',
        'reason': 'Another controller is already using this game.',
      });
      link.disconnect();
      return;
    }
    if (m['pin'] != pin) {
      link.sendMessage({'type': 'rejected', 'reason': 'Wrong PIN.'});
      link.disconnect();
      // Stop guessing: a new PIN after five wrong tries.
      if (++_wrongPins >= 5) {
        _wrongPins = 0;
        pin = _digits(6);
        notifyListeners();
      }
      return;
    }
    _waiting = link;
    link.sendMessage({'type': 'pending'});
    notifyListeners();
  }

  void _adopt(ConnectionTransport link) {
    final old = _link;
    _link = link;
    _lastHeard = DateTime.now();
    old?.disconnect();
    link.sendMessage({'type': 'welcome', 'token': _token});
    _sendState();
    _sendRequest();
    notifyListeners();
  }

  void _onMessage(Map<String, dynamic> m) {
    _lastHeard = DateTime.now();
    switch (m['type']) {
      case 'ping':
        _link?.sendMessage({'type': 'pong'});
      case 'set_controlled':
        if (_allowChanges) {
          _controlled = colorsFrom(m['players']).intersection(players);
          notifyListeners();
        }
        // Always reply, so Phone 2 shows what is really in force.
        _sendState();
      case 'dice_response':
        _onResponse(m);
    }
  }

  void _onResponse(Map<String, dynamic> m) {
    final id = m['requestId'];
    void ack(bool accepted, String reason) => _link?.sendMessage({
      'type': 'ack',
      'requestId': id,
      'accepted': accepted,
      'reason': reason,
    });
    // A resend of an accepted answer changes nothing.
    if (_answered.contains(id)) return ack(true, 'Already received.');
    final pending = _pending;
    if (pending == null || id != pending.requestId) {
      return ack(false, 'That request has expired.');
    }
    if (m['turnId'] != pending.request.turnId) {
      return ack(false, 'Wrong turn.');
    }
    if (m['player'] != pending.request.player.name) {
      return ack(false, 'Wrong player.');
    }
    final value = m['result'];
    if (value is! int || value < 1 || value > 6) {
      return ack(false, 'Dice must be 1 to 6.');
    }
    _pending = null;
    _answered.add(pending.requestId);
    pending.result.complete(value);
    ack(true, 'Dice accepted.');
    notifyListeners();
  }

  void _sendState() => _link?.sendMessage({
    'type': 'state',
    'players': [for (final p in players) p.name],
    'controlled': [for (final p in _controlled) p.name],
    'allowChanges': _allowChanges,
    'pendingRequestId': _pending?.requestId,
  });

  void _sendRequest() {
    final pending = _pending;
    if (pending == null) return;
    _link?.sendMessage({
      'type': 'dice_request',
      'requestId': pending.requestId,
      'turnId': pending.request.turnId,
      'player': pending.request.player.name,
    });
  }

  void _dropLink() {
    final link = _link;
    _link = null;
    link?.disconnect();
    notifyListeners();
  }

  String _digits(int n) =>
      [for (var i = 0; i < n; i++) _random.nextInt(10)].join();

  /// Stops hosting. Safe to call more than once.
  Future<void> close() async {
    if (_closed) return;
    cancelPending();
    _closed = true;
    _silence?.cancel();
    await _waiting?.disconnect();
    await _link?.disconnect();
    _link = null;
    _waiting = null;
    await _server?.close();
    _server = null;
  }

  @override
  void notifyListeners() {
    if (!_closed) super.notifyListeners();
  }

  @override
  void dispose() {
    close();
    super.dispose();
  }
}
