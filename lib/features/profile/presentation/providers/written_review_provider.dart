import "package:body_switch_flutter_trainer/features/profile/presentation/providers/written_review_notifier.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";

import "written_review_state.dart";

final writtenReviewProvider = StateNotifierProvider.autoDispose<WrittenReviewNotifier, WrittenReviewState>((ref) {
  return WrittenReviewNotifier(ref);
});
