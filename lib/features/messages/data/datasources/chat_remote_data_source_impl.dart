// lib/features/messages/data/datasources/chat_remote_data_source_impl.dart
import "package:body_switch_flutter_trainer/features/messages/data/datasources/chat_remote_data_source.dart";
import "package:body_switch_flutter_trainer/features/messages/data/dto/chat_dto.dart";
import "package:body_switch_flutter_trainer/features/messages/data/dto/pagination_dto.dart";
import "package:dio/dio.dart";

class ChatRemoteDataSourceImpl implements ChatRemoteDataSource {
  ChatRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  static const String _base = "https://chat.bodyswitch.co.kr/chat/api/v1/chat";

  @override
  Future<List<ChatMemberDto>> fetchChatMembers() async {
    final res = await _dio.get("$_base/members");
    final raw = (res.data as List).cast<Map<String, dynamic>>();
    return raw.map(ChatMemberDto.fromJson).toList();
  }

  @override
  Future<PaginationDto<List<ChatMessageDto>>> fetchChatMessages({
    required int page,
    required int limit,
    required int recipientId,
    String? sortOrder,
    String? sortType,
  }) async {
    final res = await _dio.get(
      "$_base/messages",
      queryParameters: {
        "page": page,
        "limit": limit,
        "sortOrder": sortOrder,
        "sortType": sortType,
        "recipientId": recipientId,
      },
    );

    return PaginationDto.fromJson(
      res.data as Map<String, dynamic>,
      (content) {
        final list = (content as List).cast<Map<String, dynamic>>();
        return list.map(ChatMessageDto.fromJson).toList();
      },
    );
  }
}
