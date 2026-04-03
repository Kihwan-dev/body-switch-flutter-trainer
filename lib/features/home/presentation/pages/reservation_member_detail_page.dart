import "package:body_switch_flutter_trainer/core/presentation/widgets/bs_top_bar.dart";
import "package:body_switch_flutter_trainer/features/home/presentation/providers/branch_notifier.dart";
import "package:body_switch_flutter_trainer/features/home/presentation/providers/reservation_provider.dart";
import "package:body_switch_flutter_trainer/features/members/domain/entities/member_entity.dart";
import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:go_router/go_router.dart";

import "../../../../core/theme/app_colors.dart";
import "../../../members/presentation/widgets/member_ticket_card.dart";

class ReservationMemberDetailPage extends ConsumerStatefulWidget {
  final String? memberName;
  final String? memberId;

  const ReservationMemberDetailPage({
    super.key,
    this.memberName,
    this.memberId,
  });

  @override
  ConsumerState<ReservationMemberDetailPage> createState() => _ReservationMemberDetailPageState();
}

class _ReservationMemberDetailPageState extends ConsumerState<ReservationMemberDetailPage> {
  final TextEditingController _memoController = TextEditingController();

  // (1) memo 1회 세팅 플래그
  bool _memoInitialized = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final branchId = ref.read(selectedBranchProvider)?.branchId;
      final memberId = widget.memberId;

      if (branchId == null || memberId == null || memberId.isEmpty) return;

      ref.read(reservationProvider.notifier).loadMemberDetail(
            branchId: branchId,
            memberId: memberId,
          );
    });
  }

  @override
  void dispose() {
    _memoController.dispose();
    super.dispose();
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return BsTopBar(
      title: "개인레슨 스케줄 예약",
      onHome: () {
        ref.read(reservationProvider.notifier).reset();
        BsTopBar.goHome(context, ref);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final st = ref.watch(reservationProvider);

    final memberId = widget.memberId;
    if (memberId == null || memberId.isEmpty) {
      return Scaffold(
        backgroundColor: AppColors.white,
        appBar: _buildAppBar(context),
        body: const Center(
          child: Text(
            "회원 정보가 없어 화면을 표시할 수 없습니다.",
            style: TextStyle(fontSize: 14, color: AppColors.color94),
          ),
        ),
      );
    }

    final branch = ref.watch(selectedBranchProvider);
    final fallbackBranchName = branch?.branchName ?? "-";

    final detail = st.memberDetail;

    if (detail == null && st.isLoading) {
      return Scaffold(
        backgroundColor: AppColors.white,
        appBar: _buildAppBar(context),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final displayName = detail?.memberName ?? widget.memberName ?? "-";

    if (!_memoInitialized && detail != null) {
      final memoText = detail.memo ?? "";
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (_memoInitialized) return;

        _memoController.text = memoText;
        _memoInitialized = true;
      });
    }

    final branchName = detail?.branchName ?? fallbackBranchName;

    final phoneNumber = (detail?.phoneNumber != null && detail!.phoneNumber!.isNotEmpty) ? detail.phoneNumber! : "-";

    final birthDate = (detail?.birthDate != null && detail!.birthDate!.isNotEmpty) ? detail.birthDate! : "-";

    final genderLabel = () {
      final g = detail?.gender;
      if (g == null || g.isEmpty) return "-";
      if (g == "MALE") return "남성";
      if (g == "FEMALE") return "여성";
      return g;
    }();

    final registeredDate = (detail?.registeredDate != null && detail!.registeredDate!.isNotEmpty) ? detail.registeredDate!.replaceAll("-", ".") : "-";

    final tickets = detail?.activeTickets ?? const <ActiveTicketEntity>[];

    final profileImageUrl = (detail?.profileImage != null && detail!.profileImage!.isNotEmpty) ? detail.profileImage : null;

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: _buildAppBar(context),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 30, 16, 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 90,
                    height: 90,
                    decoration: BoxDecoration(
                      color: AppColors.colorF1,
                      borderRadius: BorderRadius.circular(50),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(50),
                      child: profileImageUrl != null
                          ? Image.network(
                              profileImageUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return _buildDefaultProfile();
                              },
                            )
                          : Image.asset(
                              "assets/images/ic_profile_def.png",
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return _buildDefaultProfile();
                              },
                            ),
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          displayName,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.black,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          branchName,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: AppColors.black,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          "휴대폰 : $phoneNumber",
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: AppColors.black,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          "생년월일 : $birthDate",
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: AppColors.black,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          "성별 : $genderLabel",
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: AppColors.black,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          registeredDate,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.color94,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Container(
              height: 1,
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 30),
              color: AppColors.colorF1,
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                "메모",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.black,
                ),
              ),
            ),
            const SizedBox(height: 10),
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
                  readOnly: true,
                  showCursor: false,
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
                    hintText: "",
                    hintStyle: TextStyle(
                      color: AppColors.color94,
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
              ),
            ),
            Container(
              height: 10,
              margin: const EdgeInsets.symmetric(vertical: 30),
              color: AppColors.colorF8,
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                "사용 중인 수강권",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.black,
                ),
              ),
            ),
            const SizedBox(height: 6),
            _buildTicketList(
              tickets: tickets,
              detail: detail,
              fallbackBranchName: fallbackBranchName,
            ),
            const SizedBox(height: 50),
          ],
        ),
      ),
    );
  }

  Widget _buildDefaultProfile() {
    return const Icon(
      Icons.person,
      size: 50,
      color: AppColors.color94,
    );
  }

  String _limit(String? v) {
    if (v == null || v.isEmpty) return "무제한";
    return v;
  }

  Widget _buildTicketList({
    required List<ActiveTicketEntity> tickets,
    required String fallbackBranchName,
    required MemberDetailEntity? detail,
  }) {
    if (tickets.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Text(
          "사용 중인 수강권이 없습니다.",
          style: TextStyle(fontSize: 14, color: AppColors.color94),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      itemCount: tickets.length,
      itemBuilder: (context, index) {
        final ticket = tickets[index];

        final branchName = ticket.branchName ?? fallbackBranchName;
        final lessonType = "개인 레슨 | $branchName";

        final validPeriod = "유효 기간 ${ticket.issueDate ?? "-"} ~ ${ticket.expireDate ?? "-"}";
        final usedCount = ticket.usedCount ?? 0;
        final totalCount = ticket.usageCount ?? 0;

        final reservedCount = ticket.reservedCount ?? 0;
        final attendedCount = ticket.attendedCount ?? 0;
        final absentCount = ticket.absentCount ?? 0;

        final stopTicket = "${_limit(ticket.stopCount)} / ${_limit(ticket.ticketStopCount)}";
        final cancelTicket = "${_limit(ticket.cancelCount)} / ${_limit(ticket.ticketCancelCount)}";
        final reservationTicket = "${_limit(ticket.reservationCount)} / ${_limit(ticket.ticketReservationCount)}";

        return GestureDetector(
          onTap: () {
            // (6) 필수값(null) 체크
            final safeMemberId = detail?.memberId ?? widget.memberId;
            final safeMemberName = detail?.memberName ?? widget.memberName ?? "-";
            final ticketName = ticket.ticketName;
            final memberCourseTicketId = ticket.memberCourseTicketId;
            final courseTicketId = ticket.courseTicketId;

            final invalid = safeMemberId == null ||
                safeMemberId.isEmpty ||
                ticketName == null ||
                ticketName.isEmpty ||
                memberCourseTicketId == null ||
                memberCourseTicketId == 0 ||
                courseTicketId == null;

            if (invalid) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("필수 정보가 없어 이동할 수 없습니다.")),
              );
              return;
            }

            context.goNamed(
              "reservation-complete",
              extra: {
                "memberName": safeMemberName,
                "memberId": safeMemberId,
                "ticketName": ticketName,
                "memberCourseTicketId": memberCourseTicketId,
                "courseTicketId": courseTicketId,
              },
            );
          },
          child: MemberTicketCard(
            lessonType: lessonType,
            ticketName: ticket.ticketName ?? "-",
            validPeriod: validPeriod,
            usedCount: usedCount,
            totalCount: totalCount,
            reservedCount: reservedCount,
            attendedCount: attendedCount,
            absentCount: absentCount,
            dailyUsageLimit: _limit(ticket.dailyUsageLimit),
            weeklyUsageLimit: _limit(ticket.weeklyUsageLimit),
            stopTicket: stopTicket,
            cancelTicket: cancelTicket,
            reservationTicket: reservationTicket,
          ),
        );
      },
    );
  }
}
