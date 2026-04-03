import "package:dio/dio.dart";
import "package:flutter/material.dart";

import "app_dialogs.dart";

bool isServerError500(Object e) {
  if (e is! DioException) return false;
  return e.response?.statusCode == 500;
}

Future<void> showLessonDetailLoadErrorDialog(BuildContext context) {
  return showAppMessageDialog(
    context,
    title: "수업을 찾을 수 없거나 인터넷 연결을 확인하세요",
    confirmText: "좋아요",
  );
}

Future<void> showServiceErrorDialog(BuildContext context) {
  return showAppMessageDialog(
    context,
    title: "서비스 오류입니다. 다시 시도하십시오!",
    confirmText: "닫다",
  );
}
