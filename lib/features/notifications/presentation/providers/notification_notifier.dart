import "package:flutter_riverpod/flutter_riverpod.dart";

import "../../di/notification_providers.dart";
import "../../domain/repositories/notification_repository.dart";
import "notification_state.dart";

class NotificationNotifier extends StateNotifier<NotificationState> {
  NotificationNotifier(this.ref) : super(const NotificationState.initial()) {
    Future.microtask(fetch);
  }

  final Ref ref;
  late final NotificationRepository _repo = ref.read(notificationRepositoryProvider);

  Future<void> fetch() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final alarms = await _repo.fetchAlarms();
      state = state.copyWith(isLoading: false, alarms: alarms);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}
