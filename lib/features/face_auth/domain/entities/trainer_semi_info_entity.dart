class TrainerSemiInfoEntity {
  final int trainerId;
  final String trainerName;
  final String? profileImage;
  final bool hasAuthImage;

  const TrainerSemiInfoEntity({
    required this.trainerId,
    required this.trainerName,
    required this.profileImage,
    required this.hasAuthImage,
  });
}
