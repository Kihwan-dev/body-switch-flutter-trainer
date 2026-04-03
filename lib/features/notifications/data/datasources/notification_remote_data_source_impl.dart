import "package:dio/dio.dart";

import "../../domain/entities/alarm_entity.dart";
import "../dto/alarm_dto.dart";
import "notification_remote_data_source.dart";

class NotificationRemoteDataSourceImpl implements NotificationRemoteDataSource {
  NotificationRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<List<AlarmEntity>> fetchAlarms() async {
    final res = await _dio.get("/trainer/api/v1/alarms/alarms");
    final list = (res.data as List).cast<Map<String, dynamic>>();
    return list.map((json) => AlarmDto.fromJson(json).toEntity()).toList();
  }
}
