// Personal Info DTO - 강사 인사 정보 API 응답 데이터 모델
import 'package:body_switch_flutter_trainer/features/profile/domain/entities/personal_info_entity.dart';
import 'package:body_switch_flutter_trainer/features/profile/domain/entities/trainer_instructor_entity.dart';

class PersonalInfoDto {
  final int trainerId; // 강사 ID
  final String? profileImage; // 프로필 이미지 URL
  final String? branchName; // 소속 지점 이름
  final List<String>? responsibilities; // 담당 직무 목록
  final String classification; // 재직 구분 (재직중/퇴사)
  final String hiredDate; // 입사일
  final String? leftDate; // 퇴사일

  const PersonalInfoDto({
    required this.trainerId,
    this.profileImage,
    this.branchName,
    this.responsibilities,
    required this.classification,
    required this.hiredDate,
    this.leftDate,
  });

  factory PersonalInfoDto.fromJson(Map<String, dynamic> json) {
    return PersonalInfoDto(
      trainerId: json['trainerId'] as int,
      profileImage: json['profileImage'] as String?,
      branchName: json['branchName'] as String?,
      responsibilities: json['responsibilities'] != null ? List<String>.from(json['responsibilities'] as List) : null,
      classification: json['classification'] as String,
      hiredDate: json['hiredDate'] as String,
      leftDate: json['leftDate'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'trainerId': trainerId,
      if (profileImage != null) 'profileImage': profileImage,
      if (branchName != null) 'branchName': branchName,
      if (responsibilities != null) 'responsibilities': responsibilities,
      'classification': classification,
      'hiredDate': hiredDate,
      if (leftDate != null) 'leftDate': leftDate,
    };
  }

  // DTO를 Entity로 변환
  PersonalInfoEntity toEntity() {
    return PersonalInfoEntity(
      trainerId: trainerId,
      profileImage: profileImage,
      branchName: branchName,
      responsibilities: responsibilities,
      classification: classification,
      hiredDate: hiredDate,
      leftDate: leftDate,
    );
  }
}
