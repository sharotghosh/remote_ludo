import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'connection_transport.dart';

/// One JSON object per line over TCP.
class LocalWifiTransport implements ConnectionTransport {
  LocalWifiTransport(this._socket) {
    _socket.listen(
      _onData,
      onError: (Object _) => disconnect(),
      onDone: disconnect,
      cancelOnError: true,
    );
    // Write errors surface here and must not crash the app.
    _socket.done.catchError((Object _) => disconnect());
  }

  static const defaultPort = 47820;
  static const _maxLine = 4096;

  static Future<LocalWifiTransport> connect(String host, int port) async =>
      LocalWifiTransport(
        await Socket.connect(host, port, timeout: const Duration(seconds: 5)),
      );

  /// Addresses Phone 2 can type. Wi-Fi interfaces are listed first.
  static Future<List<String>> localAddresses() async {
    final found = await NetworkInterface.list(type: InternetAddressType.IPv4);
    int rank(NetworkInterface i) =>
        RegExp(r'^(wlan|ap|swlan)').hasMatch(i.name) ? 0 : 1;
    found.sort((a, b) => rank(a) - rank(b));
    return [
      for (final i in found)
        for (final a in i.addresses)
          if (!a.isLoopback) a.address,
    ];
  }

  final Socket _socket;
  final _messages = StreamController<Map<String, dynamic>>();
  final _buffer = <int>[];
  bool _closed = false;

  @override
  Stream<Map<String, dynamic>> get incomingMessages => _messages.stream;

  void _onData(Uint8List data) {
    for (final byte in data) {
      if (_closed) return;
      if (byte != 10) {
        _buffer.add(byte);
        if (_buffer.length > _maxLine) disconnect();
        continue;
      }
      try {
        final decoded = jsonDecode(utf8.decode(_buffer));
        if (decoded is Map<String, dynamic>) _messages.add(decoded);
      } on FormatException {
        disconnect();
      }
      _buffer.clear();
    }
  }

  @override
  void sendMessage(Map<String, dynamic> message) {
    if (!_closed) _socket.write('${jsonEncode(message)}\n');
  }

  @override
  Future<void> disconnect() async {
    if (_closed) return;
    _closed = true;
    _socket.destroy();
    unawaited(_messages.close());
  }
}
