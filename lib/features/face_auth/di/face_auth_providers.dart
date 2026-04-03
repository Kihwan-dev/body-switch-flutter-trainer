import "package:flutter_riverpod/flutter_riverpod.dart";

import "../../../core/di/providers.dart";
import "../data/datasources/face_auth_remote_data_source.dart";
import "../data/datasources/face_auth_remote_data_source_impl.dart";
import "../data/repositories/face_auth_repository_impl.dart";
import "../domain/repositories/face_auth_repository.dart";
import "../domain/usecases/get_trainer_use_case.dart";
import "../domain/usecases/update_auth_image_use_case.dart";

final faceAuthRemoteDataSourceProvider = Provider<FaceAuthRemoteDataSource>((ref) {
  final dio = ref.read(dioProvider);
  return FaceAuthRemoteDataSourceImpl(dio);
});

final faceAuthRepositoryProvider = Provider<FaceAuthRepository>((ref) {
  final remote = ref.read(faceAuthRemoteDataSourceProvider);
  return FaceAuthRepositoryImpl(remote);
});

final getTrainerUseCaseProvider = Provider<GetTrainerUseCase>((ref) {
  final repo = ref.read(faceAuthRepositoryProvider);
  return GetTrainerUseCase(repo);
});

final updateAuthImageUseCaseProvider = Provider<UpdateAuthImageUseCase>((ref) {
  final repo = ref.read(faceAuthRepositoryProvider);
  return UpdateAuthImageUseCase(repo);
});
