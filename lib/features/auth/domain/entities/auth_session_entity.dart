class AuthSessionEntity {
  final String token;
  final String expiresAt;

  // 로그인 응답에 같이 오는 유저 식별/표시 정보
  final int userId;
  final String name;

  const AuthSessionEntity({
    required this.token,
    required this.expiresAt,
    required this.userId,
    required this.name,
  });
}
