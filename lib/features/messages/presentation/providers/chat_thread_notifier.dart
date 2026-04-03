import "package:body_switch_flutter_trainer/features/messages/presentation/providers/chat_thread_provider.dart";
import "package:flutter/foundation.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:intl/intl.dart";

import "../../../auth/presentation/providers/auth_session_provider.dart";
import "../../../auth/presentation/providers/auth_session_state.dart";
import "../../di/messages_providers.dart";
import "../../domain/entities/chat_entity.dart";
import "../services/chat_socket_service.dart";
import "chat_thread_state.dart";

class ChatThreadNotifier extends FamilyNotifier<ChatThreadState, int> {
  late final ChatSocketService _socket;

  int get recipientId => arg;

  static const bool _useMock = kDebugMode;

  @override
  ChatThreadState build(int arg) {
    _socket = ref.read(chatSocketServiceProvider);

    ref.onDispose(() {
      _socket.disconnect();
    });

    state = ChatThreadState.initial();
    _init();
    return state;
  }

  Future<void> _init() async {
    await fetchInitial();

    final sessionState = ref.read(authSessionProvider);
    if (sessionState is AuthAuthenticated) {
      final token = sessionState.session.token;
      final userId = sessionState.session.userId;

      _socket.connect(
        token: token,
        userId: userId,
        onMessage: (json) {
          final msg = ChatMessageEntity(
            chatMessageId: (json["chatMessageId"] as num?)?.toInt(),
            senderId: (json["senderId"] as num?)?.toInt(),
            recipientId: (json["recipientId"] as num?)?.toInt(),
            content: (json["content"] as String?) ?? "",
            sentDateTime: (json["sentDateTime"] as String?) ?? "",
            senderProfileImage: json["senderProfileImage"] as String?,
            recipientProfileImage: json["recipientProfileImage"] as String?,
          );

          if (msg.senderId == recipientId) {
            state = state.copyWith(messages: [...state.messages, msg]);
          }
        },
      );
    }
  }

  Future<void> fetchInitial() async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    final sessionState = ref.read(authSessionProvider);
    final myUserId = (sessionState is AuthAuthenticated) ? sessionState.session.userId : 0;

    if (_useMock) {
      final msgs = _mockMessages(recipientId: recipientId, myUserId: myUserId);
      state = state.copyWith(
        isLoading: false,
        page: 1,
        size: 15,
        number: 1,
        totalElements: 60,
        messages: msgs,
      );
      return;
    }

    try {
      final repo = ref.read(chatRepositoryProvider);
      final res = await repo.fetchChatMessages(
        page: 1,
        limit: 15,
        recipientId: recipientId,
      );

      final normalized = res.messages.reversed.toList();

      state = state.copyWith(
        isLoading: false,
        page: 1,
        size: res.size,
        number: res.number,
        totalElements: res.totalElements,
        messages: normalized,
      );
    } catch (_) {
      state = state.copyWith(isLoading: false, errorMessage: "불러오기에 실패했습니다.");
    }
  }

  Future<void> fetchMore() async {
    if (!state.hasMore) return;

    if (_useMock) {
      final older = List.generate(10, (i) {
        final idx = (state.page * 10) + i + 1;
        return ChatMessageEntity(
          senderId: (idx % 2 == 0) ? recipientId : 0,
          recipientId: (idx % 2 == 0) ? 0 : recipientId,
          content: "과거 메세지 $idx",
          sentDateTime: "2026-01-26 22:${(i % 60).toString().padLeft(2, "0")}",
        );
      }).reversed.toList();

      state = state.copyWith(
        page: state.page + 1,
        size: 15,
        number: state.number + 1,
        totalElements: 60,
        messages: [...older, ...state.messages],
      );
      return;
    }

    final nextPage = state.page + 1;
    try {
      final repo = ref.read(chatRepositoryProvider);
      final res = await repo.fetchChatMessages(
        page: nextPage,
        limit: 15,
        recipientId: recipientId,
      );

      final older = res.messages.reversed.toList();

      state = state.copyWith(
        page: nextPage,
        size: res.size,
        number: res.number,
        totalElements: res.totalElements,
        messages: [...older, ...state.messages],
      );
    } catch (_) {}
  }

  Future<void> send(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    final sessionState = ref.read(authSessionProvider);
    if (sessionState is! AuthAuthenticated) return;

    final userId = sessionState.session.userId;

    final now = DateFormat("yyyy-MM-dd HH:mm").format(DateTime.now());
    final optimistic = ChatMessageEntity(
      senderId: userId,
      recipientId: recipientId,
      content: trimmed,
      sentDateTime: now,
    );

    state = state.copyWith(messages: [...state.messages, optimistic]);

    _socket.sendChat(
      senderId: userId,
      recipientId: recipientId,
      content: trimmed,
    );
  }

  List<ChatMessageEntity> _mockMessages({
    required int recipientId,
    required int myUserId,
  }) {
    return [
      ChatMessageEntity(
        senderId: recipientId,
        recipientId: myUserId,
        content: "안녕하세요! 오늘 예약 관련해서 문의드려요.",
        sentDateTime: "2026-01-27 09:10",
      ),
      ChatMessageEntity(
        senderId: myUserId,
        recipientId: recipientId,
        content: "네 가능합니다. 원하시는 시간대가 있으실까요?",
        sentDateTime: "2026-01-27 09:11",
      ),
      ChatMessageEntity(
        senderId: recipientId,
        recipientId: myUserId,
        content: "오후 7시쯤 가능할까요? 가능한지 확인 부탁드려요.",
        sentDateTime: "2026-01-27 09:12",
      ),
      ChatMessageEntity(
        senderId: myUserId,
        recipientId: recipientId,
        content: "확인해볼게요. 잠시만요.",
        sentDateTime: "2026-01-27 09:13",
      ),
    ];
  }
}
