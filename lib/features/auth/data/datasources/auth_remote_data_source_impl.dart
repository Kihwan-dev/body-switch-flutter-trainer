import "package:body_switch_flutter_trainer/features/auth/data/dto/fcm_token_dto.dart";
import "package:dio/dio.dart";
import "package:flutter/material.dart";
import "../dto/trainer_login_dto.dart";
import "../dto/trainer_login_response_dto.dart";
import "auth_remote_data_source.dart";

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<TrainerLoginResponseDto> login(TrainerLoginDto dto) async {
    final res = await _dio.post(
      "/trainer/api/v1/auth/login",
      data: dto.toJson(),
      options: Options(
        // 로그인에는 토큰이 필요 없으니, 혹시라도 헤더가 붙는 걸 방지하고 싶으면:
        headers: {"Authorization": null},
      ),
    );

    return TrainerLoginResponseDto.fromJson(res.data);
  }

  @override
  Future<void> sendFcmToken(FcmTokenDto dto) async {
    final response = await _dio.post(
      "/trainer/api/v1/trainers/fcm-token",
      data: dto.toJson(),
    );
  }
}
