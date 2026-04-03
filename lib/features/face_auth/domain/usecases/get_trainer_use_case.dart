import "../entities/trainer_semi_info_entity.dart";
import "../repositories/face_auth_repository.dart";

class GetTrainerUseCase {
  GetTrainerUseCase(this._repo);

  final FaceAuthRepository _repo;

  Future<TrainerSemiInfoEntity> call() {
    return _repo.getTrainer();
  }
}
