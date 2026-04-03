import 'package:body_switch_flutter_trainer/core/di/providers.dart';
import 'package:body_switch_flutter_trainer/core/presentation/main_screen.dart';
import 'package:body_switch_flutter_trainer/core/utils/app_dialogs.dart';
import 'package:body_switch_flutter_trainer/features/home/domain/entities/branch_entity.dart';
import 'package:body_switch_flutter_trainer/features/home/presentation/providers/home_policy_provider.dart';
import 'package:body_switch_flutter_trainer/features/home/presentation/providers/home_state.dart';
import 'package:body_switch_flutter_trainer/features/home/presentation/providers/home_state_notifier.dart';
import 'package:body_switch_flutter_trainer/features/home/presentation/providers/lesson_calendar_notifier.dart';
import 'package:body_switch_flutter_trainer/features/home/presentation/providers/selected_day_lessons_provider.dart';
import 'package:body_switch_flutter_trainer/features/home/presentation/providers/selected_month_provider.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/presentation/widgets/common_app_bar.dart';
import '../../domain/entities/lesson_calendar_entity.dart';
import '../providers/branch_notifier.dart';

const bool kEnableBranchSelectionUi = false;

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  bool _branchLoading = false;
  bool _calendarLoading = false;
  bool _loadingDialogShown = false;

  late final ProviderSubscription _branchSub;
  late final ProviderSubscription _calendarSub;

  late final ScrollController _pageScrollController;
  late final ProviderSubscription _homeStateSub;

  @override
  void initState() {
    super.initState();

    _pageScrollController = ScrollController();

    _homeStateSub = ref.listenManual<HomeState>(homeStateProvider, (prev, next) {
      final prevDay = prev?.selectedDay;
      final nextDay = next.selectedDay;

      final changed = prevDay?.year != nextDay?.year || prevDay?.month != nextDay?.month || prevDay?.day != nextDay?.day;

      if (!changed) return;

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (!_pageScrollController.hasClients) return;
        _pageScrollController.jumpTo(0);
      });
    });

    _branchSub = ref.listenManual<AsyncValue<List<BranchEntity>>>(branchProvider, (prev, next) {
      _branchLoading = next.isLoading;
      _syncLoadingDialog();

      next.whenOrNull(
        error: (e, _) {
          if (e is DioException && e.response?.statusCode == 500) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted) return;
              showAppMessageDialog(
                context,
                title: "서비스 오류입니다. 다시 시도하십시오!",
                confirmText: "확인",
              );
            });
          }
        },
      );
    });

    _calendarSub = ref.listenManual<bool>(lessonCalendarLoadingProvider, (prev, next) {
      _calendarLoading = next;
      _syncLoadingDialog();
    });
  }

  @override
  void dispose() {
    if (_loadingDialogShown) {
      _loadingDialogShown = false;
      hideAppLoadingDialog(context);
    }

    _homeStateSub.close();
    _pageScrollController.dispose();
    _branchSub.close();
    _calendarSub.close();
    super.dispose();
  }

  void _syncLoadingDialog() {
    final shouldShow = _branchLoading || _calendarLoading;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      if (shouldShow && !_loadingDialogShown) {
        _loadingDialogShown = true;
        showAppLoadingDialog(context);
        return;
      }

      if (!shouldShow && _loadingDialogShown) {
        _loadingDialogShown = false;
        hideAppLoadingDialog(context);
      }
    });
  }

  // 수업이 있는 날짜인지 확인
  bool _hasLessonOnDay(
    DateTime day,
    List<LessonCalendarEntity> monthLessons,
  ) {
    // debugPrint("[Calendar] checking day: $day");

    return monthLessons.any((e) {
      final classDate = e.classDate;
      if (classDate == null) return false;

      final parsed = DateTime.parse(classDate);

      return parsed.year == day.year && parsed.month == day.month && parsed.day == day.day && (e.classTimeInfoList?.isNotEmpty ?? false);
    });
  }

  bool _queued = false;

  @override
  Widget build(BuildContext context) {
    ref.watch(branchProvider); // branches fetch 트리거
    ref.watch(homePolicyBinderProvider); // 정책 리스너 설치

    final selectedIndex = ref.watch(selectedTabIndexProvider);
    final shouldRefreshOnce = ref.watch(postLoginHomeRefreshProvider);

    if (selectedIndex == 0 && shouldRefreshOnce && !_queued) {
      _queued = true;

      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;

        ref.read(postLoginHomeRefreshProvider.notifier).state = false;

        await _refreshHomeOnceAfterLogin();

        if (mounted) setState(() => _queued = false);
      });
    }

    return _buildScaffold(context, ref);
  }

  Future<void> _refreshHomeOnceAfterLogin() async {
    // 여기만 "홈에서 실제로 갱신해야 하는 provider"로 채우면 됨.
    // 예: branchProvider, lessonCalendarProvider 등

    // 예시1) invalidate 방식 (가장 단순)
    // ref.invalidate(branchProvider);
    // ref.invalidate(lessonCalendarProvider);

    // 예시2) notifier가 refresh 메서드가 있으면 await
    // await ref.read(branchProvider.notifier).refresh();
    // await ref.read(lessonCalendarProvider.notifier).refresh();
  }

  Widget _buildScaffold(BuildContext context, WidgetRef ref) {
    final selectedBranch = ref.watch(selectedBranchProvider);
    final branchName = selectedBranch?.branchName ?? "지점";
    final monthLessons = ref.watch(lessonCalendarProvider);
    final homeState = ref.watch(homeStateProvider);
    final lessons = ref.watch(selectedDayLessonsProvider);

    final isCalendarLoading = ref.watch(lessonCalendarLoadingProvider);
    final calendarError = ref.watch(lessonCalendarErrorProvider);

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: CommonAppBar(
        showNotification: true,
        onNotificationTap: () {
          context.push('/notification');
        },
        trailing: Container(
          height: 38,
          margin: const EdgeInsets.only(right: 6),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(30),
          ),
          child: Row(
            children: [
              IconButton(
                padding: EdgeInsets.zero,
                icon: Image.asset(
                  'assets/images/ic_face_auth.png',
                  width: 22,
                  height: 22,
                ),
                onPressed: () {
                  context.push('/face-auth-guide');
                },
              ),
            ],
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          final suppress = ref.read(homeSuppressBranchAutoReloadProvider.notifier);

          try {
            suppress.state = true;

            await ref.read(branchProvider.notifier).refreshAndSelectFirst();

            suppress.state = false;

            await reloadLessonCalendarByPolicy(ref.read);
          } finally {
            suppress.state = false;
          }
        },
        child: SingleChildScrollView(
          controller: _pageScrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 지점 선택
              InkWell(
                onTap: kEnableBranchSelectionUi
                    ? () {
                        // TODO: 지점 선택
                      }
                    : null,
                child: Container(
                  height: 48,
                  margin: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        branchName,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.black,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // 캘린더 영역
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
                child: _buildCalendar(ref, homeState, monthLessons),
              ),

              // 구분선
              Container(
                height: 10,
                margin: const EdgeInsets.only(top: 30),
                color: AppColors.colorF8,
              ),

              // 레슨 목록
              _buildLessonList(
                context,
                homeState,
                monthLessons,
                lessons,
                isCalendarLoading,
                calendarError,
              ),
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
      floatingActionButton: Container(
        width: 50,
        height: 50,
        child: FloatingActionButton(
          onPressed: () {
            context.push('/select-member');
          },
          backgroundColor: AppColors.primary,
          shape: const CircleBorder(),
          elevation: 2,
          child: SvgPicture.asset(
            'assets/icons/ic_plus.svg',
            width: 18,
            height: 18,
            colorFilter: ColorFilter.mode(AppColors.white, BlendMode.srcIn),
          ),
        ),
      ),
    );
  }

  Widget _buildCalendar(WidgetRef ref, HomeState homeState, List<LessonCalendarEntity> monthLessons) {
    return Column(
      children: [
        // 상단 헤더 (Today 버튼, 년/월, 화살표)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          child: Row(
            children: [
              // Today 버튼
              InkWell(
                onTap: () {
                  final now = DateTime.now();
                  final todayMonth = DateTime(now.year, now.month);

                  ref.read(homeStateProvider.notifier).resetToToday();

                  final currentMonth = ref.read(selectedMonthProvider);
                  final isSameMonth = currentMonth.year == todayMonth.year && currentMonth.month == todayMonth.month;

                  if (!isSameMonth) {
                    ref.read(selectedMonthProvider.notifier).state = todayMonth;
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    'TODAY',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.white,
                    ),
                  ),
                ),
              ),
              // 년/월 표시
              Expanded(
                child: Center(
                  child: Text(
                    DateFormat("yyyy.MM").format(homeState.focusedDay),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppColors.color4d,
                    ),
                  ),
                ),
              ),
              // 이전 달 버튼
              InkWell(
                onTap: () {
                  final current = ref.read(selectedMonthProvider);
                  final newMonth = DateTime(current.year, current.month - 1);
                  ref.read(selectedMonthProvider.notifier).state = newMonth;
                },
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: Transform.rotate(
                    angle: 3.14159, // 180도 회전
                    child: SvgPicture.asset(
                      'assets/icons/ic_right_arrow.svg',
                      width: 16,
                      height: 16,
                      colorFilter: ColorFilter.mode(AppColors.black, BlendMode.srcIn),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 20),
              // 다음 달 버튼
              InkWell(
                onTap: () {
                  final current = ref.read(selectedMonthProvider);
                  final newMonth = DateTime(current.year, current.month + 1);
                  ref.read(selectedMonthProvider.notifier).state = newMonth;
                },
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: SvgPicture.asset(
                    'assets/icons/ic_right_arrow.svg',
                    width: 16,
                    height: 16,
                    colorFilter: ColorFilter.mode(AppColors.black, BlendMode.srcIn),
                  ),
                ),
              ),
            ],
          ),
        ),

        // 요일 헤더
        Padding(
          padding: const EdgeInsets.only(top: 14),
          child: Row(
            children: [
              _buildWeekDayHeader('일', AppColors.redLight),
              _buildWeekDayHeader('월', AppColors.black),
              _buildWeekDayHeader('화', AppColors.black),
              _buildWeekDayHeader('수', AppColors.black),
              _buildWeekDayHeader('목', AppColors.black),
              _buildWeekDayHeader('금', AppColors.black),
              _buildWeekDayHeader('토', AppColors.blueD4),
            ],
          ),
        ),

        // 캘린더
        TableCalendar(
          key: ValueKey(DateTime(homeState.focusedDay.year, homeState.focusedDay.month).toString()),
          firstDay: DateTime.utc(2020, 1, 1),
          lastDay: DateTime.utc(2030, 12, 31),
          focusedDay: homeState.focusedDay,
          selectedDayPredicate: (day) => isSameDay(homeState.selectedDay, day),
          calendarFormat: homeState.calendarFormat,
          startingDayOfWeek: StartingDayOfWeek.sunday,
          headerVisible: false,
          daysOfWeekVisible: false,
          rowHeight: 48,
          onDaySelected: (selectedDay, focusedDay) {
            final isOutside = selectedDay.year != homeState.focusedDay.year || selectedDay.month != homeState.focusedDay.month;

            if (isOutside) return;

            ref.read(homeStateProvider.notifier).selectDay(selectedDay);
          },
          onPageChanged: (focusedDay) {
            ref.read(selectedMonthProvider.notifier).state = DateTime(focusedDay.year, focusedDay.month);
          },
          enabledDayPredicate: (day) {
            return day.year == homeState.focusedDay.year && day.month == homeState.focusedDay.month;
          },
          calendarStyle: CalendarStyle(
            outsideDaysVisible: true,
            defaultTextStyle: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: AppColors.black,
            ),
            weekendTextStyle: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: AppColors.black,
            ),
            selectedDecoration: BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            selectedTextStyle: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.white,
            ),
            todayDecoration: BoxDecoration(
              color: Colors.transparent,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.primary, width: 2),
            ),
            todayTextStyle: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
            outsideTextStyle: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: AppColors.color94,
            ),
            markerDecoration: BoxDecoration(
              color: AppColors.blueE0,
              shape: BoxShape.circle,
            ),
          ),
          calendarBuilders: CalendarBuilders(
            // 날짜 아래 점 표시 (수업이 있는 날)
            markerBuilder: (context, day, events) {
              if (_hasLessonOnDay(day, monthLessons)) {
                return Positioned(
                  bottom: 4,
                  child: Container(
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      color: AppColors.blueE0,
                      shape: BoxShape.circle,
                    ),
                  ),
                );
              }
              return null;
            },
          ),
        ),
      ],
    );
  }

  Widget _buildWeekDayHeader(String day, Color color) {
    return Expanded(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Text(
            day,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: color,
            ),
          ),
        ),
      ),
    );
  }

  // 레슨 리스트 빌더
  Widget _buildLessonList(
    BuildContext context,
    HomeState homeState,
    List<LessonCalendarEntity> monthLessons,
    List<ClassTimeInfoEntity> lessons,
    bool isLoading,
    String? error,
  ) {
    if (error != null && monthLessons.isEmpty) {
      return const SizedBox.shrink();
    }

    if (monthLessons.isEmpty) {
      if (isLoading) {
        return const SizedBox.shrink();
      }

      return Padding(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: Text(
            "이번 달 수업이 없습니다.",
            style: TextStyle(fontSize: 16, color: AppColors.color94),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 날짜 헤더
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
          child: Text(
            _getDateHeaderText(homeState.selectedDay),
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.black,
            ),
          ),
        ),
        // 레슨 카드 리스트
        ...lessons.map((lesson) => _buildLessonCard(context, lesson)),
      ],
    );
  }

  // 날짜 헤더 텍스트 생성 (예: "1.2 금")
  String _getDateHeaderText(DateTime? selectedDay) {
    if (selectedDay == null) return "";

    final month = selectedDay.month;
    final day = selectedDay.day;
    final weekday = _getWeekdayKorean(selectedDay.weekday);

    return "$month.$day $weekday";
  }

  // 요일을 한글로 변환
  String _getWeekdayKorean(int weekday) {
    switch (weekday) {
      case DateTime.monday:
        return '월';
      case DateTime.tuesday:
        return '화';
      case DateTime.wednesday:
        return '수';
      case DateTime.thursday:
        return '목';
      case DateTime.friday:
        return '금';
      case DateTime.saturday:
        return '토';
      case DateTime.sunday:
        return '일';
      default:
        return '';
    }
  }

  // 레슨 카드
  Widget _buildLessonCard(BuildContext context, ClassTimeInfoEntity lesson) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.colorE8, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 시간 및 상세보기 버튼
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _formatTimeRange(lesson.startTime, lesson.endTime),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: AppColors.color4d,
                ),
              ),
              InkWell(
                onTap: () {
                  final lessonId = lesson.id;
                  if (lessonId == null) return;
                  context.pushNamed(
                    "lesson-detail",
                    pathParameters: {"lessonId": "${lesson.id}"},
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: Text(
                    '상세보기',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: AppColors.color4d,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // 수업 이름
          Text(
            lesson.className ?? '',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: AppColors.black,
            ),
          ),
          const SizedBox(height: 4),
          // 상세 정보
          Text(
            '${lesson.classType ?? ''} | ${lesson.exerciseRoomName ?? ''} [${lesson.branchName ?? ''}] | 개인레슨A',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: AppColors.color94,
            ),
          ),
          const SizedBox(height: 4),
          // 예약/정원 정보
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: "예약 ${lesson.currentMemberCount ?? 0}명",
                  style: TextStyle(color: AppColors.blueE0, fontWeight: FontWeight.w500),
                ),
                const TextSpan(
                  text: " | ",
                  style: TextStyle(color: AppColors.color94, fontWeight: FontWeight.w500),
                ),
                TextSpan(
                  text: "정원 ${lesson.maxMemberCount ?? 0}명",
                  style: const TextStyle(color: AppColors.color94, fontWeight: FontWeight.w500),
                ),
              ],
            ),
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }

  // 시간 포맷 변환 (12:00 ~ 12:50 -> 오전 12:00 ~ 오후 12:50)
  String _formatTimeRange(String? startTime, String? endTime) {
    if (startTime == null || endTime == null) return '';

    String formatTime(String time) {
      final parts = time.split(':');
      if (parts.length != 2) return time;

      int hour = int.tryParse(parts[0]) ?? 0;
      final minute = parts[1];

      String period;
      if (hour < 12) {
        period = '오전';
      } else {
        period = '오후';
        if (hour > 12) hour -= 12;
      }

      if (hour == 0) hour = 12;

      return '$period $hour:$minute';
    }

    return '${formatTime(startTime)} ~ ${formatTime(endTime)}';
  }
}
