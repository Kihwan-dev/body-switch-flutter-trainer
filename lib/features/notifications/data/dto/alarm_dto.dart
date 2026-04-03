import '../../domain/entities/alarm_entity.dart';

// Alarm DTO - 알림 API 응답 데이터 모델
class AlarmDto {
  final int alarmId; // 알림 ID
  final String title; // 알림 제목
  final String message; // 알림 내용
  final String receivedDate; // 수신 날짜

  const AlarmDto({
    required this.alarmId,
    required this.title,
    required this.message,
    required this.receivedDate,
  });

  factory AlarmDto.fromJson(Map<String, dynamic> json) {
    return AlarmDto(
      alarmId: json['alarmId'] as int,
      title: json['title'] as String,
      message: json['message'] as String,
      receivedDate: json['receivedDate'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'alarmId': alarmId,
      'title': title,
      'message': message,
      'receivedDate': receivedDate,
    };
  }

  // DTO를 Entity로 변환
  AlarmEntity toEntity() {
    return AlarmEntity(
      alarmId: alarmId,
      title: title,
      message: message,
      receivedDate: receivedDate,
    );
  }
}

