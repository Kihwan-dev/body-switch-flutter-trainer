import "package:body_switch_flutter_trainer/core/device/device_service.dart";
import "package:body_switch_flutter_trainer/core/push/fcm_service.dart";
import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";

import "../../../../core/di/providers.dart";
import "../../../../core/storage/token_storage.dart";
import "../../di/auth_providers.dart";
import "../../domain/usecases/login_use_case.dart";
import "auth_session_state.dart";

class AuthSessionNotifier extends Notifier<AuthSessionState> {
  late final TokenStorage _tokenStorage;
  late final LoginUseCase _loginUseCase;

  @override
  AuthSessionState build() {
    _tokenStorage = ref.read(tokenStorageProvider);
    _loginUseCase = ref.read(loginUseCaseProvider);

    _listenFcmTokenRefresh();

    return const AuthInitial();
  }

  Future<void> restoreSession() async {
    state = const AuthLoading();

    final cred = await _tokenStorage.readCredentials();

    if (cred == null) {
      await _tokenStorage.clear();
      state = const AuthUnauthenticated();
      return;
    }

    try {
      final session = await _loginUseCase(
        username: cred.username,
        password: cred.password,
      );

      final savedToken = await _tokenStorage.readAccessToken();

      state = AuthAuthenticated(session);
    } catch (e) {
      await _tokenStorage.clear();
      state = const AuthUnauthenticated();
    }
  }

  void _listenFcmTokenRefresh() {
    FcmService.instance.onTokenRefresh.listen((newToken) async {
      // 로그인 상태인지 확인
      if (state is! AuthAuthenticated) return;

      try {
        final deviceId = await DeviceService.getDeviceId();
        if (deviceId == null) return;

        final sendFcmTokenUseCase = ref.read(sendFcmTokenUseCaseProvider);

        await sendFcmTokenUseCase(
          fcmToken: newToken,
          deviceId: deviceId,
        );

        debugPrint("[FCM-REFRESH] send success");
      } catch (_) {
        debugPrint("[FCM-REFRESH] send failed");
      }
    });
  }

  /// 로그아웃 등에서 호출
  Future<void> clear() async {
    await _tokenStorage.clear();
    state = const AuthUnauthenticated();
  }
}
