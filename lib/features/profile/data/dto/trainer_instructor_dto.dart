import 'package:body_switch_flutter_trainer/features/profile/data/dto/curriculum_dto.dart';

import '../../domain/entities/trainer_instructor_entity.dart';

// Trainer Instructor DTO - 강사 소개 정보 API 응답 데이터 모델
class TrainerInstructorDto {
  final int? trainerId; // 강사 ID
  final String? profileImage; // 프로필 이미지 URL
  final String? greetings; // 인사말
  final String? image1; // 소개 이미지 1 URL
  final String? image2; // 소개 이미지 2 URL
  final String? introduction; // 강사 이력 소개
  final List<String>? keywords; // 키워드 목록
  final List<CurriculumDto>? curriculums; // 커리큘럼 목록

  const TrainerInstructorDto({
    this.trainerId,
    this.profileImage,
    this.greetings,
    this.image1,
    this.image2,
    this.introduction,
    this.keywords,
    this.curriculums,
  });

  factory TrainerInstructorDto.fromJson(Map<String, dynamic> json) {
    return TrainerInstructorDto(
      trainerId: json['trainerId'] as int?,
      profileImage: json['profileImage'] as String?,
      greetings: json['greetings'] as String?,
      image1: json['image1'] as String?,
      image2: json['image2'] as String?,
      introduction: json['introduction'] as String?,
      keywords: json['keywords'] != null ? List<String>.from(json['keywords'] as List) : null,
      curriculums:
          json['curriculums'] != null ? (json['curriculums'] as List).map((e) => CurriculumDto.fromJson(e as Map<String, dynamic>)).toList() : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (trainerId != null) 'trainerId': trainerId,
      if (profileImage != null) 'profileImage': profileImage,
      if (greetings != null) 'greetings': greetings,
      if (image1 != null) 'image1': image1,
      if (image2 != null) 'image2': image2,
      if (introduction != null) 'introduction': introduction,
      if (keywords != null) 'keywords': keywords,
      if (curriculums != null) 'curriculums': curriculums!.map((e) => e.toJson()).toList(),
    };
  }

  // DTO를 Entity로 변환
  TrainerInstructorEntity toEntity() {
    return TrainerInstructorEntity(
      trainerId: trainerId,
      profileImage: profileImage,
      greetings: greetings,
      image1: image1,
      image2: image2,
      introduction: introduction,
      keywords: keywords,
      curriculums: curriculums?.map((e) => e.toEntity()).toList(),
    );
  }
}
