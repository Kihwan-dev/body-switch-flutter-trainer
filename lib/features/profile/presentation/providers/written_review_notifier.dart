import "package:flutter_riverpod/flutter_riverpod.dart";

import "../../di/profile_providers.dart";
import "../../domain/repositories/profile_repository.dart";
import "written_review_state.dart";

class WrittenReviewNotifier extends StateNotifier<WrittenReviewState> {
  WrittenReviewNotifier(this.ref) : super(const WrittenReviewState.initial()) {
    Future.microtask(() => fetch(sortBy: null));
  }

  final Ref ref;
  late final ProfileRepository _repo = ref.read(profileRepositoryProvider);

  Future<void> fetch({String? sortBy}) async {
    state = state.copyWith(isLoading: true, error: null, sortBy: sortBy);

    try {
      final list = await _repo.fetchWrittenReviews(sortBy: sortBy);
      state = state.copyWith(isLoading: false, reviews: list, error: null);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> refresh() async {
    await fetch(sortBy: state.sortBy);
  }

  Future<void> setLatest() async {
    await fetch(sortBy: null);
  }

  Future<void> setRating() async {
    await fetch(sortBy: "RATING");
  }
}
