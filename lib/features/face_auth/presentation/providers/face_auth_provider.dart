import "package:flutter_riverpod/flutter_riverpod.dart";
import "face_auth_notifier.dart";
import "face_auth_state.dart";

final faceAuthProvider = StateNotifierProvider.autoDispose<FaceAuthNotifier, FaceAuthState>((ref) {
  return FaceAuthNotifier(ref);
});
