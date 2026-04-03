import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:go_router/go_router.dart";

import "package:body_switch_flutter_trainer/core/utils/app_toast.dart";
import "package:body_switch_flutter_trainer/core/theme/app_colors.dart";
import "package:body_switch_flutter_trainer/features/messages/presentation/providers/chat_members_provider.dart";
import "package:body_switch_flutter_trainer/features/messages/presentation/routes/chat_route_args.dart";
import "package:body_switch_flutter_trainer/features/messages/presentation/widgets/chat_member_tile.dart";

class ChatMembersPage extends ConsumerStatefulWidget {
  const ChatMembersPage({super.key});

  @override
  ConsumerState<ChatMembersPage> createState() => _ChatMembersPageState();
}

class _ChatMembersPageState extends ConsumerState<ChatMembersPage> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);

    final state = ref.watch(chatMembersProvider);
    final notifier = ref.read(chatMembersProvider.notifier);

    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.errorMessage != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        showAppToast(context, state.errorMessage!);
      });

      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("불러오기에 실패했습니다."),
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
          "대화 목록이 비어 있습니다.",
          style: TextStyle(fontSize: 16, color: AppColors.color94),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
      itemCount: members.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final m = members[index];

        return ChatMemberTile(
          member: m,
          onTap: () async {
            notifier.markRead(m.memberUserId);

            await context.push(
              "/chat",
              extra: ChatRouteArgs(
                memberUserId: m.memberUserId,
                memberName: m.memberName,
              ),
            );
          },
        );
      },
    );
  }
}
