import "package:dio/dio.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";

import "../../../auth/presentation/providers/auth_session_provider.dart";

String mapChatErrorToMessage(Object e) {
  if (e is DioException) {
    final code = e.response?.statusCode ?? 0;
    if (code == 401 || code == 403) return "세션이 만료되었습니다.";
    return "네트워크 오류가 발생했습니다.";
  }
  return "오류가 발생했습니다.";
}

Future<void> applyAuthPolicyIfNeeded(Ref ref, Object e) async {
  if (e is DioException) {
    final code = e.response?.statusCode ?? 0;
    if (code == 401 || code == 403) {
      await ref.read(authSessionProvider.notifier).clear();
    }
  }
}
