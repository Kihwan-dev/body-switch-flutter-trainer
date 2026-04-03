import "package:body_switch_flutter_trainer/features/home/di/home_providers.dart";
import "package:body_switch_flutter_trainer/features/home/domain/entities/branch_entity.dart";
import "package:body_switch_flutter_trainer/features/home/presentation/providers/branch_notifier.dart";
import "package:body_switch_flutter_trainer/features/members/domain/entities/member_entity.dart";
import "package:body_switch_flutter_trainer/features/members/presentation/routes/member_detail_route_args.dart";
import "package:body_switch_flutter_trainer/features/members/presentation/routes/search_member_route_args.dart";
import "package:body_switch_flutter_trainer/features/members/presentation/widgets/member_card.dart";
import "package:dio/dio.dart";
import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:flutter_svg/flutter_svg.dart";
import "package:go_router/go_router.dart";

import "../../../../core/presentation/widgets/common_app_bar.dart";
import "../../../../core/theme/app_colors.dart";
import "../../../../core/utils/app_dialogs.dart";

const String _classTypePrivateLesson = "PRIVATE_LESSON";

final groupMembersProvider = FutureProvider.autoDispose<List<MemberEntity>>((ref) async {
  final repo = ref.read(homeRepositoryProvider);

  final selectedBranch = ref.watch(selectedBranchProvider);
  final branchId = selectedBranch?.branchId;
  if (branchId == null) return <MemberEntity>[];

  final tickets = await repo.fetchCourseTickets(
    branchId: branchId,
    classType: _classTypePrivateLesson,
  );

  final ticketIds = tickets.map((e) => e.ticketId).toList();
  if (ticketIds.isEmpty) return <MemberEntity>[];

  final members = await repo.fetchMembersByTickets(
    ticketIds: ticketIds,
    classType: _classTypePrivateLesson,
  );

  return members;
});

class MembersPage extends ConsumerStatefulWidget {
  const MembersPage({super.key});

  @override
  ConsumerState<MembersPage> createState() => _MembersPageState();
}

class _MembersPageState extends ConsumerState<MembersPage> {
  bool _branchLoading = false;
  bool _membersLoading = false;
  bool _loadingDialogShown = false;

  List<MemberEntity> _cachedMembers = <MemberEntity>[];

  late final ProviderSubscription<AsyncValue<List<BranchEntity>>> _branchSub;
  late final ProviderSubscription<AsyncValue<List<MemberEntity>>> _membersSub;

  @override
  void initState() {
    super.initState();

    _branchSub = ref.listenManual<AsyncValue<List<BranchEntity>>>(
      branchProvider,
      (prev, next) {
        _branchLoading = next.isLoading;
        _syncLoadingDialog();

        next.when(
          data: (_) {},
          loading: () {},
          error: (e, _) {
            _handleServiceError(e);
          },
        );
      },
    );

    _membersSub = ref.listenManual<AsyncValue<List<MemberEntity>>>(
      groupMembersProvider,
      (prev, next) {
        _membersLoading = next.isLoading;
        _syncLoadingDialog();

        next.when(
          data: (list) {
            _cachedMembers = list;
          },
          loading: () {},
          error: (e, _) {
            _handleServiceError(e);
          },
        );
      },
    );
  }

  @override
  void dispose() {
    _branchSub.close();
    _membersSub.close();
    super.dispose();
  }

  void _syncLoadingDialog() {
    final shouldShow = _branchLoading || _membersLoading;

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

  void _handleServiceError(Object? e) {
    int? statusCode;

    if (e is DioException) {
      statusCode = e.response?.statusCode;
    }

    if (statusCode == 500) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        showAppMessageDialog(
          context,
          title: "서비스 오류입니다. 다시 시도하십시오!",
          confirmText: "닫다",
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(branchProvider);

    final selectedBranch = ref.watch(selectedBranchProvider);
    final membersAsync = ref.watch(groupMembersProvider);

    final membersToRender = membersAsync.maybeWhen(
      data: (list) => list,
      orElse: () => _cachedMembers,
    );

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: CommonAppBar(
        trailing: Container(
          width: 38,
          height: 38,
          margin: const EdgeInsets.only(right: 6),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(30),
          ),
          child: IconButton(
            padding: EdgeInsets.zero,
            icon: SvgPicture.asset(
              "assets/icons/ic_search.svg",
              width: 18,
              height: 18,
            ),
            onPressed: () {
              context.push(
                "/search-member",
                extra: SearchMemberRouteArgs(
                  branchId: selectedBranch?.branchId,
                  classType: _classTypePrivateLesson,
                ),
              );
            },
          ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 20, top: 8, bottom: 8),
            child: Container(
              height: 48,
              alignment: Alignment.centerLeft,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    selectedBranch?.branchName ?? "------",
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
          Container(
            height: 2,
            color: AppColors.colorF1,
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(branchProvider);
                ref.invalidate(groupMembersProvider);

                try {
                  await ref.read(groupMembersProvider.future);
                } catch (_) {}
              },
              child: _buildMembersList(
                context: context,
                ref: ref,
                members: membersToRender,
                selectedBranchId: selectedBranch?.branchId,
                selectedBranchName: selectedBranch?.branchName,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMembersList({
    required BuildContext context,
    required WidgetRef ref,
    required List<MemberEntity> members,
    required int? selectedBranchId,
    required String? selectedBranchName,
  }) {
    if (members.isEmpty) {
      return ListView(
        children: const [
          SizedBox(height: 160),
          Center(child: Text("회원이 없습니다.")),
        ],
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: members.length,
      itemBuilder: (context, index) {
        final m = members[index];
        final name = (m.memberName ?? "-").trim();
        final safeName = name.isEmpty ? "-" : name;

        return Container(
          margin: const EdgeInsets.symmetric(vertical: 4),
          child: MemberCard(
            name: safeName,
            imageUrl: m.profileImage,
            actionLabel: "회원 상세",
            onTap: () {
              final branchId = selectedBranchId;
              if (branchId == null) {
                _showBranchRequiredDialog(context);
                return;
              }

              final memberId = (m.memberId ?? "").trim();
              if (memberId.isEmpty) {
                _showInfoDialog(context, "회원 ID가 없어 상세 페이지로 이동할 수 없습니다.");
                return;
              }

              context.pushNamed(
                "member-detail",
                extra: MemberDetailRouteArgs(
                  memberId: memberId,
                  branchId: branchId,
                  classType: _classTypePrivateLesson,
                  memberName: safeName,
                  branchName: selectedBranchName,
                ),
              );
            },
            onActionTap: () {
              final branchId = selectedBranchId;
              if (branchId == null) {
                _showBranchRequiredDialog(context);
                return;
              }

              final memberId = (m.memberId ?? "").trim();
              if (memberId.isEmpty) {
                _showInfoDialog(context, "회원 ID가 없어 상세 페이지로 이동할 수 없습니다.");
                return;
              }

              context.pushNamed(
                "member-detail",
                extra: MemberDetailRouteArgs(
                  memberId: memberId,
                  branchId: branchId,
                  classType: _classTypePrivateLesson,
                  memberName: safeName,
                  branchName: selectedBranchName,
                ),
              );
            },
          ),
        );
      },
    );
  }

  void _showBranchRequiredDialog(BuildContext context) {
    showAppMessageDialog(
      context,
      title: "지점을 먼저 선택해주세요.",
      confirmText: "확인",
    );
  }

  void _showInfoDialog(BuildContext context, String message) {
    showAppMessageDialog(
      context,
      title: message,
      confirmText: "확인",
    );
  }
}
