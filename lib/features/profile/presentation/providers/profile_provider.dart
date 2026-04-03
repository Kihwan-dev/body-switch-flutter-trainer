import "package:flutter_riverpod/flutter_riverpod.dart";

import "../../../auth/presentation/providers/auth_session_provider.dart";
import "../../../auth/presentation/providers/auth_session_state.dart";
import "profile_notifier.dart";
import "profile_state.dart";

final profileProvider = StateNotifierProvider.family<ProfileNotifier, ProfileState, int?>((ref, userId) {
  final authState = ref.watch(authSessionProvider);

  if (userId == null || authState is! AuthAuthenticated) {
    return ProfileNotifier(ref, null);
  }

  return ProfileNotifier(ref, userId);
});
