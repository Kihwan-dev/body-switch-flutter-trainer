import '../../domain/entities/lesson_calendar_entity.dart';

// Lesson Calendar DTO - API 응답 데이터 모델
class LessonCalendarDto {
  final String? classDate; // 수업 날짜 (YYYY-MM-DD)
  final List<ClassTimeInfoDto>? classTimeInfoList; // 해당 날짜의 수업 목록

  const LessonCalendarDto({
    this.classDate,
    this.classTimeInfoList,
  });

  factory LessonCalendarDto.fromJson(Map<String, dynamic> json) {
    return LessonCalendarDto(
      classDate: json['classDate'] as String?,
      classTimeInfoList: json['classTimeInfoList'] != null
          ? (json['classTimeInfoList'] as List)
              .map((e) => ClassTimeInfoDto.fromJson(e as Map<String, dynamic>))
              .toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (classDate != null) 'classDate': classDate,
      if (classTimeInfoList != null)
        'classTimeInfoList': classTimeInfoList!.map((e) => e.toJson()).toList(),
    };
  }

  // DTO를 Entity로 변환
  LessonCalendarEntity toEntity() {
    return LessonCalendarEntity(
      classDate: classDate,
      classTimeInfoList: classTimeInfoList?.map((e) => e.toEntity()).toList(),
    );
  }
}

// Class Time Info DTO
class ClassTimeInfoDto {
  final int? id; // 수업 시간 ID
  final String? className; // 수업 이름
  final String? exerciseRoomName; // 강의실 이름
  final String? memberName; // 회원 이름
  final String? classType; // 수업 유형 (개인/그룹)
  final String? branchName; // 지점 이름
  final int? duration; // 수업 시간 (분)
  final String? classDate; // 수업 날짜
  final String? startTime; // 시작 시간
  final String? endTime; // 종료 시간
  final int? currentMemberCount; // 현재 예약 인원
  final int? maxMemberCount; // 최대 수용 인원

  const ClassTimeInfoDto({
    this.id,
    this.className,
    this.exerciseRoomName,
    this.memberName,
    this.classType,
    this.branchName,
    this.duration,
    this.classDate,
    this.startTime,
    this.endTime,
    this.currentMemberCount,
    this.maxMemberCount,
  });

  factory ClassTimeInfoDto.fromJson(Map<String, dynamic> json) {
    return ClassTimeInfoDto(
      id: json['id'] as int?,
      className: json['className'] as String?,
      exerciseRoomName: json['exerciseRoomName'] as String?,
      memberName: json['memberName'] as String?,
      classType: json['classType'] as String?,
      branchName: json['branchName'] as String?,
      duration: json['duration'] as int?,
      classDate: json['classDate'] as String?,
      startTime: json['startTime'] as String?,
      endTime: json['endTime'] as String?,
      currentMemberCount: json['currentMemberCount'] as int?,
      maxMemberCount: json['maxMemberCount'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      if (className != null) 'className': className,
      if (exerciseRoomName != null) 'exerciseRoomName': exerciseRoomName,
      if (memberName != null) 'memberName': memberName,
      if (classType != null) 'classType': classType,
      if (branchName != null) 'branchName': branchName,
      if (duration != null) 'duration': duration,
      if (classDate != null) 'classDate': classDate,
      if (startTime != null) 'startTime': startTime,
      if (endTime != null) 'endTime': endTime,
      if (currentMemberCount != null) 'currentMemberCount': currentMemberCount,
      if (maxMemberCount != null) 'maxMemberCount': maxMemberCount,
    };
  }

  // DTO를 Entity로 변환
  ClassTimeInfoEntity toEntity() {
    return ClassTimeInfoEntity(
      id: id,
      className: className,
      exerciseRoomName: exerciseRoomName,
      memberName: memberName,
      classType: classType,
      branchName: branchName,
      duration: duration,
      classDate: classDate,
      startTime: startTime,
      endTime: endTime,
      currentMemberCount: currentMemberCount,
      maxMemberCount: maxMemberCount,
    );
  }
}

