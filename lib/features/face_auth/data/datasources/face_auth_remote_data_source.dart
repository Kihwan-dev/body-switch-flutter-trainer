import "../dto/trainer_message_response_dto.dart";
import "../dto/trainer_semi_info_dto.dart";

abstract class FaceAuthRemoteDataSource {
  Future<TrainerSemiInfoDto> getTrainer();
  Future<TrainerMessageResponseDto> updateAuthImage({
    required String authImageBase64,
  });
}
