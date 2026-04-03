import 'package:body_switch_flutter_trainer/core/presentation/widgets/bs_top_bar.dart';
import 'package:body_switch_flutter_trainer/core/utils/app_dialogs.dart';
import 'package:body_switch_flutter_trainer/core/utils/error_dialogs.dart';
import 'package:body_switch_flutter_trainer/features/auth/presentation/providers/auth_session_provider.dart';
import 'package:body_switch_flutter_trainer/features/auth/presentation/providers/auth_session_state.dart';
import 'package:body_switch_flutter_trainer/features/home/domain/entities/branch_room_entity.dart';
import 'package:body_switch_flutter_trainer/features/home/domain/entities/reservation_create_entity.dart';
import 'package:body_switch_flutter_trainer/features/home/presentation/providers/branch_notifier.dart';
import 'package:body_switch_flutter_trainer/features/home/presentation/providers/reservation_provider.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../widgets/time_picker_bottom_sheet.dart';
import '../widgets/custom_calendar_bottom_sheet.dart';

class ReservationCompletePage extends ConsumerStatefulWidget {
  final String? memberName;
  final String? memberId;
  final String? ticketName;
  final int? memberCourseTicketId;
  final int? courseTicketId;

  const ReservationCompletePage({
    super.key,
    this.memberName,
    this.memberId,
    this.ticketName,
    this.memberCourseTicketId,
    this.courseTicketId,
  });

  @override
  ConsumerState<ReservationCompletePage> createState() => _ReservationPageState();
}

class _ReservationPageState extends ConsumerState<ReservationCompletePage> {
  final TextEditingController _classNameController = TextEditingController();
  final TextEditingController _memoController = TextEditingController();

  DateTime? _selectedDate;
  bool _isDateSelected = false;

  String? _selectedTime24;
  String? _selectedTimeDisplay;
  bool _isTimeSelected = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authState = ref.read(authSessionProvider);
      if (authState is AuthAuthenticated) {
        _classNameController.text = "${authState.session.name} 클래스";
      }

      final branch = ref.read(selectedBranchProvider);
      final branchId = branch?.branchId;
      if (branchId == null) return;

      ref.read(reservationProvider.notifier).loadInitial(
            branchId: branchId,
            initialMemberId: widget.memberId,
            initialCourseTicketId: widget.courseTicketId,
          );
    });
  }

  @override
  void dispose() {
    _classNameController.dispose();
    _memoController.dispose();
    super.dispose();
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return BsTopBar(
      title: "일정 예약",
      onHome: () {
        ref.read(reservationProvider.notifier).reset();
        BsTopBar.goHome(context, ref);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final reservationState = ref.watch(reservationProvider);

    final branch = ref.watch(selectedBranchProvider);
    final branchName = branch?.branchName ?? "-";

    final missingArgs = widget.memberId == null ||
        widget.memberId!.isEmpty ||
        widget.memberName == null ||
        widget.memberName!.isEmpty ||
        widget.ticketName == null ||
        widget.ticketName!.isEmpty ||
        widget.courseTicketId == null ||
        widget.memberCourseTicketId == null ||
        widget.memberCourseTicketId == 0;

    if (missingArgs) {
      return Scaffold(
        backgroundColor: AppColors.white,
        appBar: _buildAppBar(context),
        body: const Center(
          child: Text(
            "필수 정보가 없어 예약 화면을 표시할 수 없습니다.",
            style: TextStyle(fontSize: 14, color: AppColors.color94),
          ),
        ),
      );
    }

    if (reservationState.isLoading && reservationState.rooms.isEmpty) {
      return Scaffold(
        backgroundColor: AppColors.white,
        appBar: _buildAppBar(context),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final classTypeDisplay = "개인 레슨";
    final roomDisplay = reservationState.selectedRoom?.exerciseRoomName;

    final memberDisplay = widget.memberName;
    final ticketDisplay = widget.ticketName;

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: _buildAppBar(context),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 등록 지점
                  _buildSectionTitle('등록 지점'),
                  const SizedBox(height: 8),
                  _buildReadOnlyField(branchName),

                  const SizedBox(height: 30),

                  // 일정 유형
                  _buildSectionTitle('일정 유형'),
                  const SizedBox(height: 8),
                  _buildDropdownField(
                    value: classTypeDisplay,
                    hint: "일정 유형",
                    onTap: null,
                    showArrow: false,
                    isEnabled: false,
                  ),

                  const SizedBox(height: 30),

                  // 클래스 명
                  _buildSectionTitle('클래스 명'),
                  const SizedBox(height: 8),
                  _buildTextField(
                    controller: _classNameController,
                    hint: '클래스 명을 입력하여 주세요.',
                  ),

                  const SizedBox(height: 30),

                  // 강의실
                  _buildSectionTitle('강의실'),
                  const SizedBox(height: 8),
                  _buildDropdownField(
                    value: roomDisplay,
                    hint: '강의실 선택',
                    onTap: () => _showClassroomBottomSheet(),
                  ),

                  const SizedBox(height: 40),
                  _buildDivider(),
                  const SizedBox(height: 40),

                  // 예약일
                  _buildSectionTitle('예약일'),
                  const SizedBox(height: 8),
                  _buildDropdownField(
                    value: _selectedDate != null ? DateFormat('yyyy.MM.dd E', 'ko_KR').format(_selectedDate!) : null,
                    hint: '예약일 선택',
                    onTap: () => _selectDate(),
                  ),

                  const SizedBox(height: 30),

                  // 예약시간
                  _buildDropdownField(
                    value: _selectedTimeDisplay,
                    hint: "예약 시간 선택",
                    onTap: _selectTime,
                  ),

                  const SizedBox(height: 10),
                  _buildDivider(),
                  const SizedBox(height: 10),

                  // 회원 선택
                  _buildSectionTitle("회원 선택"),
                  const SizedBox(height: 8),
                  _buildReadOnlyField(memberDisplay ?? "-"),

                  const SizedBox(height: 10),
                  _buildDivider(),
                  const SizedBox(height: 10),

                  // 수강권 선택
                  _buildSectionTitle("수강권"),
                  const SizedBox(height: 8),
                  _buildReadOnlyField(ticketDisplay ?? "-"),

                  const SizedBox(height: 10),
                  _buildDivider(),
                  const SizedBox(height: 10),

                  // 메모
                  _buildSectionTitle('메모'),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 150),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: AppColors.colorDE, width: 0.5),
                      ),
                      child: TextField(
                        controller: _memoController,
                        maxLines: null,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          color: AppColors.black,
                          height: 1.5,
                        ),
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          filled: false,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 16,
                          ),
                          hintText: '',
                          hintStyle: TextStyle(
                            color: AppColors.color94,
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),

          // 확인 버튼
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            color: AppColors.white,
            child: SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                onPressed: reservationState.isSubmitting ? null : _onConfirm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  '확인',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 16),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppColors.black,
        ),
      ),
    );
  }

  Widget _buildReadOnlyField(String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: AppColors.colorF1,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: AppColors.colorDE),
        ),
        padding: const EdgeInsets.only(left: 15),
        alignment: Alignment.centerLeft,
        child: Text(
          value,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w400,
            color: AppColors.color94,
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: AppColors.colorDE),
        ),
        child: TextField(
          controller: controller,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w400,
            color: AppColors.black,
          ),
          decoration: InputDecoration(
            border: InputBorder.none,
            filled: false,
            contentPadding: const EdgeInsets.only(left: 15),
            hintText: hint,
            hintStyle: const TextStyle(
              color: AppColors.color94,
              fontSize: 15,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDropdownField({
    String? value,
    required String hint,
    required VoidCallback? onTap,
    bool showArrow = true,
    bool isEnabled = true,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GestureDetector(
        onTap: isEnabled ? onTap : null,
        child: Container(
          height: 48,
          decoration: BoxDecoration(
            color: isEnabled ? AppColors.white : AppColors.colorF1,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: AppColors.colorDE),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 15),
          child: Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value ?? hint,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w400,
                      color: value != null ? (isEnabled ? AppColors.black : AppColors.color94) : AppColors.black,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              if (showArrow)
                const Icon(
                  Icons.keyboard_arrow_down,
                  color: AppColors.black,
                  size: 24,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Container(
      height: 10,
      color: AppColors.colorF8,
    );
  }

  void _selectDate() {
    showCustomCalendarBottomSheet(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      onDateSelected: (date) {
        setState(() {
          _selectedDate = date;
          _isDateSelected = true;
        });
      },
    );
  }

  void _selectTime() {
    final now24 = DateFormat("HH:mm").format(DateTime.now());
    showTimePickerBottomSheet(
      context: context,
      title: "시작 시간 선택",
      initialTime: _selectedTime24 ?? now24,
      onTimeSelected: (time24) {
        setState(() {
          _selectedTime24 = time24;
          _selectedTimeDisplay = _formatTimeToDisplay(time24);
          _isTimeSelected = true;
        });
      },
    );
  }

  // "09:00" (24시간)을 "오전 - 09:00" 형식으로 변환
  String _formatTimeToDisplay(String time24) {
    final parts = time24.split(':');
    if (parts.length != 2) return time24;

    final hour = int.tryParse(parts[0]) ?? 0;
    final minute = parts[1];

    String period;
    String displayHour;

    if (hour == 0) {
      period = '오전';
      displayHour = '12';
    } else if (hour < 12) {
      period = '오전';
      displayHour = hour.toString().padLeft(2, '0');
    } else if (hour == 12) {
      period = '오후';
      displayHour = '12';
    } else {
      period = '오후';
      displayHour = (hour - 12).toString().padLeft(2, '0');
    }

    return '$period - $displayHour:$minute';
  }

  void _showClassroomBottomSheet() {
    final st = ref.read(reservationProvider);
    final rooms = st.rooms;
    if (rooms.isEmpty) return;

    BranchRoomEntity? tempSelected = st.selectedRoom;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              decoration: const BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 8),
                        child: Text(
                          "강의실 선택",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.black,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      ...rooms.asMap().entries.map((entry) {
                        final index = entry.key;
                        final room = entry.value;
                        final isSelected = tempSelected?.exerciseRoomId == room.exerciseRoomId;

                        return Padding(
                          padding: EdgeInsets.only(bottom: index == rooms.length - 1 ? 24 : 16),
                          child: GestureDetector(
                            onTap: () => setModalState(() => tempSelected = room),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    room.exerciseRoomName,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.black,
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
                                  padding: const EdgeInsets.all(4),
                                  child: isSelected ? const Icon(Icons.check, color: AppColors.white, size: 16) : null,
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                      SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: ElevatedButton(
                          onPressed: () {
                            if (tempSelected != null) {
                              ref.read(reservationProvider.notifier).selectRoom(tempSelected!);
                            }
                            Navigator.pop(context);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: AppColors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            elevation: 0,
                          ),
                          child: const Text(
                            "확인",
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _onConfirm() async {
    final st = ref.read(reservationProvider);
    final branch = ref.read(selectedBranchProvider);
    final branchId = branch?.branchId;

    if (branchId == null) return;

    if (_classNameController.text.trim().isEmpty) {
      await showAppMessageDialog(context, title: "클래스 명을 입력해 주세요.");
      return;
    }

    if (st.selectedRoom == null) {
      await showAppMessageDialog(context, title: "강의실을 선택해 주세요.");
      return;
    }

    if (!_isDateSelected || _selectedDate == null) {
      await showAppMessageDialog(context, title: "예약일을 선택해 주세요.");
      return;
    }

    if (!_isTimeSelected || _selectedTime24 == null || _selectedTime24!.trim().isEmpty) {
      await showAppMessageDialog(context, title: "예약 시간을 선택해 주세요.");
      return;
    }

    final reservationDate = DateFormat("yyyy-MM-dd").format(_selectedDate!);
    final startTime = _selectedTime24!;

    final memberId = widget.memberId;
    if (memberId == null || memberId.isEmpty) {
      await showAppMessageDialog(context, title: "회원 정보가 없습니다. 이전 화면에서 다시 진입해 주세요.");
      return;
    }

    final courseTicketId = widget.courseTicketId;
    if (courseTicketId == null) {
      await showAppMessageDialog(context, title: "수강권 정보가 없습니다. 이전 화면에서 다시 진입해 주세요.");
      return;
    }

    final memberCourseTicketId = widget.memberCourseTicketId;
    if (memberCourseTicketId == null || memberCourseTicketId == 0) {
      await showAppMessageDialog(context, title: "회원 수강권 정보(memberCourseTicketId)가 없습니다. 이전 화면에서 다시 진입해 주세요.");
      return;
    }

    final ok = await showAppConfirmDialog(context, title: "예약을 하시겠습니까?");
    if (!ok) return;

    final entity = ReservationCreateEntity(
      branchId: branchId,
      classType: "PRIVATE_LESSON", // AOS: 고정
      className: _classNameController.text.trim(),
      ticketId: courseTicketId,
      memberCourseTicketId: memberCourseTicketId,
      exerciseRoomId: st.selectedRoom!.exerciseRoomId,
      reservationDate: reservationDate,
      startTime: startTime,
      memberId: memberId,
      memo: _memoController.text.trim(),
    );

    try {
      await ref.read(reservationProvider.notifier).submitReservation(entity: entity);

      if (!mounted) return;
      await showAppMessageDialog(context, title: "예약이 완료되었습니다.");
      if (!mounted) return;

      ref.read(reservationProvider.notifier).reset();
      context.go("/main");
    } catch (e) {
      if (!mounted) return;

      if (e is DioException && e.response?.statusCode == 500) {
        await showServiceErrorDialog(context);
        return;
      }

      await showAppMessageDialog(context, title: "예약에 실패했습니다. 다시 시도해 주세요.");
    }
  }
}
