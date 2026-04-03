import "package:body_switch_flutter_trainer/features/home/domain/entities/branch_entity.dart";
import "package:body_switch_flutter_trainer/features/home/presentation/providers/branch_notifier.dart";
import "package:body_switch_flutter_trainer/features/home/presentation/providers/lesson_calendar_notifier.dart";
import "package:body_switch_flutter_trainer/features/home/presentation/providers/selected_month_provider.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "home_state.dart";

final homeStateProvider = StateNotifierProvider<HomeStateNotifier, HomeState>(
  (ref) => HomeStateNotifier(),
);

class HomeStateNotifier extends StateNotifier<HomeState> {
  HomeStateNotifier() : super(HomeState.initial());

  // 오늘로 초기화 (AOS: branch 변경 시)
  resetToToday() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day); // 시간 제거
    state = state.copyWith(
      focusedDay: today,
      selectedDay: today,
    );
  }

  // 날짜 선택
  void selectDay(DateTime day) {
    state = state.copyWith(
      focusedDay: day,
      selectedDay: day,
    );
  }

  // 월 이동
  void changeMonth(DateTime newFocusedDay) {
    state = state.copyWith(
      focusedDay: DateTime(newFocusedDay.year, newFocusedDay.month, 1),
    );
  }

  // 월 변경 시 선택 날짜 보정
  void adjustSelectedDay(DateTime month) {
    final selected = state.selectedDay;
    if (selected == null) return;

    final lastDay = DateTime(month.year, month.month + 1, 0);

    final adjusted = DateTime(
      month.year,
      month.month,
      selected.day > lastDay.day ? lastDay.day : selected.day,
    );

    state = state.copyWith(
      focusedDay: adjusted,
      selectedDay: adjusted,
    );
  }

  void bindPolicies(Ref ref) {
    if (state.selectedDay == null) {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);

      state = state.copyWith(
        focusedDay: today,
        selectedDay: today,
      );
    }
    // branch -> month reset
    ref.listen<BranchEntity?>(selectedBranchProvider, (prev, next) {
      if (prev?.branchId == next?.branchId) return;
      if (next?.branchId == null) return;

      ref.read(homeStateProvider.notifier).resetToToday();

      final today = DateTime.now();
      ref.read(selectedMonthProvider.notifier).state = DateTime(today.year, today.month);
    });

    // month -> loadMonth
    ref.listen<DateTime>(selectedMonthProvider, (prev, next) {
      if (prev != null && prev.year == next.year && prev.month == next.month) {
        return;
      }

      final branchId = ref.read(selectedBranchProvider)?.branchId;
      if (branchId == null) return;

      ref.read(homeStateProvider.notifier).adjustSelectedDay(next);

      ref.read(lessonCalendarProvider.notifier).loadMonth(
            month: next,
            branchId: branchId,
          );
    });
  }
}
