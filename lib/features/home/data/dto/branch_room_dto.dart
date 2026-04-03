import 'package:body_switch_flutter_trainer/features/home/domain/entities/branch_room_entity.dart';

class BranchRoomDto {
  final int exerciseRoomId;
  final String exerciseRoomName;

  const BranchRoomDto({
    required this.exerciseRoomId,
    required this.exerciseRoomName,
  });

  factory BranchRoomDto.fromJson(Map<String, dynamic> json) {
    return BranchRoomDto(
      exerciseRoomId: json["exerciseRoomId"] as int,
      exerciseRoomName: json["exerciseRoomName"] as String,
    );
  }

  BranchRoomEntity toEntity() {
    return BranchRoomEntity(
      exerciseRoomId: exerciseRoomId,
      exerciseRoomName: exerciseRoomName,
    );
  }
}
