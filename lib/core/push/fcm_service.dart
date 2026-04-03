import "dart:async";
import "package:body_switch_flutter_trainer/core/push/local_notification_service.dart";
import "package:firebase_messaging/firebase_messaging.dart";

class FcmService {
  FcmService._internal();
  static final FcmService instance = FcmService._internal();

  FirebaseMessaging? _messaging;

  String? _cachedToken;
  final StreamController<String> _tokenRefreshController = StreamController.broadcast();

  Stream<String> get onTokenRefresh => _tokenRefreshController.stream;

  /// TODO: 푸시 테스트 API 연동 시
  /// - FirebaseMessaging.onMessage 수신 확인
  /// - LocalNotificationService를 통한 알림 표시 확인
  Future<void> initialize() async {
    final messaging = _messaging ??= FirebaseMessaging.instance;

    await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    _cachedToken = await messaging.getToken();

    messaging.onTokenRefresh.listen((newToken) {
      _cachedToken = newToken;
      _tokenRefreshController.add(newToken);
    });

    FirebaseMessaging.onMessage.listen((message) {
      // ✅ 푸시 테스트 API 붙으면
      // 여기서 message 확인
      // → 로컬 알림 표시 or 추가 처리
      final notification = message.notification;
      if (notification == null) return;

      LocalNotificationService.instance.show(
        title: notification.title ?? "",
        body: notification.body ?? "",
      );
    });
  }

  Future<String?> getToken() async {
    final messaging = _messaging ??= FirebaseMessaging.instance;
    _cachedToken ??= await messaging.getToken();
    return _cachedToken;
  }
}
