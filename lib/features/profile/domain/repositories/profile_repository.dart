import "../entities/personal_info_entity.dart";
import "../entities/review_entity.dart";
import "../entities/trainer_instructor_entity.dart";
import "../entities/trainer_keyword_entity.dart";

abstract class ProfileRepository {
  Future<PersonalInfoEntity> fetchPersonalInfo();
  Future<TrainerInstructorEntity> fetchIntroductionInfo();
  Future<List<TrainerKeywordEntity>> fetchKeywords();

  Future<void> updateIntroduction({
    required String greetings,
    required String introduction,
    required List<String> keywords,
    required List<Map<String, dynamic>> curriculumsJson,
    String? profileImagePath,
    String? image1Path,
    String? image2Path,
    required List<String> curriculumImagePaths,
  });

  Future<List<ReviewEntity>> fetchWrittenReviews({String? sortBy});
}
