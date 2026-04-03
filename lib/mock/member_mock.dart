import 'package:body_switch_flutter_trainer/features/members/domain/entities/member_entity.dart';

class MemberMockData {
  static final List<MemberEntity> members = [
    MemberEntity(
      memberId: "멤버 아이디",
      memberName: "조용민",
      profileImage: null,
      tickets: [
        MemberTicketEntity(
          courseTicketId: 1,
          courseTicketName: "티켓 이름",
        ),
      ],
    ),
    MemberEntity(
      memberId: "멤버 아이디",
      memberName: "박수진",
      profileImage: "",
      tickets: [
        MemberTicketEntity(
          courseTicketId: 1,
          courseTicketName: "티켓 이름",
        ),
      ],
    ),
    MemberEntity(
      memberId: "멤버 아이디",
      memberName: "엄윤호",
      profileImage: "https://picsum.photos/300/200",
      tickets: [
        MemberTicketEntity(
          courseTicketId: 1,
          courseTicketName: "티켓 이름",
        ),
      ],
    ),
  ];
}
