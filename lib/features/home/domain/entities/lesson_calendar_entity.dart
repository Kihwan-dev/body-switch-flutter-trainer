// Lesson Calendar Entity - 캘린더 날짜별 레슨 정보
class LessonCalendarEntity {
  final String? classDate;
  final List<ClassTimeInfoEntity>? classTimeInfoList;

  const LessonCalendarEntity({
    this.classDate,
    this.classTimeInfoList,
  });
}

// Class Time Info Entity - 개별 레슨 시간 정보
class ClassTimeInfoEntity {
  final int? id;
  final String? className;
  final String? exerciseRoomName;
  final String? memberName;
  final String? classType;
  final String? branchName;
  final int? duration;
  final String? classDate;
  final String? startTime;
  final String? endTime;
  final int? currentMemberCount;
  final int? maxMemberCount;

  const ClassTimeInfoEntity({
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
}




