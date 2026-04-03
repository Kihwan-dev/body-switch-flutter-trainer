import "package:body_switch_flutter_trainer/core/di/providers.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";

import "../data/datasources/profile_remote_data_source.dart";
import "../data/datasources/profile_remote_data_source_impl.dart";
import "../data/repositories/profile_repository_impl.dart";
import "../domain/repositories/profile_repository.dart";

final profileRemoteDataSourceProvider = Provider<ProfileRemoteDataSource>((ref) {
  final dio = ref.read(dioProvider);
  return ProfileRemoteDataSourceImpl(dio);
});

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  final remote = ref.read(profileRemoteDataSourceProvider);
  return ProfileRepositoryImpl(remote);
});
