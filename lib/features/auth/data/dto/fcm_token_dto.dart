class FcmTokenDto {
  final String fcmToken;
  final String deviceId;

  FcmTokenDto({
    required this.fcmToken,
    required this.deviceId,
  });

  Map<String, dynamic> toJson() => {
        "fcmToken": fcmToken,
        "deviceId": deviceId,
      };
}
