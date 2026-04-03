import '../../domain/entities/member_entity.dart';

// Member DTO - 회원 기본 정보 API 응답 데이터 모델
class MemberDto {
  final String? memberId; // 회원 ID
  final int? reservationId; // 예약 ID
  final String? memberName; // 회원 이름
  final String? profileImage; // 프로필 이미지 URL
  final String? branchName; // 지점 이름
  final String? reservationStatus; // 예약 상태
  final int? courseTicketId; // 수강권 ID
  final String? courseTicketName; // 수강권 이름
  final List<MemberTicketDto> tickets; // 회원 수강권 목록

  const MemberDto({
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

  factory MemberDto.fromJson(Map<String, dynamic> json) {
    return MemberDto(
      memberId: json['memberId'] as String?,
      reservationId: json['reservationId'] as int?,
      memberName: json['memberName'] as String?,
      profileImage: json['profileImage'] as String?,
      branchName: json['branchName'] as String?,
      reservationStatus: json['reservationStatus'] as String?,
      courseTicketId: json['courseTicketId'] as int?,
      courseTicketName: json['courseTicketName'] as String?,
      tickets: json['tickets'] != null
          ? (json['tickets'] as List)
              .map((e) => MemberTicketDto.fromJson(e as Map<String, dynamic>))
              .toList()
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (memberId != null) 'memberId': memberId,
      if (reservationId != null) 'reservationId': reservationId,
      if (memberName != null) 'memberName': memberName,
      if (profileImage != null) 'profileImage': profileImage,
      if (branchName != null) 'branchName': branchName,
      if (reservationStatus != null) 'reservationStatus': reservationStatus,
      if (courseTicketId != null) 'courseTicketId': courseTicketId,
      if (courseTicketName != null) 'courseTicketName': courseTicketName,
      'tickets': tickets.map((e) => e.toJson()).toList(),
    };
  }

  // DTO를 Entity로 변환
  MemberEntity toEntity() {
    return MemberEntity(
      memberId: memberId,
      reservationId: reservationId,
      memberName: memberName,
      profileImage: profileImage,
      branchName: branchName,
      reservationStatus: reservationStatus,
      courseTicketId: courseTicketId,
      courseTicketName: courseTicketName,
      tickets: tickets.map((e) => e.toEntity()).toList(),
    );
  }
}

// Member Ticket DTO - 회원 수강권 정보
class MemberTicketDto {
  final int? courseTicketId; // 수강권 ID
  final String? courseTicketName; // 수강권 이름

  const MemberTicketDto({
    this.courseTicketId,
    this.courseTicketName,
  });

  factory MemberTicketDto.fromJson(Map<String, dynamic> json) {
    return MemberTicketDto(
      courseTicketId: json['courseTicketId'] as int?,
      courseTicketName: json['courseTicketName'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (courseTicketId != null) 'courseTicketId': courseTicketId,
      if (courseTicketName != null) 'courseTicketName': courseTicketName,
    };
  }

  // DTO를 Entity로 변환
  MemberTicketEntity toEntity() {
    return MemberTicketEntity(
      courseTicketId: courseTicketId,
      courseTicketName: courseTicketName,
    );
  }
}

// Member Detail DTO - 회원 상세 정보 API 응답 데이터 모델
class MemberDetailDto {
  final String? profileImage; // 프로필 이미지 URL
  final String? memberId; // 회원 ID
  final String? memberName; // 회원 이름
  final String? branchName; // 지점 이름
  final String? memo; // 메모
  final String? phoneNumber; // 전화번호
  final String? birthDate; // 생년월일
  final String? gender; // 성별
  final String? registeredDate; // 등록일
  final List<ActiveTicketDto>? activeTickets; // 활성 수강권 목록

  const MemberDetailDto({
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

  factory MemberDetailDto.fromJson(Map<String, dynamic> json) {
    return MemberDetailDto(
      profileImage: json['profileImage'] as String?,
      memberId: json['memberId'] as String?,
      memberName: json['memberName'] as String?,
      branchName: json['branchName'] as String?,
      memo: json['memo'] as String?,
      phoneNumber: json['phoneNumber'] as String?,
      birthDate: json['birthDate'] as String?,
      gender: json['gender'] as String?,
      registeredDate: json['registeredDate'] as String?,
      activeTickets: json['activeTickets'] != null
          ? (json['activeTickets'] as List)
              .map((e) => ActiveTicketDto.fromJson(e as Map<String, dynamic>))
              .toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (profileImage != null) 'profileImage': profileImage,
      if (memberId != null) 'memberId': memberId,
      if (memberName != null) 'memberName': memberName,
      if (branchName != null) 'branchName': branchName,
      if (memo != null) 'memo': memo,
      if (phoneNumber != null) 'phoneNumber': phoneNumber,
      if (birthDate != null) 'birthDate': birthDate,
      if (gender != null) 'gender': gender,
      if (registeredDate != null) 'registeredDate': registeredDate,
      if (activeTickets != null)
        'activeTickets': activeTickets!.map((e) => e.toJson()).toList(),
    };
  }

  // DTO를 Entity로 변환
  MemberDetailEntity toEntity() {
    return MemberDetailEntity(
      profileImage: profileImage,
      memberId: memberId,
      memberName: memberName,
      branchName: branchName,
      memo: memo,
      phoneNumber: phoneNumber,
      birthDate: birthDate,
      gender: gender,
      registeredDate: registeredDate,
      activeTickets: activeTickets?.map((e) => e.toEntity()).toList(),
    );
  }
}

// Active Ticket DTO - 활성 수강권 정보
class ActiveTicketDto {
  final int? memberCourseTicketId; // 회원 수강권 ID
  final int? courseTicketId; // 수강권 ID
  final String? classType; // 수업 유형
  final String? branchName; // 지점 이름
  final String? ticketName; // 수강권 이름
  final String? issueDate; // 발급일
  final String? expireDate; // 만료일
  final int? usedCount; // 사용 횟수
  final int? usageCount; // 총 사용 가능 횟수
  final String? status; // 상태

  // 회원 사용 정보
  final String? dailyUsageLimit; // 일일 사용 제한 (NULL이면 "무제한")
  final String? weeklyUsageLimit; // 주간 사용 제한 (NULL이면 "무제한")
  final String? stopCount; // 정지 횟수 (NULL이면 "무제한")
  final String? stopPeriod; // 정지 일수 (NULL이면 "무제한")
  final String? cancelCount; // 취소 횟수 (NULL이면 "무제한")
  final String? reservationCount; // 예약 횟수 (NULL이면 "무제한")

  // 수강권 제한 정보
  final String? ticketDailyUsageLimit; // 수강권 일일 사용 제한
  final String? ticketWeeklyUsageLimit; // 수강권 주간 사용 제한
  final String? ticketStopCount; // 수강권 정지 횟수
  final String? ticketStopPeriod; // 수강권 정지 일수
  final String? ticketCancelCount; // 수강권 취소 횟수
  final String? ticketReservationCount; // 수강권 예약 횟수

  // 예약 통계
  final int? reservedCount; // 예약 횟수
  final int? attendedCount; // 출석 횟수
  final int? absentCount; // 결석 횟수

  const ActiveTicketDto({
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

  factory ActiveTicketDto.fromJson(Map<String, dynamic> json) {
    return ActiveTicketDto(
      memberCourseTicketId: json['memberCourseTicketId'] as int?,
      courseTicketId: json['courseTicketId'] as int?,
      classType: json['classType'] as String?,
      branchName: json['branchName'] as String?,
      ticketName: json['ticketName'] as String?,
      issueDate: json['issueDate'] as String?,
      expireDate: json['expireDate'] as String?,
      usedCount: json['usedCount'] as int?,
      usageCount: json['usageCount'] as int?,
      status: json['status'] as String?,
      dailyUsageLimit: json['dailyUsageLimit'] as String?,
      weeklyUsageLimit: json['weeklyUsageLimit'] as String?,
      stopCount: json['stopCount'] as String?,
      stopPeriod: json['stopPeriod'] as String?,
      cancelCount: json['cancelCount'] as String?,
      reservationCount: json['reservationCount'] as String?,
      ticketDailyUsageLimit: json['ticketDailyUsageLimit'] as String?,
      ticketWeeklyUsageLimit: json['ticketWeeklyUsageLimit'] as String?,
      ticketStopCount: json['ticketStopCount'] as String?,
      ticketStopPeriod: json['ticketStopPeriod'] as String?,
      ticketCancelCount: json['ticketCancelCount'] as String?,
      ticketReservationCount: json['ticketReservationCount'] as String?,
      reservedCount: json['reservedCount'] as int?,
      attendedCount: json['attendedCount'] as int?,
      absentCount: json['absentCount'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (memberCourseTicketId != null) 'memberCourseTicketId': memberCourseTicketId,
      if (courseTicketId != null) 'courseTicketId': courseTicketId,
      if (classType != null) 'classType': classType,
      if (branchName != null) 'branchName': branchName,
      if (ticketName != null) 'ticketName': ticketName,
      if (issueDate != null) 'issueDate': issueDate,
      if (expireDate != null) 'expireDate': expireDate,
      if (usedCount != null) 'usedCount': usedCount,
      if (usageCount != null) 'usageCount': usageCount,
      if (status != null) 'status': status,
      if (dailyUsageLimit != null) 'dailyUsageLimit': dailyUsageLimit,
      if (weeklyUsageLimit != null) 'weeklyUsageLimit': weeklyUsageLimit,
      if (stopCount != null) 'stopCount': stopCount,
      if (stopPeriod != null) 'stopPeriod': stopPeriod,
      if (cancelCount != null) 'cancelCount': cancelCount,
      if (reservationCount != null) 'reservationCount': reservationCount,
      if (ticketDailyUsageLimit != null) 'ticketDailyUsageLimit': ticketDailyUsageLimit,
      if (ticketWeeklyUsageLimit != null) 'ticketWeeklyUsageLimit': ticketWeeklyUsageLimit,
      if (ticketStopCount != null) 'ticketStopCount': ticketStopCount,
      if (ticketStopPeriod != null) 'ticketStopPeriod': ticketStopPeriod,
      if (ticketCancelCount != null) 'ticketCancelCount': ticketCancelCount,
      if (ticketReservationCount != null) 'ticketReservationCount': ticketReservationCount,
      if (reservedCount != null) 'reservedCount': reservedCount,
      if (attendedCount != null) 'attendedCount': attendedCount,
      if (absentCount != null) 'absentCount': absentCount,
    };
  }

  // DTO를 Entity로 변환
  ActiveTicketEntity toEntity() {
    return ActiveTicketEntity(
      memberCourseTicketId: memberCourseTicketId,
      courseTicketId: courseTicketId,
      classType: classType,
      branchName: branchName,
      ticketName: ticketName,
      issueDate: issueDate,
      expireDate: expireDate,
      usedCount: usedCount,
      usageCount: usageCount,
      status: status,
      dailyUsageLimit: dailyUsageLimit,
      weeklyUsageLimit: weeklyUsageLimit,
      stopCount: stopCount,
      stopPeriod: stopPeriod,
      cancelCount: cancelCount,
      reservationCount: reservationCount,
      ticketDailyUsageLimit: ticketDailyUsageLimit,
      ticketWeeklyUsageLimit: ticketWeeklyUsageLimit,
      ticketStopCount: ticketStopCount,
      ticketStopPeriod: ticketStopPeriod,
      ticketCancelCount: ticketCancelCount,
      ticketReservationCount: ticketReservationCount,
      reservedCount: reservedCount,
      attendedCount: attendedCount,
      absentCount: absentCount,
    );
  }
}




