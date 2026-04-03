import "../../domain/entities/auth_session_entity.dart";
import "../../domain/repositories/auth_repository.dart";
import "../datasources/auth_remote_data_source.dart";
import "../dto/fcm_token_dto.dart";
import "../dto/trainer_login_dto.dart";
import "../../../../core/storage/token_storage.dart";

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(
    this._remoteDataSource,
    this._tokenStorage,
  );

  final AuthRemoteDataSource _remoteDataSource;
  final TokenStorage _tokenStorage;

  @override
  Future<AuthSessionEntity> login({
    required String username,
    required String password,
  }) async {
    final dto = TrainerLoginDto(
      username: username,
      password: password,
      fcmToken: "",
      deviceId: "",
      deviceType: "A",
      osVersion: "",
      appVersion: "",
    );

    final res = await _remoteDataSource.login(dto);
    final session = res.toEntity();

    await _tokenStorage.saveSession(
      token: session.token,
      userId: session.userId,
      name: session.name,
      expiresAt: session.expiresAt,
    );

    await _tokenStorage.saveCredentials(
      username: username,
      password: password,
    );

    return session;
  }

  @override
  Future<void> logout() async {
    // 영속 삭제도 Repository 책임
    await _tokenStorage.clear();
  }

  @override
  Future<void> sendFcmToken({
    required String fcmToken,
    required String deviceId,
  }) async {
    await _remoteDataSource.sendFcmToken(
      FcmTokenDto(
        fcmToken: fcmToken,
        deviceId: deviceId,
      ),
    );
  }
}
