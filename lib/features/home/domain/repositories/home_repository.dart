import "package:body_switch_flutter_trainer/features/home/domain/entities/branch_room_entity.dart";
import "package:body_switch_flutter_trainer/features/home/domain/entities/course_ticket_entity.dart";
import "package:body_switch_flutter_trainer/features/home/domain/entities/reservation_create_entity.dart";
import "package:body_switch_flutter_trainer/features/members/domain/entities/member_entity.dart";

import "../entities/branch_entity.dart";
import "../entities/lesson_calendar_entity.dart";
import "../entities/lesson_detail_entity.dart";

abstract class HomeRepository {
  Future<List<LessonCalendarEntity>> fetchLessonCalendar({
    int? branchId,
    required String classDateFrom,
    required String classDateTo,
  });

  Future<List<BranchEntity>> fetchBranches();

  Future<LessonDetailEntity> fetchLessonDetail({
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

  Future<List<CourseTicketEntity>> fetchCourseTickets({
    int? branchId,
    required String classType,
  });

  Future<List<MemberEntity>> fetchMembersByTickets({
    required List<int> ticketIds,
    required String classType,
  });

  Future<List<MemberEntity>> fetchMembers({
    int? branchId,
    required String classType,
    String searchInput,
  });

  Future<List<BranchRoomEntity>> fetchBranchRooms({
    required int branchId,
  });

  Future<void> createReservation({
    required ReservationCreateEntity entity,
  });

  Future<MemberDetailEntity> fetchMemberDetail({
    required String memberId,
    required int branchId,
    required String classType,
    String searchInput,
  });
}
