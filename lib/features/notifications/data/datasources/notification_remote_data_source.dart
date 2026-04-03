import "../../domain/entities/alarm_entity.dart";

abstract interface class NotificationRemoteDataSource {
  Future<List<AlarmEntity>> fetchAlarms();
}
