import "package:body_switch_flutter_trainer/core/di/providers.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";

import "../data/datasources/notification_remote_data_source.dart";
import "../data/datasources/notification_remote_data_source_impl.dart";
import "../data/repositories/notification_repository_impl.dart";
import "../domain/repositories/notification_repository.dart";

final notificationRemoteDataSourceProvider = Provider<NotificationRemoteDataSource>((ref) {
  final dio = ref.read(dioProvider);
  return NotificationRemoteDataSourceImpl(dio);
});

final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  final remote = ref.read(notificationRemoteDataSourceProvider);
  return NotificationRepositoryImpl(remote);
});
