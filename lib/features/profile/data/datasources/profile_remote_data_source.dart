import "package:dio/dio.dart";

import "../dto/personal_info_dto.dart";
import "../dto/review_dto.dart";
import "../dto/trainer_instructor_dto.dart";
import "../dto/trainer_keyword_dto.dart";

abstract class ProfileRemoteDataSource {
  Future<PersonalInfoDto> fetchPersonalInfo();
  Future<TrainerInstructorDto> fetchIntroductionInfo();
  Future<List<TrainerKeywordDto>> fetchKeywords();

  Future<void> updateIntroductionFormData({
    required FormData formData,
  });

  Future<List<ReviewDto>> fetchWrittenReviews({String? sortBy});
}
