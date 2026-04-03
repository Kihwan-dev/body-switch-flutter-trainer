import "../entities/alarm_entity.dart";

abstract interface class NotificationRepository {
  Future<List<AlarmEntity>> fetchAlarms();
}
