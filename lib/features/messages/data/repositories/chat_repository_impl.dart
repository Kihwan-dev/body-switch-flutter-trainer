// lib/features/messages/data/repositories/chat_repository_impl.dart
import "package:body_switch_flutter_trainer/features/messages/data/dto/pagination_dto.dart";
import "package:body_switch_flutter_trainer/features/messages/domain/entities/chat_entity.dart";
import "package:body_switch_flutter_trainer/features/messages/domain/repositories/chat_repository.dart";

import "../datasources/chat_remote_data_source.dart";

class ChatRepositoryImpl implements ChatRepository {
  ChatRepositoryImpl(this._remote);

  final ChatRemoteDataSource _remote;

  @override
  Future<List<ChatMemberEntity>> fetchChatMembers() async {
    final dtos = await _remote.fetchChatMembers();
    return dtos.map((e) => e.toEntity()).toList();
  }

  @override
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
  }) async {
    final PaginationDto<List<dynamic>> raw = await _remote.fetchChatMessages(
      page: page,
      limit: limit,
      recipientId: recipientId,
    ) as dynamic;

    final messages = (raw.content ?? []).cast<dynamic>().map((e) => e.toEntity() as ChatMessageEntity).toList();

    return (
      totalElements: raw.totalElements,
      size: raw.size,
      number: raw.number,
      messages: messages,
    );
  }
}
