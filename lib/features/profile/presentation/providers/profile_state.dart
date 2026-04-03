import "package:body_switch_flutter_trainer/features/face_auth/domain/entities/trainer_semi_info_entity.dart";

class ProfileState {
  final bool isLoading;
  final String? error;
  final TrainerSemiInfoEntity? trainer;

  const ProfileState({
    required this.isLoading,
    required this.trainer,
    required this.error,
  });

  const ProfileState.initial()
      : isLoading = false,
        trainer = null,
        error = null;

  ProfileState copyWith({
    bool? isLoading,
    String? error,
    TrainerSemiInfoEntity? trainer,
  }) {
    return ProfileState(
      isLoading: isLoading ?? this.isLoading,
      trainer: trainer ?? this.trainer,
      error: error,
    );
  }
}
