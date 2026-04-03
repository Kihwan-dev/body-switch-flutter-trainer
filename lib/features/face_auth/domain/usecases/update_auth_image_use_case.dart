import "../repositories/face_auth_repository.dart";

class UpdateAuthImageUseCase {
  UpdateAuthImageUseCase(this._repo);

  final FaceAuthRepository _repo;

  Future<String> call({required String authImageBase64}) {
    return _repo.updateAuthImage(authImageBase64: authImageBase64);
  }
}
