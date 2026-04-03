// Trainer Instructor Entity - 강사 소개 정보
import 'package:body_switch_flutter_trainer/features/profile/domain/entities/curriculum_entity.dart';

class TrainerInstructorEntity {
  final int? trainerId;
  final String? profileImage;
  final String? greetings;
  final String? image1;
  final String? image2;
  final String? introduction;
  final List<String>? keywords;
  final List<CurriculumEntity>? curriculums;

  const TrainerInstructorEntity({
    this.trainerId,
    this.profileImage,
    this.greetings,
    this.image1,
    this.image2,
    this.introduction,
    this.keywords,
    this.curriculums,
  });
}
