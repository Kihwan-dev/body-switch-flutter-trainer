import "package:dio/dio.dart";

import "../dto/personal_info_dto.dart";
import "../dto/review_dto.dart";
import "../dto/trainer_instructor_dto.dart";
import "../dto/trainer_keyword_dto.dart";
import "profile_remote_data_source.dart";

class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  ProfileRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<PersonalInfoDto> fetchPersonalInfo() async {
    final res = await _dio.get("/trainer/api/v1/trainers/personnel-info");
    return PersonalInfoDto.fromJson(res.data as Map<String, dynamic>);
  }

  @override
  Future<TrainerInstructorDto> fetchIntroductionInfo() async {
    final res = await _dio.get("/trainer/api/v1/trainers/introduction-info");
    return TrainerInstructorDto.fromJson(res.data as Map<String, dynamic>);
  }

  @override
  Future<List<TrainerKeywordDto>> fetchKeywords() async {
    final res = await _dio.get("/trainer/api/v1/keyword");
    final list = (res.data as List).cast<Map<String, dynamic>>();
    return list.map(TrainerKeywordDto.fromJson).toList();
  }

  @override
  Future<void> updateIntroductionFormData({required FormData formData}) async {
    await _dio.put(
      "/trainer/api/v1/trainers/introduction-info",
      data: formData,
      options: Options(contentType: "multipart/form-data"),
    );
  }

  @override
  Future<List<ReviewDto>> fetchWrittenReviews({String? sortBy}) async {
    final res = await _dio.get(
      "/trainer/api/v1/reviews",
      queryParameters: sortBy == null ? null : {"sortBy": sortBy},
    );

    final list = (res.data as List).cast<Map<String, dynamic>>();
    return list.map(ReviewDto.fromJson).toList();
  }
}
