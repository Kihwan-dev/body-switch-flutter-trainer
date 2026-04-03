import "package:body_switch_flutter_trainer/features/auth/domain/usecases/send_fcm_token_use_case.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";

import "../../../core/di/providers.dart";
import "../data/datasources/auth_remote_data_source.dart";
import "../data/datasources/auth_remote_data_source_impl.dart";
import "../data/repositories/auth_repository_impl.dart";
import "../domain/repositories/auth_repository.dart";
import "../domain/usecases/login_use_case.dart";

final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>((ref) {
  final dio = ref.read(dioProvider);
  return AuthRemoteDataSourceImpl(dio);
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final remote = ref.read(authRemoteDataSourceProvider);
  final tokenStorage = ref.read(tokenStorageProvider);

  return AuthRepositoryImpl(
    remote,
    tokenStorage,
  );
});

final loginUseCaseProvider = Provider<LoginUseCase>((ref) {
  final repo = ref.read(authRepositoryProvider);
  return LoginUseCase(repo);
});

final sendFcmTokenUseCaseProvider = Provider(
  (ref) => SendFcmTokenUseCase(ref.read(authRepositoryProvider)),
);
