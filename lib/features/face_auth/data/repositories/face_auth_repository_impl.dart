import "package:dio/dio.dart";

import "../../domain/entities/trainer_semi_info_entity.dart";
import "../../domain/repositories/face_auth_repository.dart";
import "../datasources/face_auth_remote_data_source.dart";

class FaceAuthRepositoryImpl implements FaceAuthRepository {
  FaceAuthRepositoryImpl(this._remote);

  final FaceAuthRemoteDataSource _remote;

  @override
  Future<TrainerSemiInfoEntity> getTrainer() async {
    try {
      final dto = await _remote.getTrainer();
      return dto.toEntity();
    } on DioException catch (e) {
      throw Exception(_prettyDioMessage(e, fallback: "트레이너 정보를 불러올 수 없습니다."));
    }
  }

  @override
  Future<String> updateAuthImage({required String authImageBase64}) async {
    try {
      final dto = await _remote.updateAuthImage(authImageBase64: authImageBase64);
      return dto.message;
    } on DioException catch (e) {
      throw Exception(_prettyDioMessage(e, fallback: "안면 등록에 실패했습니다."));
    }
  }

  String _prettyDioMessage(DioException e, {required String fallback}) {
    final data = e.response?.data;

    if (data is Map && data["message"] is String) {
      return data["message"] as String;
    }
    if (data is Map && data["error"] is String) {
      return data["error"] as String;
    }
    if (data is String && data.trim().isNotEmpty) {
      return data;
    }
    return fallback;
  }
}
