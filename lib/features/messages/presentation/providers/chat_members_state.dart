import "../../domain/entities/chat_entity.dart";

class ChatMembersState {
  final bool isLoading;
  final String? errorMessage;
  final List<ChatMemberEntity> members;

  const ChatMembersState({
    required this.isLoading,
    required this.errorMessage,
    required this.members,
  });

  factory ChatMembersState.initial() {
    return const ChatMembersState(
      isLoading: true,
      errorMessage: null,
      members: [],
    );
  }

  ChatMembersState copyWith({
    bool? isLoading,
    String? errorMessage,
    List<ChatMemberEntity>? members,
  }) {
    return ChatMembersState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      members: members ?? this.members,
    );
  }
}
