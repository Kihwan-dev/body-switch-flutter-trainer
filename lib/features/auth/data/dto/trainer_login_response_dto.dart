import "package:body_switch_flutter_trainer/features/auth/domain/entities/auth_session_entity.dart";

class TrainerLoginResponseDto {
  final String expiresAt;
  final String token;
  final String name;
  final int userId;

  const TrainerLoginResponseDto({
    required this.expiresAt,
    required this.token,
    required this.name,
    required this.userId,
  });

  factory TrainerLoginResponseDto.fromJson(Map<String, dynamic> json) {
    return TrainerLoginResponseDto(
      expiresAt: json["expiresAt"] as String,
      token: json["token"] as String,
      name: json["name"] as String,
      userId: json["userId"] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "expiresAt": expiresAt,
      "token": token,
      "name": name,
      "userId": userId,
    };
  }

  AuthSessionEntity toEntity() {
    return AuthSessionEntity(
      expiresAt: expiresAt,
      token: token,
      name: name,
      userId: userId,
    );
  }
}
