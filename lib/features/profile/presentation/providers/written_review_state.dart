// lib/features/profile/presentation/providers/written_review_state.dart

import "../../domain/entities/review_entity.dart";

const Object _unset = Object();

class WrittenReviewState {
  final bool isLoading;
  final String? error;
  final String? sortBy;
  final List<ReviewEntity> reviews;

  const WrittenReviewState({
    required this.isLoading,
    required this.error,
    required this.sortBy,
    required this.reviews,
  });

  const WrittenReviewState.initial()
      : isLoading = true,
        error = null,
        sortBy = null,
        reviews = const [];

  WrittenReviewState copyWith({
    bool? isLoading,
    Object? error = _unset,
    Object? sortBy = _unset,
    List<ReviewEntity>? reviews,
  }) {
    return WrittenReviewState(
      isLoading: isLoading ?? this.isLoading,
      error: identical(error, _unset) ? this.error : error as String?,
      sortBy: identical(sortBy, _unset) ? this.sortBy : sortBy as String?,
      reviews: reviews ?? this.reviews,
    );
  }
}
