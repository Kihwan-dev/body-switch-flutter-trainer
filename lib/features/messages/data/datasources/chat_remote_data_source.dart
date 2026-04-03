import "../dto/chat_dto.dart";
import "../dto/pagination_dto.dart";

abstract class ChatRemoteDataSource {
  Future<List<ChatMemberDto>> fetchChatMembers();
  Future<PaginationDto<List<ChatMessageDto>>> fetchChatMessages({
    required int page,
    required int limit,
    required int recipientId,
    String? sortOrder,
    String? sortType,
  });
}
