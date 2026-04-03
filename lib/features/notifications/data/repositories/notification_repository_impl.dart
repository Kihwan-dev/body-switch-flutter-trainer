import "../../domain/entities/alarm_entity.dart";
import "../../domain/repositories/notification_repository.dart";
import "../datasources/notification_remote_data_source.dart";

class NotificationRepositoryImpl implements NotificationRepository {
  NotificationRepositoryImpl(this._remote);

  final NotificationRemoteDataSource _remote;

  @override
  Future<List<AlarmEntity>> fetchAlarms() => _remote.fetchAlarms();
}
