import '../features/home/domain/entities/lesson_calendar_entity.dart';

/// ⚠️ UI 개발용 임시 Mock 데이터 (API 연동 시 삭제 예정)
///
/// 안드로이드 로직 동일:
/// - 월 단위 전체 데이터(monthLessons)
/// - 날짜 선택 시 day만 필터링(filteredLessonsForSelectedDate)
/// - dot 표시용: 수업 있는 날짜 목록(lessonDaysInMonth)
class CalendarMock {
  /// 1) 월 단위 전체 수업 목록 (lessonsData 역할)
  ///
  /// 예: 2026-01 한 달치
  static final List<ClassTimeInfoEntity> monthLessons = [
    // 1/8
    ClassTimeInfoEntity(
      id: 1001,
      className: 'PT 레슨',
      exerciseRoomName: '센터리얼 필라테스',
      memberName: '조용민',
      classType: '개인 레슨',
      branchName: '옥수점',
      duration: 50,
      classDate: '2026-01-08',
      startTime: '10:00',
      endTime: '10:50',
      currentMemberCount: 1,
      maxMemberCount: 1,
    ),
    ClassTimeInfoEntity(
      id: 1002,
      className: '필라테스',
      exerciseRoomName: '센터리얼 필라테스',
      memberName: '박수진',
      classType: '개인 레슨',
      branchName: '옥수점',
      duration: 50,
      classDate: '2026-01-08',
      startTime: '11:00',
      endTime: '11:50',
      currentMemberCount: 1,
      maxMemberCount: 1,
    ),

    // 1/09
    ClassTimeInfoEntity(
      id: 1003,
      className: 'PT 레슨',
      exerciseRoomName: '센터리얼 필라테스',
      memberName: '엄윤호',
      classType: '개인 레슨',
      branchName: '옥수점',
      duration: 50,
      classDate: '2026-01-09',
      startTime: '09:30',
      endTime: '10:20',
      currentMemberCount: 1,
      maxMemberCount: 1,
    ),

    // 1/12
    ClassTimeInfoEntity(
      id: 1004,
      className: '재활 레슨',
      exerciseRoomName: '센터리얼 필라테스',
      memberName: '정의진',
      classType: '개인 레슨',
      branchName: '옥수점',
      duration: 50,
      classDate: '2026-01-12',
      startTime: '14:00',
      endTime: '14:50',
      currentMemberCount: 1,
      maxMemberCount: 1,
    ),
    ClassTimeInfoEntity(
      id: 1005,
      className: 'PT 레슨',
      exerciseRoomName: '센터리얼 필라테스',
      memberName: '김하은',
      classType: '개인 레슨',
      branchName: '옥수점',
      duration: 50,
      classDate: '2026-01-12',
      startTime: '15:00',
      endTime: '15:50',
      currentMemberCount: 1,
      maxMemberCount: 1,
    ),

    // 1/20
    ClassTimeInfoEntity(
      id: 1006,
      className: '그룹 레슨',
      exerciseRoomName: '센터리얼 필라테스',
      memberName: '최민준',
      classType: '그룹 레슨',
      branchName: '옥수점',
      duration: 50,
      classDate: '2026-01-20',
      startTime: '18:00',
      endTime: '18:50',
      currentMemberCount: 3,
      maxMemberCount: 5,
    ),
  ];

  /// 2) 선택한 날짜에 해당하는 수업만 필터링 (lessonsFilterData 역할)
  /// 안드로이드처럼 "dayOfMonth"만 비교하는 방식과 동일하게 구현
  static List<ClassTimeInfoEntity> filterBySelectedDate({
    required DateTime selectedDate,
    required List<ClassTimeInfoEntity> monthLessons,
  }) {
    final selectedDay = selectedDate.day;

    return monthLessons.where((lesson) {
      if (lesson.classDate == null) return false;
      final date = DateTime.parse(lesson.classDate!);
      return date.day == selectedDay;
    }).toList();
  }

  /// 3) dot 표시용: 수업이 존재하는 날짜 목록
  /// (캘린더에서 점 찍는 용도)
  static Set<int> lessonDaysInMonth(List<ClassTimeInfoEntity> monthLessons) {
    return monthLessons
        .where((e) => e.classDate != null)
        .map((e) => DateTime.parse(e.classDate!).day)
        .toSet();
  }

  /// 4) (옵션) 날짜별로 그룹핑해서 섹션 리스트 만들고 싶을 때
  /// ex) 1/8 섹션에 2개, 1/12 섹션에 2개 ...
  static Map<DateTime, List<ClassTimeInfoEntity>> groupByDate(
    List<ClassTimeInfoEntity> lessons,
  ) {
    final Map<DateTime, List<ClassTimeInfoEntity>> map = {};

    for (final lesson in lessons) {
      if (lesson.classDate == null) continue;
      final d = DateTime.parse(lesson.classDate!);
      final key = DateTime(d.year, d.month, d.day);

      map.putIfAbsent(key, () => []);
      map[key]!.add(lesson);
    }

    return map;
  }
}
