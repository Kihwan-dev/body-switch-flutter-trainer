import "package:flutter_riverpod/flutter_riverpod.dart";

import "../services/chat_socket_service.dart";
import "chat_thread_notifier.dart";
import "chat_thread_state.dart";

final chatSocketServiceProvider = Provider<ChatSocketService>((ref) {
  return ChatSocketService();
});

final chatThreadProvider = NotifierProviderFamily<ChatThreadNotifier, ChatThreadState, int>(
  ChatThreadNotifier.new,
);
