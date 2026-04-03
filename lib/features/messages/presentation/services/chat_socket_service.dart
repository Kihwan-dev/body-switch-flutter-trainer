import "dart:convert";
import "package:stomp_dart_client/stomp_dart_client.dart";

class ChatSocketService {
  StompClient? _client;

  void connect({
    required String token,
    required int userId,
    required void Function(Map<String, dynamic> json) onMessage,
  }) {
    disconnect();

    final client = StompClient(
      config: StompConfig(
        url: "ws://admin.bodyswitch.co.kr:8083/ws",
        stompConnectHeaders: {
          "Authorization": token,
        },
        webSocketConnectHeaders: {
          "Authorization": token,
        },
        onConnect: (StompFrame frame) {
          _client?.subscribe(
            destination: "/user/$userId/queue/messages",
            callback: (frame) {
              final body = frame.body;
              if (body == null || body.isEmpty) return;

              final decoded = jsonDecode(body);
              if (decoded is! Map<String, dynamic>) return;

              onMessage(decoded);
            },
          );
        },
        onWebSocketError: (dynamic e) {},
        onStompError: (StompFrame frame) {},
      ),
    );

    _client = client;
    client.activate();
  }

  void sendChat({
    required int senderId,
    required int recipientId,
    required String content,
  }) {
    final payload = jsonEncode({
      "senderId": "$senderId",
      "recipientId": "$recipientId",
      "content": content,
    });

    _client?.send(
      destination: "/app/chat",
      body: payload,
    );
  }

  void disconnect() {
    _client?.deactivate();
    _client = null;
  }
}
