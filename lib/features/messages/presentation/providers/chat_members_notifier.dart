import "package:flutter/foundation.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";

import "../../di/messages_providers.dart";
import "../../domain/entities/chat_entity.dart";
import "../utils/chat_error_policy.dart";
import "chat_members_state.dart";

class ChatMembersNotifier extends Notifier<ChatMembersState> {
  static const bool _useMock = kDebugMode;

  @override
  ChatMembersState build() {
    state = ChatMembersState.initial();
    _fetch();
    return state;
  }

  Future<void> refresh() async {
    await _fetch();
  }

  void markRead(int memberUserId) {
    final next = state.members.map((m) {
      if (m.memberUserId == memberUserId) {
        return ChatMemberEntity(
          read: true,
          memberId: m.memberId,
          memberUserId: m.memberUserId,
          memberName: m.memberName,
          profileImage: m.profileImage,
          latestMessage: m.latestMessage,
          receivedDate: m.receivedDate,
        );
      }
      return m;
    }).toList();

    state = state.copyWith(members: next);
  }

  Future<void> _fetch() async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    if (_useMock) {
      final members = _mockMembers();
      _sortByReceivedDateDesc(members);
      state = state.copyWith(isLoading: false, members: members);
      return;
    }

    try {
      final repo = ref.read(chatRepositoryProvider);
      final members = await repo.fetchChatMembers();
      _sortByReceivedDateDesc(members);
      state = state.copyWith(isLoading: false, members: members);
    } catch (e) {
      await applyAuthPolicyIfNeeded(ref, e);
      state = state.copyWith(isLoading: false, errorMessage: mapChatErrorToMessage(e));
    }
  }

  void _sortByReceivedDateDesc(List<ChatMemberEntity> list) {
    list.sort((a, b) {
      final da = DateTime.tryParse(a.receivedDate ?? "");
      final db = DateTime.tryParse(b.receivedDate ?? "");
      if (da == null && db == null) return 0;
      if (da == null) return 1;
      if (db == null) return -1;
      return db.compareTo(da);
    });
  }

  List<ChatMemberEntity> _mockMembers() {
    return [
      ChatMemberEntity(
        read: false,
        memberId: "101",
        memberUserId: 10001,
        memberName: "김회원",
        profileImage: null,
        latestMessage: "선생님 오늘 예약 가능한 시간 있을까요?\n오후 7시쯤 가능할지 문의드려요.",
        receivedDate: "2026-01-27T09:12:00.000",
      ),
      ChatMemberEntity(
        read: true,
        memberId: "102",
        memberUserId: 10002,
        memberName: "박회원",
        profileImage: null,
        latestMessage: "네 확인했습니다. 감사합니다!",
        receivedDate: "2026-01-26T21:05:00.000",
      ),
      ChatMemberEntity(
        read: false,
        memberId: "103",
        memberUserId: 10003,
        memberName: "이회원",
        profileImage: null,
        latestMessage: "수업 취소 규정이 어떻게 되나요?",
        receivedDate: "2026-01-25T10:00:00.000",
      ),
      ChatMemberEntity(
        read: true,
        memberId: "104",
        memberUserId: 10004,
        memberName: "최회원(긴이름 테스트용) 최회원(긴이름 테스트용)",
        profileImage: null,
        latestMessage: "메세지 길이 2줄 처리 테스트입니다. 메세지 길이 2줄 처리 테스트입니다. 메세지 길이 2줄 처리 테스트입니다.",
        receivedDate: "2026-01-24T08:45:00.000",
      ),
    ];
  }
}
