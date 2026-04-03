import '../../domain/entities/chat_entity.dart';

// Chat Message DTO - 채팅 메시지 API 응답 데이터 모델
class ChatMessageDto {
  final int? chatMessageId; // 채팅 메시지 ID
  final int? senderId; // 발신자 ID
  final int? recipientId; // 수신자 ID
  final String content; // 메시지 내용
  final String sentDateTime; // 전송 일시
  final String? senderProfileImage; // 발신자 프로필 이미지 URL
  final String? recipientProfileImage; // 수신자 프로필 이미지 URL

  const ChatMessageDto({
    this.chatMessageId,
    this.senderId,
    this.recipientId,
    required this.content,
    required this.sentDateTime,
    this.senderProfileImage,
    this.recipientProfileImage,
  });

  factory ChatMessageDto.fromJson(Map<String, dynamic> json) {
    return ChatMessageDto(
      chatMessageId: json['chatMessageId'] as int?,
      senderId: json['senderId'] as int?,
      recipientId: json['recipientId'] as int?,
      content: json['content'] as String,
      sentDateTime: json['sentDateTime'] as String,
      senderProfileImage: json['senderProfileImage'] as String?,
      recipientProfileImage: json['recipientProfileImage'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (chatMessageId != null) 'chatMessageId': chatMessageId,
      if (senderId != null) 'senderId': senderId,
      if (recipientId != null) 'recipientId': recipientId,
      'content': content,
      'sentDateTime': sentDateTime,
      if (senderProfileImage != null) 'senderProfileImage': senderProfileImage,
      if (recipientProfileImage != null) 'recipientProfileImage': recipientProfileImage,
    };
  }

  // DTO를 Entity로 변환
  ChatMessageEntity toEntity() {
    return ChatMessageEntity(
      chatMessageId: chatMessageId,
      senderId: senderId,
      recipientId: recipientId,
      content: content,
      sentDateTime: sentDateTime,
      senderProfileImage: senderProfileImage,
      recipientProfileImage: recipientProfileImage,
    );
  }
}

// Chat Member DTO - 채팅 회원 API 응답 데이터 모델
class ChatMemberDto {
  final bool read; // 읽음 여부
  final String memberId; // 회원 ID
  final int memberUserId; // 회원 사용자 ID
  final String memberName; // 회원 이름
  final String? profileImage; // 프로필 이미지 URL
  final String? latestMessage; // 최근 메시지 내용
  final String? receivedDate; // 수신 일시

  const ChatMemberDto({
    required this.read,
    required this.memberId,
    required this.memberUserId,
    required this.memberName,
    this.profileImage,
    this.latestMessage,
    this.receivedDate,
  });

  factory ChatMemberDto.fromJson(Map<String, dynamic> json) {
    return ChatMemberDto(
      read: json['read'] as bool,
      memberId: json['memberId'] as String,
      memberUserId: json['memberUserId'] as int,
      memberName: json['memberName'] as String,
      profileImage: json['profileImage'] as String?,
      latestMessage: json['latestMessage'] as String?,
      receivedDate: json['receivedDate'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'read': read,
      'memberId': memberId,
      'memberUserId': memberUserId,
      'memberName': memberName,
      if (profileImage != null) 'profileImage': profileImage,
      if (latestMessage != null) 'latestMessage': latestMessage,
      if (receivedDate != null) 'receivedDate': receivedDate,
    };
  }

  // DTO를 Entity로 변환
  ChatMemberEntity toEntity() {
    return ChatMemberEntity(
      read: read,
      memberId: memberId,
      memberUserId: memberUserId,
      memberName: memberName,
      profileImage: profileImage,
      latestMessage: latestMessage,
      receivedDate: receivedDate,
    );
  }
}




