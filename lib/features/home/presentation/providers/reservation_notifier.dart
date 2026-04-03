import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";

import "../../di/home_providers.dart";
import "../../domain/entities/reservation_create_entity.dart";
import "../../domain/repositories/home_repository.dart";
import "../../domain/entities/branch_room_entity.dart";
import "../../../members/domain/entities/member_entity.dart";
import "branch_notifier.dart";
import "lesson_calendar_notifier.dart";
import "reservation_state.dart";
import "selected_month_provider.dart";

class ReservationNotifier extends StateNotifier<ReservationState> {
  ReservationNotifier(this.ref) : super(ReservationState.initial());

  final Ref ref;

  HomeRepository get _repo => ref.read(homeRepositoryProvider);

  void reset() {
    state = ReservationState.initial();
  }

  Future<void> loadInitial({
    required int branchId,
    String? initialMemberId,
    int? initialCourseTicketId,
  }) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      final rooms = await _repo.fetchBranchRooms(branchId: branchId);

      final tickets = await _repo.fetchCourseTickets(
        branchId: null,
        classType: state.classType,
      );

      final ticketIds = tickets.map((e) => e.ticketId).toList();

      final members = await _repo.fetchMembersByTickets(
        ticketIds: ticketIds,
        classType: state.classType,
      );

      MemberEntity? selectedMember;
      if (initialMemberId != null) {
        for (final m in members) {
          if (m.memberId == initialMemberId) {
            selectedMember = m;
            break;
          }
        }
      }

      MemberTicketEntity? selectedTicket;
      if (selectedMember != null) {
        if (initialCourseTicketId != null) {
          for (final t in selectedMember.tickets) {
            if (t.courseTicketId == initialCourseTicketId) {
              selectedTicket = t;
              break;
            }
          }
        }
        selectedTicket ??= selectedMember.tickets.isNotEmpty ? selectedMember.tickets.first : null;
      }

      state = state.copyWith(
        isLoading: false,
        rooms: rooms,
        tickets: tickets,
        members: members,
        selectedRoom: null,
        selectedMember: selectedMember,
        selectedTicket: selectedTicket,
        memberDetail: null,
      );
    } catch (e, st) {
      debugPrint("[Reservation] loadInitial error: $e");
      debugPrintStack(stackTrace: st);

      state = state.copyWith(isLoading: false, errorMessage: "$e");
    }
  }

  Future<void> changeClassType({
    required int branchId,
    required String classType,
    String? initialMemberId,
    int? initialCourseTicketId,
  }) async {
    state = state.copyWith(
      classType: classType,
      selectedMember: null,
      selectedTicket: null,
      memberDetail: null,
    );

    await loadInitial(
      branchId: branchId,
      initialMemberId: initialMemberId,
      initialCourseTicketId: initialCourseTicketId,
    );
  }

  void selectRoom(BranchRoomEntity room) {
    state = state.copyWith(selectedRoom: room);
  }

  void selectMember(MemberEntity member) {
    final nextTicket = member.tickets.isNotEmpty ? member.tickets.first : null;

    state = state.copyWith(
      selectedMember: member,
      selectedTicket: nextTicket,
    );
  }

  void selectTicket(MemberTicketEntity ticket) {
    state = state.copyWith(selectedTicket: ticket);
  }

  Future<void> submitReservation({
    required ReservationCreateEntity entity,
  }) async {
    if (state.isSubmitting) return;

    state = state.copyWith(isSubmitting: true, errorMessage: null);

    try {
      await _repo.createReservation(entity: entity);

      await _refreshHomeCalendarAfterSuccess();

      state = state.copyWith(isSubmitting: false);
    } catch (e, st) {
      debugPrint("[Reservation] submit error: $e");
      debugPrintStack(stackTrace: st);

      state = state.copyWith(isSubmitting: false, errorMessage: "$e");
      rethrow;
    }
  }

  Future<void> _refreshHomeCalendarAfterSuccess() async {
    final branchId = ref.read(selectedBranchProvider)?.branchId;
    if (branchId == null) return;

    final month = ref.read(selectedMonthProvider);

    await ref.read(lessonCalendarProvider.notifier).loadMonth(
          month: month,
          branchId: branchId,
        );
  }

  Future<void> loadMemberDetail({
    required int branchId,
    required String memberId,
    String searchInput = "",
  }) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      final detail = await _repo.fetchMemberDetail(
        memberId: memberId,
        branchId: branchId,
        classType: state.classType,
        searchInput: searchInput,
      );

      state = state.copyWith(
        isLoading: false,
        memberDetail: detail,
      );
    } catch (e, st) {
      debugPrint("[Reservation] loadMemberDetail error: $e");
      debugPrintStack(stackTrace: st);

      state = state.copyWith(isLoading: false, errorMessage: "$e");
    }
  }
}
