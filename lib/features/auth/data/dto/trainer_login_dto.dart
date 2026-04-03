// Trainer Login DTO - API 요청 데이터 모델
class TrainerLoginDto {
  final String username; // 사용자 아이디
  final String password; // 비밀번호
  final String? fcmToken; // FCM 토큰 (푸시 알림용)
  final String? deviceId; // 기기 고유 ID
  final String? deviceType; // 기기 타입 (Android/iOS)
  final String? osVersion; // OS 버전
  final String? appVersion; // 앱 버전

  const TrainerLoginDto({
    required this.username,
    required this.password,
    this.fcmToken,
    this.deviceId,
    this.deviceType,
    this.osVersion,
    this.appVersion,
  });

  Map<String, dynamic> toJson() {
    return {
      'username': username,
      'password': password,
      if (fcmToken != null) 'fcmToken': fcmToken,
      if (deviceId != null) 'deviceId': deviceId,
      if (deviceType != null) 'deviceType': deviceType,
      if (osVersion != null) 'osVersion': osVersion,
      if (appVersion != null) 'appVersion': appVersion,
    };
  }
}

