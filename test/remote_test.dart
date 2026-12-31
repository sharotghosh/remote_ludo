import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:remote_ludo/connection/local_wifi_transport.dart';
import 'package:remote_ludo/models/dice_request.dart';
import 'package:remote_ludo/models/player.dart';
import 'package:remote_ludo/remote/controller_session.dart';
import 'package:remote_ludo/remote/host_session.dart';

const blue = PlayerColor.blue;
const green = PlayerColor.green;

/// Real sockets on this machine, so wait until the condition holds.
Future<void> until(bool Function() ready) async {
  for (var i = 0; i < 500 && !ready(); i++) {
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
  expect(ready(), isTrue);
}

Future<(HostSession, ControllerSession)> pair() async {
  final host = HostSession(players: PlayerColor.values);
  await host.start(port: 0);
  final phone = ControllerSession();
  await phone.connect('127.0.0.1', host.pin, port: host.port!);
  await until(() => host.approvalWaiting);
  host.approve();
  await until(() => phone.status == ControllerStatus.connected);
  return (host, phone);
}

void main() {
  test('controls only Blue and Green and delivers the chosen number', () async {
    final (host, phone) = await pair();
    await until(() => phone.players.length == 4);
    phone.setControlled(blue, true);
    await until(() => host.controls(blue));
    phone.setControlled(green, true);
    await until(() => host.controls(green));
    expect(host.controls(PlayerColor.red), isFalse);
    expect(host.controls(PlayerColor.yellow), isFalse);

    final result = host.roll(const DiceRequest(turnId: 't1', player: blue));
    await until(() => phone.request != null);
    phone.sendDice(6);
    expect(await result, 6);
    await until(() => phone.request == null);
    phone.disconnect();
    await host.close();
  });

  test('keeps the request through a disconnect and reconnect', () async {
    final (host, phone) = await pair();
    int? got;
    final result = host.roll(const DiceRequest(turnId: 't2', player: blue));
    unawaited(result.then((v) => got = v));
    await until(() => phone.request != null);
    final id = phone.request!.requestId;

    // Same token, new socket: what happens after a dropped connection.
    await phone.connectionDropForTest();
    await until(() => phone.status == ControllerStatus.reconnecting);
    expect(got, isNull);
    await until(() => phone.status == ControllerStatus.connected);
    await until(() => phone.request != null);
    expect(phone.request!.requestId, id);
    phone.sendDice(3);
    expect(await result, 3);
    phone.disconnect();
    await host.close();
  });

  test('refuses wrong PIN, bad, wrong-player and repeated answers', () async {
    final host = HostSession(players: PlayerColor.values);
    await host.start(port: 0);
    final bad = await LocalWifiTransport.connect('127.0.0.1', host.port!);
    final badReplies = <Map<String, dynamic>>[];
    bad.incomingMessages.listen(badReplies.add);
    bad.sendMessage({'type': 'hello', 'pin': 'nope'});
    await until(() => badReplies.isNotEmpty);
    expect(badReplies.first['type'], 'rejected');

    final raw = await LocalWifiTransport.connect('127.0.0.1', host.port!);
    final replies = <Map<String, dynamic>>[];
    raw.incomingMessages.listen(replies.add);
    // Before approval a response is ignored.
    raw.sendMessage({'type': 'hello', 'pin': host.pin});
    await until(() => host.approvalWaiting);
    host.approve();

    int? got;
    final result = host.roll(const DiceRequest(turnId: 't3', player: blue));
    unawaited(result.then((v) => got = v));
    await until(() => replies.any((m) => m['type'] == 'dice_request'));
    final id = replies.firstWhere(
      (m) => m['type'] == 'dice_request',
    )['requestId'];
    Map<String, dynamic> answer({
      Object? requestId,
      String turn = 't3',
      String player = 'blue',
      Object value = 4,
    }) => {
      'type': 'dice_response',
      'requestId': requestId ?? id,
      'turnId': turn,
      'player': player,
      'result': value,
    };
    Iterable<Map<String, dynamic>> acks() =>
        replies.where((m) => m['type'] == 'ack');

    for (final wrong in [
      answer(requestId: 'old'),
      answer(turn: 't2'),
      answer(player: 'red'),
      answer(value: 7),
      answer(value: 0),
      answer(value: '4'),
    ]) {
      raw.sendMessage(wrong);
    }
    await until(() => acks().length == 6);
    expect(acks().every((m) => m['accepted'] == false), isTrue);
    expect(got, isNull);

    raw.sendMessage(answer());
    raw.sendMessage(answer(value: 6));
    await until(() => acks().length == 8);
    expect(await result, 4);
    await raw.disconnect();
    await host.close();
  });
}
