import "../../domain/entities/auth_session_entity.dart";

sealed class AuthSessionState {
  const AuthSessionState();
}

/// 앱 시작 직후 / 아직 판단 전
class AuthInitial extends AuthSessionState {
  const AuthInitial();
}

/// 세션 복원 시도 중
class AuthLoading extends AuthSessionState {
  const AuthLoading();
}

/// 인증 완료 상태
class AuthAuthenticated extends AuthSessionState {
  final AuthSessionEntity session;

  const AuthAuthenticated(this.session);
}

/// 인증 실패 / 로그아웃 상태
class AuthUnauthenticated extends AuthSessionState {
  const AuthUnauthenticated();
}
