import "package:flutter_riverpod/flutter_riverpod.dart";

import "../../domain/entities/branch_entity.dart";
import "branch_notifier.dart";
import "home_state_notifier.dart";
import "lesson_calendar_notifier.dart";
import "selected_month_provider.dart";

final homeSuppressBranchAutoReloadProvider = StateProvider<bool>((ref) => false);

final homeInitializedProvider = StateProvider<bool>((ref) => false);

typedef Reader = T Function<T>(ProviderListenable<T> provider);

bool _isSameYearMonth(DateTime? a, DateTime b) {
  if (a == null) return false;
  return a.year == b.year && a.month == b.month;
}

Future<void> reloadLessonCalendarByPolicy(Reader read) async {
  final branchId = read(selectedBranchProvider)?.branchId;
  if (branchId == null) return;

  final month = read(selectedMonthProvider);

  await read(lessonCalendarProvider.notifier).loadMonth(
    month: month,
    branchId: branchId,
  );
}

final homePolicyBinderProvider = Provider<void>((ref) {
  ref.listen<BranchEntity?>(selectedBranchProvider, (prev, next) {
    if (ref.read(homeSuppressBranchAutoReloadProvider)) return;

    final prevId = prev?.branchId;
    final nextId = next?.branchId;
    if (prevId == nextId) return;
    if (nextId == null) return;

    reloadLessonCalendarByPolicy(ref.read);
  });

  ref.listen<DateTime>(selectedMonthProvider, (prev, next) {
    if (_isSameYearMonth(prev, next)) return;

    final branchId = ref.read(selectedBranchProvider)?.branchId;
    if (branchId == null) return;

    ref.read(homeStateProvider.notifier).adjustSelectedDay(next);

    ref.read(lessonCalendarProvider.notifier).loadMonth(
          month: next,
          branchId: branchId,
        );
  });
});
