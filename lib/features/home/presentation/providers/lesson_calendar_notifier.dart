import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:intl/intl.dart";

import "../../domain/entities/lesson_calendar_entity.dart";
import "../../di/home_providers.dart";

final lessonCalendarProvider = StateNotifierProvider<LessonCalendarNotifier, List<LessonCalendarEntity>>(
  (ref) => LessonCalendarNotifier(ref),
);
final lessonCalendarLoadingProvider = StateProvider<bool>((ref) => false);
final lessonCalendarErrorProvider = StateProvider<String?>((ref) => null);

class LessonCalendarNotifier extends StateNotifier<List<LessonCalendarEntity>> {
  LessonCalendarNotifier(this.ref) : super(const []);

  final Ref ref;

  Future<void> loadMonth({
    required DateTime month,
    required int branchId,
  }) async {
    ref.read(lessonCalendarLoadingProvider.notifier).state = true;
    ref.read(lessonCalendarErrorProvider.notifier).state = null;

    try {
      final repo = ref.read(homeRepositoryProvider);

      final from = DateTime(month.year, month.month, 1);
      final to = DateTime(month.year, month.month + 1, 0);

      final fromStr = DateFormat("yyyy-MM-dd").format(from);
      final toStr = DateFormat("yyyy-MM-dd").format(to);

      final result = await repo.fetchLessonCalendar(
        branchId: branchId,
        classDateFrom: fromStr,
        classDateTo: toStr,
      );

      state = result;

      ref.read(lessonCalendarLoadingProvider.notifier).state = false;
    } catch (e, st) {
      debugPrint("[Calendar] loadMonth error: $e");
      debugPrintStack(stackTrace: st);

      ref.read(lessonCalendarErrorProvider.notifier).state = "$e";
      ref.read(lessonCalendarLoadingProvider.notifier).state = false;
    }
  }
}
