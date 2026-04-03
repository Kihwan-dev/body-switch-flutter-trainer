import "../entities/chat_entity.dart";

abstract class ChatRepository {
  Future<List<ChatMemberEntity>> fetchChatMembers();

  Future<
      ({
        int totalElements,
        int size,
        int number,
        List<ChatMessageEntity> messages,
      })> fetchChatMessages({
    required int page,
    required int limit,
    required int recipientId,
  });
}
