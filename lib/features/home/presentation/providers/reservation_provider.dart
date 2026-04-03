import "package:flutter_riverpod/flutter_riverpod.dart";
import "reservation_notifier.dart";
import "reservation_state.dart";

final reservationProvider = StateNotifierProvider<ReservationNotifier, ReservationState>(
  (ref) => ReservationNotifier(ref),
);
