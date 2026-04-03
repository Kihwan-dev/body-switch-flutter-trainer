import "package:flutter_riverpod/flutter_riverpod.dart";

import "../../domain/entities/branch_entity.dart";
import "../../di/home_providers.dart";

final branchProvider = AsyncNotifierProvider<BranchNotifier, List<BranchEntity>>(
  BranchNotifier.new,
);

final branchesProvider = StateProvider<BranchEntity?>((ref) => null);
final selectedBranchProvider = StateProvider<BranchEntity?>((ref) => null);

class BranchNotifier extends AsyncNotifier<List<BranchEntity>> {
  @override
  Future<List<BranchEntity>> build() async {
    final repo = ref.read(homeRepositoryProvider);
    final branches = await repo.fetchBranches();

    if (branches.isNotEmpty && ref.read(selectedBranchProvider) == null) {
      ref.read(selectedBranchProvider.notifier).state = branches.first;
    }

    return branches;
  }

  Future<BranchEntity?> refreshAndSelectFirst() async {
    final repo = ref.read(homeRepositoryProvider);

    state = const AsyncLoading();
    final nextState = await AsyncValue.guard(() async {
      return await repo.fetchBranches();
    });
    state = nextState;

    final list = nextState.value ?? <BranchEntity>[];
    final first = list.isNotEmpty ? list.first : null;

    ref.read(selectedBranchProvider.notifier).state = first;
    return first;
  }
}
