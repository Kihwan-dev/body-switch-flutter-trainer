import "package:body_switch_flutter_trainer/features/home/data/dto/branch_room_dto.dart";
import "package:body_switch_flutter_trainer/features/home/data/dto/course_ticket_dto.dart";
import "package:body_switch_flutter_trainer/features/home/data/dto/reservation_create_request_dto.dart";
import "package:body_switch_flutter_trainer/features/members/data/dto/member_dto.dart";

import "../dto/branch_dto.dart";
import "../dto/lesson_calendar_dto.dart";
import "../dto/lesson_detail_dto.dart";

abstract class HomeRemoteDataSource {
  Future<List<LessonCalendarDto>> fetchLessonCalendar({
    int? branchId,
    required String classDateFrom,
    required String classDateTo,
  });

  Future<List<BranchDto>> fetchBranches();

  Future<LessonDetailDto> fetchLessonDetail({
    required int id,
  });

  Future<void> changeClassTime({
    required int courseClassTimeId,
    required String startTime,
  });

  Future<void> saveMemo({
    required int id,
    required String memo,
  });

  Future<void> cancelLesson({
    required int courseClassTimeId,
  });

  Future<void> cancelReservation({
    required int courseClassTimeId,
    required int memberReservationID,
  });

  Future<void> changeLessonStatus({
    required int courseClassTimeId,
    required int memberReservationID,
    required String status,
  });

  Future<List<CourseTicketDto>> fetchCourseTickets({
    int? branchId,
    required String classType,
  });

  Future<List<MemberDto>> fetchMembersByTickets({
    required List<int> ticketIds,
    required String classType,
  });

  Future<List<MemberDto>> fetchMembers({
    int? branchId,
    required String classType,
    String searchInput,
  });

  Future<List<BranchRoomDto>> fetchBranchRooms({
    required int branchId,
  });

  Future<void> createReservation({
    required ReservationCreateRequestDto dto,
  });

  Future<MemberDetailDto> fetchMemberDetail({
    required String memberId,
    required int branchId,
    required String classType,
    String searchInput,
  });
}
