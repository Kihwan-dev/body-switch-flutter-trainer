import "package:dio/dio.dart";
import "package:http_parser/http_parser.dart";

import "../dto/trainer_message_response_dto.dart";
import "../dto/trainer_semi_info_dto.dart";
import "face_auth_remote_data_source.dart";

class FaceAuthRemoteDataSourceImpl implements FaceAuthRemoteDataSource {
  FaceAuthRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<TrainerSemiInfoDto> getTrainer() async {
    final res = await _dio.get("/trainer/api/v1/trainers");
    final data = res.data;

    if (data is Map<String, dynamic>) return TrainerSemiInfoDto.fromJson(data);
    if (data is Map) return TrainerSemiInfoDto.fromJson(data.cast<String, dynamic>());

    throw Exception("Invalid getTrainer response");
  }

  @override
  Future<TrainerMessageResponseDto> updateAuthImage({
    required String authImageBase64,
  }) async {
    final formData = FormData.fromMap({
      "authImage": MultipartFile.fromString(
        authImageBase64,
        contentType: MediaType("text", "plain"),
      ),
    });

    final res = await _dio.put(
      "/trainer/api/v1/trainers/authImage",
      data: formData,
      options: Options(contentType: "multipart/form-data"),
    );

    final data = res.data;

    if (data is Map<String, dynamic>) return TrainerMessageResponseDto.fromJson(data);
    if (data is Map) return TrainerMessageResponseDto.fromJson(data.cast<String, dynamic>());
    if (data is String) return TrainerMessageResponseDto(message: data);

    throw Exception("Invalid updateAuthImage response");
  }
}
