import 'package:body_switch_flutter_trainer/core/utils/app_toast.dart';
import 'package:body_switch_flutter_trainer/features/messages/presentation/pages/chat_members_page.dart';
import 'package:body_switch_flutter_trainer/features/messages/presentation/providers/chat_members_provider.dart';
import 'package:body_switch_flutter_trainer/features/messages/presentation/providers/lecture_members_provider.dart';
import 'package:body_switch_flutter_trainer/features/messages/presentation/routes/chat_route_args.dart';
import 'package:body_switch_flutter_trainer/features/messages/presentation/routes/lecture_notes_route_args.dart';
import 'package:body_switch_flutter_trainer/features/messages/presentation/widgets/chat_member_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/presentation/widgets/common_app_bar.dart';
import '../../../members/presentation/widgets/member_card.dart';

// 탭 선택 Provider
final messageTabIndexProvider = StateProvider<int>((ref) => 0);

class MessagesPage extends ConsumerWidget {
  const MessagesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedTab = ref.watch(messageTabIndexProvider);

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: CommonAppBar(
        onNotificationTap: () {
          context.push('/notification');
        },
      ),
      body: Column(
        children: [
          // 탭 바
          Container(
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: AppColors.colorF1,
                  width: 2,
                ),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _buildTab(
                    context,
                    ref,
                    index: 0,
                    title: '메시지',
                    isSelected: selectedTab == 0,
                  ),
                ),
                Expanded(
                  child: _buildTab(
                    context,
                    ref,
                    index: 1,
                    title: '강의노트',
                    isSelected: selectedTab == 1,
                  ),
                ),
              ],
            ),
          ),

          // 탭 내용
          Expanded(
            child: IndexedStack(
              index: selectedTab,
              children: [
                ChatMembersPage(),
                // _buildMessageTab(context, ref),
                _buildLectureNoteTab(context, ref),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTab(
    BuildContext context,
    WidgetRef ref, {
    required int index,
    required String title,
    required bool isSelected,
  }) {
    return InkWell(
      onTap: () {
        ref.read(messageTabIndexProvider.notifier).state = index;
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isSelected ? AppColors.primary : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: isSelected ? AppColors.primary : AppColors.black,
          ),
        ),
      ),
    );
  }

  // Widget _buildMessageTab(BuildContext context, WidgetRef ref) {
  //   final state = ref.watch(chatMembersProvider);
  //   final notifier = ref.read(chatMembersProvider.notifier);

  //   if (state.isLoading) {
  //     return const Center(child: CircularProgressIndicator());
  //   }

  //   if (state.errorMessage != null) {
  //     WidgetsBinding.instance.addPostFrameCallback((_) {
  //       showAppToast(context, state.errorMessage!);
  //     });

  //     return Center(
  //       child: Column(
  //         mainAxisSize: MainAxisSize.min,
  //         children: [
  //           const Text("불러오기에 실패했습니다."),
  //           const SizedBox(height: 10),
  //           TextButton(
  //             onPressed: () => notifier.refresh(),
  //             child: const Text("다시 시도"),
  //           ),
  //         ],
  //       ),
  //     );
  //   }

  //   final members = state.members;

  //   if (members.isEmpty) {
  //     return const Center(
  //       child: Text(
  //         "대화 목록이 비어 있습니다.",
  //         style: TextStyle(fontSize: 16, color: AppColors.color94),
  //       ),
  //     );
  //   }

  //   return ListView.separated(
  //     padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
  //     itemCount: members.length,
  //     separatorBuilder: (_, __) => const SizedBox(height: 10),
  //     itemBuilder: (context, index) {
  //       final m = members[index];

  //       return ChatMemberTile(
  //         member: m,
  //         onTap: () async {
  //           notifier.markRead(m.memberUserId);

  //           await context.push(
  //             "/chat",
  //             extra: ChatRouteArgs(
  //               memberUserId: m.memberUserId,
  //               memberName: m.memberName,
  //             ),
  //           );
  //         },
  //       );
  //     },
  //   );
  // }

  Widget _buildLectureNoteTab(BuildContext context, WidgetRef ref) {
    final state = ref.watch(lectureMembersProvider);
    final notifier = ref.read(lectureMembersProvider.notifier);

    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.errorMessage != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(state.errorMessage!),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () => notifier.refresh(),
              child: const Text("다시 시도"),
            ),
          ],
        ),
      );
    }

    final members = state.members;

    if (members.isEmpty) {
      return const Center(
        child: Text(
          "강의노트 목록이 비어 있습니다.",
          style: TextStyle(fontSize: 16, color: AppColors.color94),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
      itemCount: members.length,
      itemBuilder: (context, index) {
        final m = members[index];
        final memberId = (m.memberId ?? "").trim();
        final memberName = (m.memberName ?? "회원").trim();

        return MemberCard(
          name: memberName.isEmpty ? "회원" : memberName,
          imageUrl: m.profileImage,
          onTap: () {
            context.push(
              "/lecture-notes",
              extra: LectureNotesRouteArgs(
                memberId: memberId,
                memberName: memberName.isEmpty ? "회원" : memberName,
              ),
            );
          },
          onActionTap: () {
            context.push(
              "/lecture-notes",
              extra: LectureNotesRouteArgs(
                memberId: memberId,
                memberName: memberName.isEmpty ? "회원" : memberName,
              ),
            );
          },
        );
      },
    );
  }
}
