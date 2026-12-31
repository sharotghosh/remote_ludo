/// One live two-way link to the other phone, carrying JSON messages.
/// Wi-Fi is implemented now; other transports implement the same class.
abstract class ConnectionTransport {
  /// Closes (stream "done") when the link drops.
  Stream<Map<String, dynamic>> get incomingMessages;
  void sendMessage(Map<String, dynamic> message);
  Future<void> disconnect();
}
