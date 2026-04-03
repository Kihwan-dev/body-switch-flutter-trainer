import "package:dio/dio.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";

import "../../../home/di/home_providers.dart";
import "../../../members/domain/entities/member_entity.dart";
import "lecture_members_state.dart";

class LectureMembersNotifier extends Notifier<LectureMembersState> {
  static const String _classType = "PRIVATE_LESSON";

  @override
  LectureMembersState build() {
    state = LectureMembersState.initial();
    _fetch();
    return state;
  }

  Future<void> refresh() async {
    await _fetch();
  }

  Future<void> _fetch() async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      final repo = ref.read(homeRepositoryProvider);

      final tickets = await repo.fetchCourseTickets(
        branchId: null,
        classType: _classType,
      );

      final ticketIds = tickets.map((e) => e.ticketId).toList();
      if (ticketIds.isEmpty) {
        state = state.copyWith(isLoading: false, members: const []);
        return;
      }

      final List<MemberEntity> members = await repo.fetchMembersByTickets(
        ticketIds: ticketIds,
        classType: _classType,
      );

      state = state.copyWith(isLoading: false, members: members);
    } catch (e) {
      final msg = _mapErrorToMessage(e);
      state = state.copyWith(isLoading: false, errorMessage: msg);
    }
  }

  String _mapErrorToMessage(Object e) {
    if (e is DioException) {
      final code = e.response?.statusCode;
      if (code == 500) return "서비스 오류입니다. 다시 시도하십시오!";
      if (code == 401 || code == 403) return "로그인이 만료되었습니다.";
    }
    return "불러오기에 실패했습니다.";
  }
}
