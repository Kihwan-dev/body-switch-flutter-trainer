import "../../domain/entities/alarm_entity.dart";

class NotificationState {
  final bool isLoading;
  final String? error;
  final List<AlarmEntity> alarms;

  const NotificationState({
    required this.isLoading,
    required this.error,
    required this.alarms,
  });

  const NotificationState.initial()
      : isLoading = true,
        error = null,
        alarms = const [];

  NotificationState copyWith({
    bool? isLoading,
    String? error,
    List<AlarmEntity>? alarms,
  }) {
    return NotificationState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      alarms: alarms ?? this.alarms,
    );
  }
}
