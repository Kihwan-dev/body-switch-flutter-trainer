import "package:body_switch_flutter_trainer/features/home/data/dto/reservation_create_request_dto.dart";
import "package:body_switch_flutter_trainer/features/home/domain/entities/branch_room_entity.dart";
import "package:body_switch_flutter_trainer/features/home/domain/entities/course_ticket_entity.dart";
import "package:body_switch_flutter_trainer/features/home/domain/entities/lesson_detail_entity.dart";
import "package:body_switch_flutter_trainer/features/home/domain/entities/reservation_create_entity.dart";
import "package:body_switch_flutter_trainer/features/members/domain/entities/member_entity.dart";

import "../../domain/entities/branch_entity.dart";
import "../../domain/entities/lesson_calendar_entity.dart";
import "../../domain/repositories/home_repository.dart";
import "../datasources/home_remote_data_source.dart";

class HomeRepositoryImpl implements HomeRepository {
  final HomeRemoteDataSource remote;

  HomeRepositoryImpl(this.remote);

  @override
  Future<List<LessonCalendarEntity>> fetchLessonCalendar({
    int? branchId,
    required String classDateFrom,
    required String classDateTo,
  }) async {
    final dtos = await remote.fetchLessonCalendar(
      branchId: branchId,
      classDateFrom: classDateFrom,
      classDateTo: classDateTo,
    );

    // LessonCalendarDto에 toEntity()가 이미 있는 구조라면 그대로 사용
    return dtos.map((e) => e.toEntity()).toList();
  }

  @override
  Future<List<BranchEntity>> fetchBranches() async {
    final dtos = await remote.fetchBranches();
    return dtos.map((e) => e.toEntity()).toList();
  }

  @override
  Future<LessonDetailEntity> fetchLessonDetail({required int id}) async {
    final dto = await remote.fetchLessonDetail(id: id);
    return dto.toEntity();
  }

  @override
  Future<void> changeClassTime({
    required int courseClassTimeId,
    required String startTime,
  }) async {
    await remote.changeClassTime(
      courseClassTimeId: courseClassTimeId,
      startTime: startTime,
    );
  }

  @override
  Future<void> saveMemo({
    required int id,
    required String memo,
  }) async {
    await remote.saveMemo(
      id: id,
      memo: memo,
    );
  }

  @override
  Future<void> cancelLesson({
    required int courseClassTimeId,
  }) async {
    await remote.cancelLesson(courseClassTimeId: courseClassTimeId);
  }

  @override
  Future<void> cancelReservation({
    required int courseClassTimeId,
    required int memberReservationID,
  }) async {
    await remote.cancelReservation(
      courseClassTimeId: courseClassTimeId,
      memberReservationID: memberReservationID,
    );
  }

  @override
  Future<void> changeLessonStatus({
    required int courseClassTimeId,
    required int memberReservationID,
    required String status,
  }) async {
    await remote.changeLessonStatus(
      courseClassTimeId: courseClassTimeId,
      memberReservationID: memberReservationID,
      status: status,
    );
  }

  @override
  Future<List<CourseTicketEntity>> fetchCourseTickets({
    int? branchId,
    required String classType,
  }) async {
    final dtos = await remote.fetchCourseTickets(
      branchId: branchId,
      classType: classType,
    );

    return dtos.map((e) => e.toEntity()).toList();
  }

  @override
  Future<List<MemberEntity>> fetchMembersByTickets({
    required List<int> ticketIds,
    required String classType,
  }) async {
    final dtos = await remote.fetchMembersByTickets(
      ticketIds: ticketIds,
      classType: classType,
    );

    return dtos.map((e) => e.toEntity()).toList();
  }

  @override
  Future<List<MemberEntity>> fetchMembers({
    int? branchId,
    required String classType,
    String searchInput = "",
  }) async {
    final dtos = await remote.fetchMembers(
      branchId: branchId,
      classType: classType,
      searchInput: searchInput,
    );
    return dtos.map((e) => e.toEntity()).toList();
  }

  @override
  Future<List<BranchRoomEntity>> fetchBranchRooms({
    required int branchId,
  }) async {
    final dtos = await remote.fetchBranchRooms(branchId: branchId);

    return dtos.map((e) => e.toEntity()).toList();
  }

  @override
  Future<void> createReservation({
    required ReservationCreateEntity entity,
  }) async {
    final dto = ReservationCreateRequestDto.fromEntity(entity);
    await remote.createReservation(dto: dto);
  }

  @override
  Future<MemberDetailEntity> fetchMemberDetail({
    required String memberId,
    required int branchId,
    required String classType,
    String searchInput = "",
  }) async {
    final dto = await remote.fetchMemberDetail(
      memberId: memberId,
      branchId: branchId,
      classType: classType,
      searchInput: searchInput,
    );
    return dto.toEntity();
  }
}
