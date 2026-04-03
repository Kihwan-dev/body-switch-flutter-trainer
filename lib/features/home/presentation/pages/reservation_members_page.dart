import "package:body_switch_flutter_trainer/features/home/presentation/providers/branch_notifier.dart";
import "package:body_switch_flutter_trainer/features/home/presentation/providers/reservation_provider.dart";
import "package:body_switch_flutter_trainer/features/home/presentation/routes/reservation_member_detail_route_args.dart";
import "package:body_switch_flutter_trainer/features/members/presentation/widgets/member_card.dart";
import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:flutter_svg/flutter_svg.dart";
import "package:go_router/go_router.dart";

import "../../../../core/theme/app_colors.dart";

class ReservationMembersPage extends ConsumerStatefulWidget {
  const ReservationMembersPage({super.key});

  @override
  ConsumerState<ReservationMembersPage> createState() => _ReservationMembersPageState();
}

class _ReservationMembersPageState extends ConsumerState<ReservationMembersPage> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final branchId = ref.read(selectedBranchProvider)?.branchId;
      if (branchId == null) return;

      ref.read(reservationProvider.notifier).loadInitial(branchId: branchId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final st = ref.watch(reservationProvider);
    final members = st.members;

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        shape: const Border(
          bottom: BorderSide(
            color: AppColors.colorF1,
            width: 1,
          ),
        ),
        centerTitle: true,
        leading: Container(
          width: 38,
          height: 38,
          margin: const EdgeInsets.only(left: 12),
          child: Center(
            child: Material(
              color: AppColors.white,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () {
                  ref.read(reservationProvider.notifier).reset();
                  context.pop();
                },
                child: Container(
                  width: 32,
                  height: 32,
                  padding: const EdgeInsets.all(8),
                  child: SvgPicture.asset(
                    "assets/icons/ic_close.svg",
                    width: 16,
                    height: 16,
                  ),
                ),
              ),
            ),
          ),
        ),
        title: const Text(
          "회원 선택",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.black,
          ),
        ),
      ),
      body: Builder(
        builder: (context) {
          if (st.isLoading && members.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (members.isEmpty) {
            return const Center(
              child: Text(
                "회원 목록이 비어 있습니다.",
                style: TextStyle(fontSize: 14, color: AppColors.color94),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              final branchId = ref.read(selectedBranchProvider)?.branchId;
              if (branchId == null) return;
              await ref.read(reservationProvider.notifier).loadInitial(branchId: branchId);
            },
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              itemCount: members.length,
              itemBuilder: (context, index) {
                final m = members[index];

                return Container(
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  child: MemberCard(
                    name: m.memberName ?? "-",
                    imageUrl: m.profileImage,
                    actionLabel: "예약하기",
                    onActionTap: () {
                      final memberId = (m.memberId ?? "").trim();
                      if (memberId.isEmpty) return;

                      context.pushNamed(
                        "reservation-member-detail",
                        extra: ReservationMemberDetailRouteArgs(
                          memberId: memberId,
                          memberName: m.memberName,
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
