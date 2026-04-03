import "package:flutter_riverpod/flutter_riverpod.dart";

import "../../../face_auth/di/face_auth_providers.dart";
import "../../../face_auth/domain/entities/trainer_semi_info_entity.dart";
import "profile_state.dart";

class ProfileNotifier extends StateNotifier<ProfileState> {
  ProfileNotifier(this.ref, this.userId) : super(const ProfileState.initial()) {
    if (userId != null) {
      Future<void>.microtask(load);
    }
  }

  final Ref ref;
  final int? userId;

  Future<void> load() async {
    state = state.copyWith(isLoading: true, error: null, trainer: null);

    try {
      final getTrainer = ref.read(getTrainerUseCaseProvider);
      final TrainerSemiInfoEntity trainer = await getTrainer();
      state = state.copyWith(isLoading: false, trainer: trainer, error: null);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> refresh() async {
    await load();
  }
}
