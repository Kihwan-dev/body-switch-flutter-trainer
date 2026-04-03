import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/theme/app_colors.dart';

/// 예약일 선택을 위한 커스텀 달력 BottomSheet
void showCustomCalendarBottomSheet({
  required BuildContext context,
  DateTime? initialDate,
  required Function(DateTime) onDateSelected,
}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => CustomCalendarBottomSheet(
      initialDate: initialDate,
      onDateSelected: onDateSelected,
    ),
  );
}

class CustomCalendarBottomSheet extends StatefulWidget {
  final DateTime? initialDate;
  final Function(DateTime) onDateSelected;

  const CustomCalendarBottomSheet({
    super.key,
    this.initialDate,
    required this.onDateSelected,
  });

  @override
  State<CustomCalendarBottomSheet> createState() =>
      _CustomCalendarBottomSheetState();
}

class _CustomCalendarBottomSheetState extends State<CustomCalendarBottomSheet> {
  late DateTime _currentMonth;
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.initialDate ?? DateTime.now();
    _currentMonth = DateTime(_selectedDate!.year, _selectedDate!.month, 1);
  }

  // 해당 월의 날짜들을 가져오기
  List<DateTime?> _getDaysInMonth(DateTime month) {
    final firstDay = DateTime(month.year, month.month, 1);
    final lastDay = DateTime(month.year, month.month + 1, 0);

    // 첫 번째 날의 요일 (일요일 = 0)
    final firstWeekday = firstDay.weekday % 7; // DateTime.weekday는 월요일=1, 일요일=7

    final days = <DateTime?>[];

    // 이전 달의 빈 칸 추가
    for (var i = 0; i < firstWeekday; i++) {
      days.add(null);
    }

    // 현재 달의 날짜 추가
    for (var i = 1; i <= lastDay.day; i++) {
      days.add(DateTime(month.year, month.month, i));
    }

    return days;
  }

  // 이전 달로 이동
  void _previousMonth() {
    setState(() {
      _currentMonth = DateTime(_currentMonth.year, _currentMonth.month - 1, 1);
    });
  }

  // 다음 달로 이동
  void _nextMonth() {
    setState(() {
      _currentMonth = DateTime(_currentMonth.year, _currentMonth.month + 1, 1);
    });
  }

  // 오늘로 이동
  void _goToToday() {
    setState(() {
      final today = DateTime.now();
      _currentMonth = DateTime(today.year, today.month, 1);
      _selectedDate = today;
    });
  }

  // 날짜 포맷 (2022.01)
  String _formatMonth(DateTime date) {
    return '${date.year}.${date.month.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final days = _getDaysInMonth(_currentMonth);

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 30, 16, 10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 헤더: Today 버튼 + 월/년도 + 이전/다음 버튼
          Row(
            children: [
              // Today 버튼
              GestureDetector(
                onTap: _goToToday,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: const Text(
                    'TODAY',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.white,
                    ),
                  ),
                ),
              ),
              // 월/년도 표시
              Expanded(
                child: Center(
                  child: Text(
                    _formatMonth(_currentMonth),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppColors.black,
                    ),
                  ),
                ),
              ),
              // 이전 버튼
              GestureDetector(
                onTap: _previousMonth,
                child: Container(
                  width: 24,
                  height: 24,
                  alignment: Alignment.center,
                  child: Transform.rotate(
                    angle: 3.14159, // 180도 회전
                    child: SvgPicture.asset(
                      'assets/icons/ic_right_arrow.svg',
                      width: 24,
                      height: 24,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              // 다음 버튼
              GestureDetector(
                onTap: _nextMonth,
                child: Container(
                  width: 24,
                  height: 24,
                  alignment: Alignment.center,
                  child: SvgPicture.asset(
                    'assets/icons/ic_right_arrow.svg',
                    width: 24,
                    height: 24,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          // 요일 헤더
          Row(
            children: [
              _buildWeekdayHeader('일', AppColors.red6b),
              _buildWeekdayHeader('월', AppColors.black),
              _buildWeekdayHeader('화', AppColors.black),
              _buildWeekdayHeader('수', AppColors.black),
              _buildWeekdayHeader('목', AppColors.black),
              _buildWeekdayHeader('금', AppColors.black),
              _buildWeekdayHeader('토', AppColors.blueD4),
            ],
          ),
          // 날짜 그리드
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              childAspectRatio: 1.0,
            ),
            itemCount: days.length,
            itemBuilder: (context, index) {
              final date = days[index];
              if (date == null) {
                return const SizedBox.shrink();
              }

              final isSelected = _selectedDate != null &&
                  date.year == _selectedDate!.year &&
                  date.month == _selectedDate!.month &&
                  date.day == _selectedDate!.day;

              final isToday = date.year == DateTime.now().year &&
                  date.month == DateTime.now().month &&
                  date.day == DateTime.now().day;

              return _buildDayCell(date, isSelected, isToday);
            },
          ),
          const SizedBox(height: 16),
          // 확인 버튼
          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton(
              onPressed: () {
                if (_selectedDate != null) {
                  widget.onDateSelected(_selectedDate!);
                  Navigator.pop(context);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                elevation: 0,
              ),
              child: const Text(
                '확인',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 요일 헤더 빌드
  Widget _buildWeekdayHeader(String label, Color color) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: color,
          ),
        ),
      ),
    );
  }

  // 날짜 셀 빌드
  Widget _buildDayCell(DateTime date, bool isSelected, bool isToday) {
    // 요일에 따른 텍스트 색상 (일요일=빨강, 토요일=파랑, 나머지=검정)
    Color textColor = AppColors.black;
    final weekday = date.weekday % 7; // 일요일 = 0
    if (weekday == 0) {
      textColor = AppColors.red6b; // 일요일
    } else if (weekday == 6) {
      textColor = AppColors.blueD4; // 토요일
    }

    // 선택된 날짜의 경우 흰색 텍스트
    if (isSelected) {
      textColor = AppColors.white;
    }

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedDate = date;
        });
      },
      child: Container(
        padding: const EdgeInsets.only(top: 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 날짜 숫자
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primary
                    : (isToday ? AppColors.colorF1 : AppColors.white),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(
                  color: isToday && !isSelected
                      ? AppColors.primary
                      : AppColors.white,
                  width: 2,
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                date.day.toString(),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: textColor,
                ),
              ),
            ),
            const SizedBox(height: 3),
            // 이벤트 마커 (점)
            // TODO: 실제 이벤트 데이터와 연동
            Container(
              width: 5,
              height: 5,
              decoration: const BoxDecoration(
                color: Colors.transparent, // 임시로 투명 처리
                // color: AppColors.blueD4, // 이벤트가 있을 경우
              ),
            ),
          ],
        ),
      ),
    );
  }
}
