import "../../../members/domain/entities/member_entity.dart";

class LessonDetailEntity {
  final int? id;
  final int? branchId;
  final int? courseClassId;
  final String? classType;
  final String? branchName;
  final String? className;
  final String? classDate;
  final String? startTime;
  final String? endTime;
  final String? exerciseRoomName;
  final String? memberName;
  final String? memo;
  final List<MemberEntity> members;

  const LessonDetailEntity({
    this.id,
    this.branchId,
    this.courseClassId,
    this.classType,
    this.branchName,
    this.className,
    this.classDate,
    this.startTime,
    this.endTime,
    this.exerciseRoomName,
    this.memberName,
    this.memo,
    required this.members,
  });
}
