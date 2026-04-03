import "../../domain/entities/trainer_semi_info_entity.dart";

class TrainerSemiInfoDto {
  final int trainerId;
  final String trainerName;
  final String? profileImage;
  final bool hasAuthImage;

  const TrainerSemiInfoDto({
    required this.trainerId,
    required this.trainerName,
    required this.profileImage,
    required this.hasAuthImage,
  });

  factory TrainerSemiInfoDto.fromJson(Map<String, dynamic> json) {
    return TrainerSemiInfoDto(
      trainerId: (json["trainerId"] as num?)?.toInt() ?? 0,
      trainerName: (json["trainerName"] as String?) ?? "",
      profileImage: json["profileImage"] as String?,
      hasAuthImage: (json["hasAuthImage"] as bool?) ?? false,
    );
  }

  TrainerSemiInfoEntity toEntity() {
    return TrainerSemiInfoEntity(
      trainerId: trainerId,
      trainerName: trainerName,
      profileImage: profileImage,
      hasAuthImage: hasAuthImage,
    );
  }
}
