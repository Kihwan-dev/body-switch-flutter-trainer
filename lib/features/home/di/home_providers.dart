import "package:flutter_riverpod/flutter_riverpod.dart";

import "../../../core/network/network.dart";
import "../data/datasources/home_remote_data_source_impl.dart";
import "../data/repositories/home_repository_impl.dart";
import "../domain/repositories/home_repository.dart";

final homeRemoteDataSourceProvider = Provider<HomeRemoteDataSourceImpl>((ref) {
  return HomeRemoteDataSourceImpl(dio);
});

final homeRepositoryProvider = Provider<HomeRepository>((ref) {
  final remote = ref.read(homeRemoteDataSourceProvider);
  return HomeRepositoryImpl(remote);
});
