import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:intl/intl.dart";

import "../../domain/entities/lesson_calendar_entity.dart";
import "home_state_notifier.dart";
import "lesson_calendar_notifier.dart";

final selectedDayLessonsProvider = Provider<List<ClassTimeInfoEntity>>((ref) {
  final selectedDay = ref.watch(homeStateProvider.select((s) => s.selectedDay));
  final monthLessons = ref.watch(lessonCalendarProvider);

  if (selectedDay == null) return const <ClassTimeInfoEntity>[];

  final selectedDateStr = DateFormat("yyyy-MM-dd").format(selectedDay);

  final dayEntities = monthLessons.where((e) => e.classDate == selectedDateStr);

  return dayEntities.expand((e) => e.classTimeInfoList ?? const <ClassTimeInfoEntity>[]).toList();
});
