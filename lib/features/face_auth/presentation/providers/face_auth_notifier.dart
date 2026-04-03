import "package:flutter_riverpod/flutter_riverpod.dart";

import "../../di/face_auth_providers.dart";
import "../../domain/entities/trainer_semi_info_entity.dart";
import "../../domain/usecases/get_trainer_use_case.dart";
import "../../domain/usecases/update_auth_image_use_case.dart";
import "face_auth_state.dart";

class FaceAuthNotifier extends StateNotifier<FaceAuthState> {
  FaceAuthNotifier(this.ref) : super(FaceAuthState.initial());

  final Ref ref;

  GetTrainerUseCase get _getTrainer => ref.read(getTrainerUseCaseProvider);
  UpdateAuthImageUseCase get _updateAuthImage => ref.read(updateAuthImageUseCaseProvider);

  Future<TrainerSemiInfoEntity?> checkRegistration() async {
    if (state.isChecking) return state.trainer;

    state = state.copyWith(isChecking: true, errorMessage: null);

    try {
      final trainer = await _getTrainer();
      state = state.copyWith(isChecking: false, trainer: trainer, errorMessage: null);
      return trainer;
    } catch (e) {
      state = state.copyWith(isChecking: false, errorMessage: _prettyError(e));
      return null;
    }
  }

  Future<String?> submitAuthImage({required String authImageBase64}) async {
    if (state.isSubmitting) return null;

    state = state.copyWith(isSubmitting: true, errorMessage: null);
    try {
      final message = await _updateAuthImage(authImageBase64: authImageBase64);
      state = state.copyWith(isSubmitting: false, errorMessage: null);
      return message;
    } catch (e) {
      state = state.copyWith(isSubmitting: false, errorMessage: _prettyError(e));
      return null;
    }
  }

  String _prettyError(Object e) {
    final msg = e.toString();
    return msg.replaceFirst("Exception: ", "");
  }
}
