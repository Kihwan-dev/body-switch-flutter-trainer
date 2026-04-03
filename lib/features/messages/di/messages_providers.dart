import "package:flutter_riverpod/flutter_riverpod.dart";

import "../../../core/network/network.dart";
import "../data/datasources/chat_remote_data_source.dart";
import "../data/datasources/chat_remote_data_source_impl.dart";
import "../data/repositories/chat_repository_impl.dart";
import "../domain/repositories/chat_repository.dart";

final chatRemoteDataSourceProvider = Provider<ChatRemoteDataSource>((ref) {
  return ChatRemoteDataSourceImpl(dio);
});

final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  final remote = ref.read(chatRemoteDataSourceProvider);
  return ChatRepositoryImpl(remote);
});
