// import "package:body_switch_flutter_trainer/features/home/domain/entities/lesson_calendar_entity.dart";
// import "package:flutter_riverpod/flutter_riverpod.dart";

// final homeViewModelProvider = AsyncNotifierProvider<HomeViewModel, HomeState>(
//   HomeViewModel.new,
// );

// class HomeState {
//   final AsyncValue<List<LessonCalendarEntity>> calendar;

//   const HomeState({
//     required this.calendar,
//   });

//   factory HomeState.initial() {
//     return const HomeState(
//       calendar: AsyncValue.data([]),
//     );
//   }

//   HomeState copyWith({
//     AsyncValue<List<LessonCalendarEntity>>? calendar,
//   }) {
//     return HomeState(
//       calendar: calendar ?? this.calendar,
//     );
//   }
// }

// class HomeViewModel extends AsyncNotifier<HomeState> {
//   @override
//   Future<HomeState> build() async {
//     return HomeState.initial();
//   }

//   void setCalendar(
//     AsyncValue<List<LessonCalendarEntity>> calendar,
//   ) {
//     final current = state.value ?? HomeState.initial();

//     state = AsyncValue.data(
//       current.copyWith(calendar: calendar),
//     );
//   }
// }
