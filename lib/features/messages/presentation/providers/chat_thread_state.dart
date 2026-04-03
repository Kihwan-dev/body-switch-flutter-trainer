import "../../domain/entities/chat_entity.dart";

class ChatThreadState {
  final bool isLoading;
  final bool isSending;
  final String? errorMessage;

  final int page;
  final int size;
  final int number;
  final int totalElements;

  final List<ChatMessageEntity> messages;

  const ChatThreadState({
    required this.isLoading,
    required this.isSending,
    required this.errorMessage,
    required this.page,
    required this.size,
    required this.number,
    required this.totalElements,
    required this.messages,
  });

  factory ChatThreadState.initial() {
    return const ChatThreadState(
      isLoading: true,
      isSending: false,
      errorMessage: null,
      page: 1,
      size: 0,
      number: 0,
      totalElements: 0,
      messages: [],
    );
  }

  bool get hasMore => (number * size) < totalElements;

  ChatThreadState copyWith({
    bool? isLoading,
    bool? isSending,
    String? errorMessage,
    int? page,
    int? size,
    int? number,
    int? totalElements,
    List<ChatMessageEntity>? messages,
  }) {
    return ChatThreadState(
      isLoading: isLoading ?? this.isLoading,
      isSending: isSending ?? this.isSending,
      errorMessage: errorMessage,
      page: page ?? this.page,
      size: size ?? this.size,
      number: number ?? this.number,
      totalElements: totalElements ?? this.totalElements,
      messages: messages ?? this.messages,
    );
  }
}
