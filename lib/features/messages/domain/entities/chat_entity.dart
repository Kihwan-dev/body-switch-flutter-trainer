// Chat Message Entity - 채팅 메시지 정보
class ChatMessageEntity {
  final int? chatMessageId;
  final int? senderId;
  final int? recipientId;
  final String content;
  final String sentDateTime;
  final String? senderProfileImage;
  final String? recipientProfileImage;

  const ChatMessageEntity({
    this.chatMessageId,
    this.senderId,
    this.recipientId,
    required this.content,
    required this.sentDateTime,
    this.senderProfileImage,
    this.recipientProfileImage,
  });
}

// Chat Member Entity - 채팅 회원 정보
class ChatMemberEntity {
  final bool read;
  final String memberId;
  final int memberUserId;
  final String memberName;
  final String? profileImage;
  final String? latestMessage;
  final String? receivedDate;

  const ChatMemberEntity({
    required this.read,
    required this.memberId,
    required this.memberUserId,
    required this.memberName,
    this.profileImage,
    this.latestMessage,
    this.receivedDate,
  });
}




