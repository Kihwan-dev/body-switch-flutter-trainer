import "../../domain/entities/trainer_semi_info_entity.dart";

class FaceAuthState {
  final bool isChecking;
  final bool isSubmitting;
  final String? errorMessage;
  final TrainerSemiInfoEntity? trainer;

  const FaceAuthState({
    required this.isChecking,
    required this.isSubmitting,
    required this.errorMessage,
    required this.trainer,
  });

  factory FaceAuthState.initial() {
    return const FaceAuthState(
      isChecking: false,
      isSubmitting: false,
      errorMessage: null,
      trainer: null,
    );
  }

  FaceAuthState copyWith({
    bool? isChecking,
    bool? isSubmitting,
    String? errorMessage,
    bool clearErrorMessage = false,
    TrainerSemiInfoEntity? trainer,
  }) {
    return FaceAuthState(
      isChecking: isChecking ?? this.isChecking,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: clearErrorMessage ? null : (errorMessage ?? this.errorMessage),
      trainer: trainer ?? this.trainer,
    );
  }
}
