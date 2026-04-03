// Trainer Entity - 비즈니스 로직에서 사용하는 순수 모델
class TrainerEntity {
  final String expiresAt;
  final String token;
  final String name;
  final int userId;

  const TrainerEntity({
    required this.expiresAt,
    required this.token,
    required this.name,
    required this.userId,
  });

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is TrainerEntity &&
        other.expiresAt == expiresAt &&
        other.token == token &&
        other.name == name &&
        other.userId == userId;
  }

  @override
  int get hashCode {
    return expiresAt.hashCode ^ token.hashCode ^ name.hashCode ^ userId.hashCode;
  }
}




