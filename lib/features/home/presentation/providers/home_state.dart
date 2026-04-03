import "package:table_calendar/table_calendar.dart";

class HomeState {
  final DateTime focusedDay;
  final DateTime? selectedDay;
  final CalendarFormat calendarFormat;

  const HomeState({
    required this.focusedDay,
    required this.selectedDay,
    required this.calendarFormat,
  });

  factory HomeState.initial() {
    final today = DateTime.now();
    return HomeState(
      focusedDay: today,
      selectedDay: today,
      calendarFormat: CalendarFormat.month,
    );
  }

  HomeState copyWith({
    DateTime? focusedDay,
    DateTime? selectedDay,
    CalendarFormat? calendarFormat,
  }) {
    return HomeState(
      focusedDay: focusedDay ?? this.focusedDay,
      selectedDay: selectedDay ?? this.selectedDay,
      calendarFormat: calendarFormat ?? this.calendarFormat,
    );
  }
}
