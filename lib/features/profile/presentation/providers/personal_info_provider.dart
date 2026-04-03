import "package:body_switch_flutter_trainer/features/profile/domain/entities/personal_info_entity.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";

import "../../di/profile_providers.dart";
import "../../domain/repositories/profile_repository.dart";

class PersonalInfoNotifier extends AsyncNotifier<PersonalInfoEntity> {
  late final ProfileRepository _repo;

  @override
  Future<PersonalInfoEntity> build() async {
    _repo = ref.read(profileRepositoryProvider);
    return _repo.fetchPersonalInfo();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _repo.fetchPersonalInfo());
  }
}

final personalInfoProvider = AsyncNotifierProvider<PersonalInfoNotifier, PersonalInfoEntity>(
  PersonalInfoNotifier.new,
);
