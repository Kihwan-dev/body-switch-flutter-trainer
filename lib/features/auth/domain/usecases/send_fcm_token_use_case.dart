import "../repositories/auth_repository.dart";

class SendFcmTokenUseCase {
  final AuthRepository _repository;

  SendFcmTokenUseCase(this._repository);

  Future<void> call({
    required String fcmToken,
    required String deviceId,
  }) async {
    await _repository.sendFcmToken(
      fcmToken: fcmToken,
      deviceId: deviceId,
    );
  }
}
