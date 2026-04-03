import 'package:body_switch_flutter_trainer/core/utils/app_dialogs.dart';
import 'package:body_switch_flutter_trainer/core/utils/app_toast.dart';
import 'package:body_switch_flutter_trainer/core/utils/error_dialogs.dart';
import 'package:body_switch_flutter_trainer/features/home/domain/entities/lesson_detail_entity.dart';
import 'package:body_switch_flutter_trainer/features/home/presentation/providers/lesson_detail_provider.dart';
import 'package:body_switch_flutter_trainer/features/home/presentation/widgets/lesson_member_card.dart';
import 'package:body_switch_flutter_trainer/features/members/presentation/routes/member_detail_route_args.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import "package:body_switch_flutter_trainer/core/presentation/widgets/bs_top_bar.dart";
import '../../../../core/theme/app_colors.dart';
import '../widgets/time_picker_bottom_sheet.dart';

class LessonDetailPage extends ConsumerStatefulWidget {
  final int lessonId;

  const LessonDetailPage({
    super.key,
    required this.lessonId,
  });

  @override
  ConsumerState<LessonDetailPage> createState() => _LessonDetailPageState();
}

class _LessonDetailPageState extends ConsumerState<LessonDetailPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _startTime = '09:00'; // 초기 시작 시간 (24시간 형식)
  String _endTime = '09:50'; // 초기 종료 시간 (24시간 형식)

  bool _timeInitialized = false; // 한 번만 주입
  bool _isChangingTime = false; // 중복 방지

  bool _didShowLoadErrorDialog = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);

    _tabController.addListener(() {
      if (!mounted) return;
      if (_tabController.indexIsChanging) {
        setState(() {});
      }
    });

    Future.microtask(() async {
      await ref.read(lessonDetailProvider(widget.lessonId).notifier).refresh();
    });
  }

  // 24시간 형식 시간을 오전/오후 형식으로 변환
  String _formatTime(String time24) {
    final parts = time24.split(':');
    if (parts.length != 2) return time24;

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

  Future<void> _applyTimeChange({
    required int lessonId,
    required String selectedTime,
  }) async {
    if (_isChangingTime) return;
    debugPrint("[TIME] request lessonId=${widget.lessonId} selected=$selectedTime");

    final prevStart = _startTime;
    final prevEnd = _endTime;

    setState(() {
      _isChangingTime = true;

      _startTime = selectedTime;

      final parts = selectedTime.split(":");
      if (parts.length == 2) {
        final hour = int.tryParse(parts[0]) ?? 0;
        final minute = int.tryParse(parts[1]) ?? 0;

        final totalMinutes = hour * 60 + minute + 50;
        final endHour = (totalMinutes ~/ 60) % 24;
        final endMinute = totalMinutes % 60;

        _endTime = "${endHour.toString().padLeft(2, "0")}:${endMinute.toString().padLeft(2, "0")}";
      }
    });

    try {
      await ref.read(lessonDetailProvider(lessonId).notifier).changeClassTime(
            startTime: selectedTime,
          );

      if (!mounted) return;

      // await ref.read(lessonDetailProvider(lessonId).notifier).refresh();

      setState(() {
        _timeInitialized = false;
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("시간이 $_startTime ~ $_endTime 로 변경되었습니다."),
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _startTime = prevStart;
        _endTime = prevEnd;
      });

      String message = "시간 변경 실패";
      if (e is DioException) {
        final data = e.response?.data;
        final serverMsg = (data is Map) ? data["message"]?.toString() : null;
        if (serverMsg != null && serverMsg.isNotEmpty) {
          if (serverMsg.contains("employee.cannot.update.course.class")) {
            message = "이 수업은 시간 변경이 불가능합니다.";
          } else {
            message = serverMsg;
          }
        }
      } else {
        message = "시간 변경 실패: $e";
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(seconds: 2),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isChangingTime = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lessonId = widget.lessonId;

    final detailAsync = ref.watch(lessonDetailProvider(lessonId));

    return detailAsync.when(
      loading: () => _buildScaffoldLoading(context),
      error: (e, _) => _buildScaffoldError(context, e),
      data: (detail) => _buildScaffoldData(context, detail),
    );
  }

  Widget _buildScaffoldLoading(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: _buildAppBar(context),
      body: const Center(child: CircularProgressIndicator()),
    );
  }

  Widget _buildScaffoldError(BuildContext context, Object e) {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (_didShowLoadErrorDialog) return;
      _didShowLoadErrorDialog = true;

      await showLessonDetailLoadErrorDialog(context);

      if (!mounted) return;

      if (context.canPop()) {
        context.pop();
        return;
      }

      BsTopBar.goHome(context, ref);
    });

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: _buildAppBar(context),
      body: const SizedBox.shrink(),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return const BsTopBar(title: "일정 상세");
  }

  String _formatDotDate(String? yyyyMMdd) {
    if (yyyyMMdd == null || yyyyMMdd.isEmpty) return "";
    final dt = DateTime.tryParse(yyyyMMdd);
    if (dt == null) return yyyyMMdd;

    final mm = dt.month.toString().padLeft(2, "0");
    final dd = dt.day.toString().padLeft(2, "0");
    return "${dt.year}.$mm.$dd";
  }

  String _normalizeTime(String? v) {
    if (v == null || v.isEmpty) return "";
    return v.length >= 5 ? v.substring(0, 5) : v;
  }

  Widget _buildScaffoldData(BuildContext context, LessonDetailEntity detail) {
    // AOS처럼 members 상태 분리
    final reserved = detail.members.where((m) => m.reservationStatus == "RESERVED").toList();
    final attended = detail.members.where((m) => m.reservationStatus == "ATTENDED").toList();
    final absent = detail.members.where((m) => m.reservationStatus == "ABSENT").toList();

    final currentMembers = switch (_tabController.index) {
      0 => reserved,
      1 => attended,
      2 => absent,
      _ => reserved,
    };

    if (!_timeInitialized) {
      final s = _normalizeTime(detail.startTime);
      final e = _normalizeTime(detail.endTime);

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        setState(() {
          if (s.isNotEmpty) _startTime = s;
          if (e.isNotEmpty) _endTime = e;
          _timeInitialized = true;
        });
      });
    }
    final start = _startTime;
    final end = _endTime;

    final canChangeTime = detail.classType == "PRIVATE_LESSON";
    final canCancelLesson = detail.classType != "PRIVATE_LESSON";

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: _buildAppBar(context),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 레슨 정보
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 30, 16, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "${detail.classType ?? ""} | ${detail.branchName ?? ""} [${detail.exerciseRoomName ?? ""}]",
                          style: TextStyle(fontSize: 14, color: AppColors.primary, fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          detail.memberName ?? "",
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.black),
                        ),
                        const SizedBox(height: 18),
                        _buildInfoRow("예약일", _formatDotDate(detail.classDate)),
                        const SizedBox(height: 15),
                        Row(
                          children: [
                            const Text(
                              "예약시간",
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.black),
                            ),
                            const Spacer(),
                            Text(
                              "${_formatTime(start)} ~ ${_formatTime(end)}",
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.redLight),
                            ),
                            if (canChangeTime) ...[
                              const SizedBox(width: 8),
                              AbsorbPointer(
                                absorbing: _isChangingTime,
                                child: Opacity(
                                  opacity: _isChangingTime ? 0.5 : 1,
                                  child: GestureDetector(
                                    onTap: () {
                                      showTimePickerBottomSheet(
                                        context: context,
                                        title: "변경 시간 선택",
                                        initialTime: _startTime,
                                        onTimeSelected: (selectedTime) {
                                          if (!mounted) return;
                                          _applyTimeChange(
                                            lessonId: widget.lessonId,
                                            selectedTime: selectedTime,
                                          );
                                        },
                                      );
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: AppColors.primary,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        "시간 변경",
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 15),
                        _buildInfoRow("강의실", detail.exerciseRoomName ?? ""),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),

                  // 구분선
                  Container(height: 10, color: AppColors.colorF8),

                  // 메모
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 30, 16, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          '메모',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.black),
                        ),
                        const SizedBox(height: 10),
                        InkWell(
                          onTap: () async {
                            final result = await context.push(
                              "/lesson-memo/${widget.lessonId}",
                              extra: {"memo": detail.memo ?? ""},
                            );

                            if (result == true) {
                              await ref.read(lessonDetailProvider(widget.lessonId).notifier).refresh();
                            }
                          },
                          child: Container(
                            width: double.infinity,
                            constraints: const BoxConstraints(minHeight: 120),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              border: Border.all(color: AppColors.colorDe),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              (detail.memo == null || detail.memo!.trim().isEmpty) ? "" : detail.memo!,
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.black, height: 1.3),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),

                  // 구분선
                  Container(height: 10, color: AppColors.colorF8),

                  // 탭
                  TabBar(
                    controller: _tabController,
                    labelColor: AppColors.primary,
                    unselectedLabelColor: AppColors.color94,
                    indicatorColor: AppColors.primary,
                    indicatorWeight: 2,
                    labelStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                    unselectedLabelStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                    tabs: [
                      Tab(text: "예약  ${reserved.length}"),
                      Tab(text: "출석  ${attended.length}"),
                      Tab(text: "결석  ${absent.length}"),
                    ],
                  ),

                  // 참가 회원
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 16),
                        const Text(
                          "참가 회원",
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.black),
                        ),
                        const SizedBox(height: 6),
                        if (currentMembers.isEmpty)
                          const Padding(
                            padding: EdgeInsets.only(top: 30, bottom: 50),
                            child: Center(
                              child: Text(
                                "회원을 찾을 수 없습니다",
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.color94,
                                ),
                              ),
                            ),
                          )
                        else
                          ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: currentMembers.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 0),
                            itemBuilder: (context, index) {
                              final m = currentMembers[index];

                              // 회원 상세 이동 시 사용할 memberId
                              final memberId = m.memberId;

                              return LessonMemberCard(
                                memberName: m.memberName ?? "",
                                profileImageUrl: m.profileImage,
                                pointText: m.branchName,

                                // 출결/결석/예약취소 BottomSheet
                                onTap: () async {
                                  final reservationId = m.reservationId; // API에서 요구하는 memberReservationID
                                  if (reservationId == null) return;

                                  // 3옵션(출석/결석/예약취소) 항상 노출 (AOS)
                                  final selected = await _showAttendanceSheet(context);
                                  if (!context.mounted || selected == null) return;

                                  // 1) 예약 취소
                                  if (selected == "CANCEL") {
                                    final ok = await showAppConfirmDialog(
                                      context,
                                      title: "예약을 취소하시겠습니까?",
                                    );
                                    if (!ok || !context.mounted) return;

                                    try {
                                      await ref.read(lessonDetailProvider(widget.lessonId).notifier).cancelReservation(
                                            courseClassTimeId: widget.lessonId,
                                            memberReservationID: reservationId,
                                          );

                                      if (!context.mounted) return;

                                      // 성공 처리(UI 정책은 나중에)
                                      showAppToast(context, "예약 취소 되었습니다.");

                                      if (!context.mounted) return;
                                      context.pop(); // LessonDetail 닫기 (BottomSheet는 이미 닫힘)
                                    } catch (e) {
                                      if (!context.mounted) return;

                                      final msg = _extractServerMessage(e) ?? "예약 취소 실패: $e";
                                      await showAppMessageDialog(context, title: msg);

                                      if (!context.mounted) return;
                                      context.pop(); // 실패도 LessonDetail 닫기 (정책은 나중에)
                                    }

                                    return;
                                  }

                                  // 2) 출석/결석 처리
                                  final confirmTitle = (selected == "ATTENDED") ? "출석 처리하시겠습니까?" : "결석 처리하시겠습니까?";

                                  final ok = await showAppConfirmDialog(
                                    context,
                                    title: confirmTitle,
                                  );
                                  if (!ok || !context.mounted) return;

                                  try {
                                    await ref.read(lessonDetailProvider(widget.lessonId).notifier).changeLessonStatus(
                                          courseClassTimeId: widget.lessonId,
                                          memberReservationID: reservationId,
                                          status: selected,
                                        );

                                    // AOS: 성공 시 재조회 후 토스트, 화면 유지
                                    await ref.read(lessonDetailProvider(widget.lessonId).notifier).refresh();

                                    if (!context.mounted) return;
                                    showAppToast(context, (selected == "ATTENDED") ? "출석 처리되었습니다." : "결석 처리되었습니다.");
                                  } catch (e) {
                                    if (!context.mounted) return;

                                    final msg = _extractServerMessage(e) ?? "상태 변경 실패: $e";

                                    // AOS: 실패는 메시지 다이얼로그(확인) 후 pop
                                    await showAppMessageDialog(
                                      context,
                                      title: msg,
                                    );

                                    if (!context.mounted) return;
                                    context.pop(); // AOS: 실패 후 상세 pop
                                  }
                                },

                                // "회원 상세" 텍스트 영역만 탭: 회원상세 화면 이동
                                onDetailTap: () async {
                                  if (memberId == null || memberId.trim().isEmpty) return;

                                  final safeMemberId = memberId.trim();
                                  final safeBranchId = detail.branchId;
                                  final safeClassType = (detail.classType ?? "").trim();

                                  if (safeBranchId == null || safeClassType.isEmpty) {
                                    await showAppMessageDialog(
                                      context,
                                      title: "회원 상세 조회에 필요한 정보(branchId/classType)가 없습니다.",
                                    );
                                    return;
                                  }

                                  if (!context.mounted) return;

                                  context.push(
                                    "/member-detail",
                                    extra: MemberDetailRouteArgs(
                                      memberId: safeMemberId,
                                      branchId: safeBranchId,
                                      classType: safeClassType,
                                      memberName: m.memberName,
                                      branchName: m.branchName,
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 하단 버튼
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: const BoxDecoration(color: AppColors.white),
            child: Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 54,
                    child: ElevatedButton(
                      onPressed: () => context.pop(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: const Text("확인", style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                    ),
                  ),
                ),
                if (canCancelLesson) ...[
                  const SizedBox(width: 8),
                  Expanded(
                    child: SizedBox(
                      height: 54,
                      child: ElevatedButton(
                        onPressed: () async {
                          final ok = await showAppConfirmDialog(context, title: "수업을 취소하시겠습니까?");
                          if (!ok || !mounted) return;

                          try {
                            await ref.read(lessonDetailProvider(widget.lessonId).notifier).cancelLesson(
                                  courseClassTimeId: widget.lessonId,
                                );

                            if (!context.mounted) return;

                            // AOS: 성공은 토스트 후 pop
                            showAppToast(context, "수업 취소 되었습니다.");
                            context.pop();
                          } catch (e) {
                            if (!context.mounted) return;
                            final msg = _extractServerMessage(e) ?? "수업 취소 실패: $e";
                            await showAppMessageDialog(context, title: msg);
                            if (!context.mounted) return;
                            context.pop();
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.colorDe,
                          foregroundColor: AppColors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        child: const Text("수업 취소", style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          )
        ],
      ),
    );
  }

  String? _extractServerMessage(Object e) {
    if (e is DioException) {
      final data = e.response?.data;
      final msg = (data is Map) ? data["message"]?.toString() : null;
      if (msg != null && msg.trim().isNotEmpty) return msg;
    }
    return null;
  }

  Future<String?> _showAttendanceSheet(BuildContext context) {
    return showModalBottomSheet<String>(
      context: context,
      useSafeArea: true,
      isScrollControlled: false,
      backgroundColor: Colors.transparent,
      builder: (context) {
        String? selected;

        return StatefulBuilder(
          builder: (context, setState) {
            Widget option(String label, String value) {
              final isSelected = selected == value;

              return InkWell(
                onTap: () {
                  setState(() {
                    selected = (selected == value) ? null : value;
                  });
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          label,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            height: 1.2,
                          ),
                        ),
                      ),
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isSelected ? AppColors.primary : AppColors.colorDe,
                        ),
                        alignment: Alignment.center,
                        child: SvgPicture.asset(
                          "assets/icons/ic_check.svg",
                          width: 18,
                          height: 18,
                          colorFilter: ColorFilter.mode(
                            Colors.white,
                            BlendMode.srcIn,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            final canSubmit = selected != null;

            return Container(
              margin: const EdgeInsets.only(left: 0, right: 0),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
              ),
              child: Padding(
                padding: EdgeInsets.only(
                  top: 22,
                  bottom: 18 + MediaQuery.of(context).padding.bottom,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      "출결 처리하기",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 10),
                    option("출석 처리", "ATTENDED"),
                    option("결석 처리", "ABSENT"),
                    option("예약 취소", "CANCEL"),
                    const SizedBox(height: 18),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: Row(
                        children: [
                          Expanded(
                            child: SizedBox(
                              height: 56,
                              child: ElevatedButton(
                                onPressed: () => Navigator.pop(context),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.colorDe, // ✅ 취소: 회색 채움
                                  foregroundColor: AppColors.color94,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Text(
                                  "취소",
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: SizedBox(
                              height: 56,
                              child: ElevatedButton(
                                onPressed: canSubmit ? () => Navigator.pop(context, selected) : null,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary, // ✅ 확인: 메인색 채움
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.35),
                                  disabledForegroundColor: Colors.white.withValues(alpha: 0.7),
                                ),
                                child: const Text(
                                  "확인",
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.black)),
        Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: AppColors.black)),
      ],
    );
  }
}
