import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:body_switch_flutter_trainer/features/face_auth/di/face_auth_providers.dart";
import "package:body_switch_flutter_trainer/features/face_auth/domain/entities/trainer_semi_info_entity.dart";

final profileTrainerProvider = AsyncNotifierProvider<ProfileTrainerNotifier, TrainerSemiInfoEntity?>(
  ProfileTrainerNotifier.new,
);

class ProfileTrainerNotifier extends AsyncNotifier<TrainerSemiInfoEntity?> {
  @override
  Future<TrainerSemiInfoEntity?> build() async {
    final useCase = ref.read(getTrainerUseCaseProvider);
    return await useCase();
  }

  Future<void> refreshTrainer() async {
    final useCase = ref.read(getTrainerUseCaseProvider);
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async => await useCase());
  }
}
