import "../entities/trainer_semi_info_entity.dart";

abstract class FaceAuthRepository {
  Future<TrainerSemiInfoEntity> getTrainer();
  Future<String> updateAuthImage({required String authImageBase64});
}
