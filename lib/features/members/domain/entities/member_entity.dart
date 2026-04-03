// Member Entity - 회원 기본 정보
class MemberEntity {
  final String? memberId;
  final int? reservationId;
  final String? memberName;
  final String? profileImage;
  final String? branchName;
  final String? reservationStatus;
  final int? courseTicketId;
  final String? courseTicketName;
  final List<MemberTicketEntity> tickets;

  const MemberEntity({
    this.memberId,
    this.reservationId,
    this.memberName,
    this.profileImage,
    this.branchName,
    this.reservationStatus,
    this.courseTicketId,
    this.courseTicketName,
    required this.tickets,
  });
}

// Member Ticket Entity - 회원 수강권 정보
class MemberTicketEntity {
  final int? courseTicketId;
  final String? courseTicketName;

  const MemberTicketEntity({
    this.courseTicketId,
    this.courseTicketName,
  });
}

// Member Detail Entity - 회원 상세 정보
class MemberDetailEntity {
  final String? profileImage;
  final String? memberId;
  final String? memberName;
  final String? branchName;
  final String? memo;
  final String? phoneNumber;
  final String? birthDate;
  final String? gender;
  final String? registeredDate;
  final List<ActiveTicketEntity>? activeTickets;

  const MemberDetailEntity({
    this.profileImage,
    this.memberId,
    this.memberName,
    this.branchName,
    this.memo,
    this.phoneNumber,
    this.birthDate,
    this.gender,
    this.registeredDate,
    this.activeTickets,
  });
}

// Active Ticket Entity - 활성 수강권 정보
class ActiveTicketEntity {
  final int? memberCourseTicketId;
  final int? courseTicketId;
  final String? classType;
  final String? branchName;
  final String? ticketName;
  final String? issueDate;
  final String? expireDate;
  final int? usedCount;
  final int? usageCount;
  final String? status;
  
  // 회원 사용 정보
  final String? dailyUsageLimit;
  final String? weeklyUsageLimit;
  final String? stopCount;
  final String? stopPeriod;
  final String? cancelCount;
  final String? reservationCount;
  
  // 수강권 제한 정보
  final String? ticketDailyUsageLimit;
  final String? ticketWeeklyUsageLimit;
  final String? ticketStopCount;
  final String? ticketStopPeriod;
  final String? ticketCancelCount;
  final String? ticketReservationCount;
  
  // 예약 통계
  final int? reservedCount;
  final int? attendedCount;
  final int? absentCount;

  const ActiveTicketEntity({
    this.memberCourseTicketId,
    this.courseTicketId,
    this.classType,
    this.branchName,
    this.ticketName,
    this.issueDate,
    this.expireDate,
    this.usedCount,
    this.usageCount,
    this.status,
    this.dailyUsageLimit,
    this.weeklyUsageLimit,
    this.stopCount,
    this.stopPeriod,
    this.cancelCount,
    this.reservationCount,
    this.ticketDailyUsageLimit,
    this.ticketWeeklyUsageLimit,
    this.ticketStopCount,
    this.ticketStopPeriod,
    this.ticketCancelCount,
    this.ticketReservationCount,
    this.reservedCount,
    this.attendedCount,
    this.absentCount,
  });
}




