import "package:body_switch_flutter_trainer/core/device/device_service.dart";
import "package:body_switch_flutter_trainer/core/push/fcm_service.dart";
import "package:body_switch_flutter_trainer/features/auth/domain/usecases/send_fcm_token_use_case.dart";
import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";

import "../../di/auth_providers.dart";
import "../providers/auth_session_provider.dart";
import "login_state.dart";

class LoginViewModel extends Notifier<LoginState> {
  late final SendFcmTokenUseCase _sendFcmTokenUseCase;
  @override
  LoginState build() {
    _sendFcmTokenUseCase = ref.read(sendFcmTokenUseCaseProvider);
    return const LoginState();
  }

  Future<bool> login({
    required String username,
    required String password,
  }) async {
    if (state.isLoading) return false;

    state = state.copyWith(isLoading: true, error: null);

    try {
      final loginUseCase = ref.read(loginUseCaseProvider);

      final session = await loginUseCase(
        username: username,
        password: password,
      );

      // 로그인 성공 지후 FCM 토큰 전송
      try {
        final fcmToken = await FcmService.instance.getToken();
        final deviceId = await DeviceService.getDeviceId();

        if (fcmToken != null && deviceId != null) {
          await _sendFcmTokenUseCase(
            fcmToken: fcmToken,
            deviceId: deviceId,
          );
        }
      } catch (_) {
        // AOS와 동일: 실패해도 무시
      }

      await ref.read(authSessionProvider.notifier).restoreSession();

      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: "로그인에 실패했어. 아이디/비밀번호를 확인해줘.",
      );
      return false;
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

final loginViewModelProvider = NotifierProvider<LoginViewModel, LoginState>(LoginViewModel.new);
