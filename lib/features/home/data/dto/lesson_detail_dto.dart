import "../../../members/data/dto/member_dto.dart";
import "../../domain/entities/lesson_detail_entity.dart";

class LessonDetailDto {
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
  final List<MemberDto> members;

  const LessonDetailDto({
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

  factory LessonDetailDto.fromJson(Map<String, dynamic> json) {
    return LessonDetailDto(
      id: json["id"] as int?,
      branchId: json["branchId"] as int?,
      courseClassId: json["courseClassId"] as int?,
      classType: json["classType"] as String?,
      branchName: json["branchName"] as String?,
      className: json["className"] as String?,
      classDate: json["classDate"] as String?,
      startTime: json["startTime"] as String?,
      endTime: json["endTime"] as String?,
      exerciseRoomName: json["exerciseRoomName"] as String?,
      memberName: json["memberName"] as String?,
      memo: json["memo"] as String?,
      members: json["members"] != null
          ? (json["members"] as List).whereType<Map>().map((e) => MemberDto.fromJson(e.cast<String, dynamic>())).toList()
          : const <MemberDto>[],
    );
  }

  LessonDetailEntity toEntity() {
    return LessonDetailEntity(
      id: id,
      branchId: branchId,
      courseClassId: courseClassId,
      classType: classType,
      branchName: branchName,
      className: className,
      classDate: classDate,
      startTime: startTime,
      endTime: endTime,
      exerciseRoomName: exerciseRoomName,
      memberName: memberName,
      memo: memo,
      members: members.map((e) => e.toEntity()).toList(),
    );
  }
}
