import "package:body_switch_flutter_trainer/features/home/data/dto/branch_room_dto.dart";
import "package:body_switch_flutter_trainer/features/home/data/dto/course_ticket_dto.dart";
import "package:body_switch_flutter_trainer/features/home/data/dto/lesson_detail_dto.dart";
import "package:body_switch_flutter_trainer/features/home/data/dto/reservation_create_request_dto.dart";
import "package:body_switch_flutter_trainer/features/home/data/dto/reservation_status_request_dto.dart";
import "package:body_switch_flutter_trainer/features/members/data/dto/member_dto.dart";
import "package:dio/dio.dart";
import "package:flutter/material.dart";

import "../dto/branch_dto.dart";
import "../dto/lesson_calendar_dto.dart";
import "home_remote_data_source.dart";

class HomeRemoteDataSourceImpl implements HomeRemoteDataSource {
  final Dio dio;

  HomeRemoteDataSourceImpl(this.dio);

  @override
  Future<List<LessonCalendarDto>> fetchLessonCalendar({
    int? branchId,
    required String classDateFrom,
    required String classDateTo,
  }) async {
    final res = await dio.get(
      "/trainer/api/v1/course/classes",
      queryParameters: {
        if (branchId != null) "branchId": branchId,
        "classDateFrom": classDateFrom,
        "classDateTo": classDateTo,
      },
    );

    final data = res.data;

    if (data is List) {
      return data.whereType<Map>().map((e) => LessonCalendarDto.fromJson(e.cast<String, dynamic>())).toList();
    }

    if (data is Map<String, dynamic>) {
      final list = data["data"];
      if (list is List) {
        return list.whereType<Map>().map((e) => LessonCalendarDto.fromJson(e.cast<String, dynamic>())).toList();
      }
    }

    return [];
  }

  @override
  Future<List<BranchDto>> fetchBranches() async {
    final res = await dio.get("/trainer/api/v1/branches");
    final data = res.data;

    if (data is List) {
      return data.whereType<Map>().map((e) => BranchDto.fromJson(e.cast<String, dynamic>())).toList();
    }

    return [];
  }

  @override
  Future<LessonDetailDto> fetchLessonDetail({required int id}) async {
    final res = await dio.get("/trainer/api/v1/course/classes/$id");
    debugPrint("[DIO] ${res.statusCode} GET ${res.requestOptions.uri}");
    debugPrint("[DIO] data=${res.data}");
    final data = res.data;

    if (data is Map<String, dynamic>) {
      return LessonDetailDto.fromJson(data);
    }
    if (data is Map) {
      return LessonDetailDto.fromJson(data.cast<String, dynamic>());
    }

    throw Exception("Invalid lesson detail response");
  }

  @override
  Future<void> changeClassTime({
    required int courseClassTimeId,
    required String startTime,
  }) async {
    try {
      final res = await dio.put(
        "/trainer/api/v1/course/classes/$courseClassTimeId",
        data: {"startTime": startTime},
      );
      debugPrint("[DIO] ${res.statusCode} PUT ${res.requestOptions.uri}");
      debugPrint("[DIO] data=${res.data}");
    } on DioException catch (e) {
      debugPrint("[DIO] ${e.response?.statusCode} ${e.requestOptions.method} ${e.requestOptions.uri}");
      debugPrint("[DIO] data=${e.response?.data}");
      rethrow;
    }
  }

  @override
  Future<void> saveMemo({
    required int id,
    required String memo,
  }) async {
    try {
      await dio.patch(
        "/trainer/api/v1/course/classes/$id/memo",
        queryParameters: {"memo": memo},
      );
    } on DioException catch (e) {
      debugPrint("[DIO] ${e.response?.statusCode} ${e.requestOptions.method} ${e.requestOptions.uri}");
      debugPrint("[DIO] data=${e.response?.data}");
      rethrow;
    }
  }

  @override
  Future<void> cancelLesson({
    required int courseClassTimeId,
  }) async {
    try {
      await dio.delete("/trainer/api/v1/course/classes/$courseClassTimeId");
    } on DioException catch (e) {
      debugPrint("[DIO] ${e.response?.statusCode} ${e.requestOptions.method} ${e.requestOptions.uri}");
      debugPrint("[DIO] data=${e.response?.data}");
      rethrow;
    }
  }

  @override
  Future<void> cancelReservation({
    required int courseClassTimeId,
    required int memberReservationID,
  }) async {
    try {
      await dio.delete(
        "/trainer/api/v1/course/classes/cancel/member/reservation",
        queryParameters: {
          "courseClassTimeId": courseClassTimeId,
          "memberReservationID": memberReservationID,
        },
      );
    } on DioException catch (e) {
      debugPrint("[DIO] ${e.response?.statusCode} ${e.requestOptions.method} ${e.requestOptions.uri}");
      debugPrint("[DIO] data=${e.response?.data}");
      rethrow;
    }
  }

  @override
  Future<void> changeLessonStatus({
    required int courseClassTimeId,
    required int memberReservationID,
    required String status,
  }) async {
    final dto = ReservationStatusRequestDto(
      courseClassTimeId: courseClassTimeId,
      memberReservationID: memberReservationID,
      status: status,
    );

    try {
      await dio.post(
        "/trainer/api/v1/course/classes/member/reservation/status",
        data: dto.toJson(),
      );
    } on DioException catch (e) {
      debugPrint("[DIO] ${e.response?.statusCode} ${e.requestOptions.method} ${e.requestOptions.uri}");
      debugPrint("[DIO] data=${e.response?.data}");
      rethrow;
    }
  }

  @override
  Future<List<CourseTicketDto>> fetchCourseTickets({
    int? branchId,
    required String classType,
  }) async {
    try {
      final res = await dio.get(
        "/trainer/api/v1/course/tickets",
        queryParameters: {
          if (branchId != null) "branchId": branchId,
          "classType": classType,
        },
      );

      final data = res.data;

      if (data is List) {
        return data.whereType<Map>().map((e) => CourseTicketDto.fromJson(e.cast<String, dynamic>())).toList();
      }

      if (data is Map<String, dynamic>) {
        final list = data["data"];
        if (list is List) {
          return list.whereType<Map>().map((e) => CourseTicketDto.fromJson(e.cast<String, dynamic>())).toList();
        }
      }

      return [];
    } on DioException catch (e) {
      debugPrint("[DIO] ${e.response?.statusCode} ${e.requestOptions.method} ${e.requestOptions.uri}");
      debugPrint("[DIO] data=${e.response?.data}");
      rethrow;
    }
  }

  @override
  Future<List<MemberDto>> fetchMembersByTickets({
    required List<int> ticketIds,
    required String classType,
  }) async {
    try {
      final res = await dio.get(
        "/trainer/api/v1/members",
        queryParameters: {
          "tickets": ticketIds,
          "classType": classType,
        },
      );

      final data = res.data;

      if (data is List) {
        return data.whereType<Map>().map((e) => MemberDto.fromJson(e.cast<String, dynamic>())).toList();
      }

      if (data is Map<String, dynamic>) {
        final list = data["data"];
        if (list is List) {
          return list.whereType<Map>().map((e) => MemberDto.fromJson(e.cast<String, dynamic>())).toList();
        }
      }

      return [];
    } on DioException catch (e) {
      debugPrint("[DIO] ${e.response?.statusCode} ${e.requestOptions.method} ${e.requestOptions.uri}");
      debugPrint("[DIO] data=${e.response?.data}");
      rethrow;
    }
  }

  @override
  Future<List<MemberDto>> fetchMembers({
    int? branchId,
    required String classType,
    String searchInput = "",
  }) async {
    try {
      final query = <String, dynamic>{
        "classType": classType,
      };

      if (branchId != null) {
        query["branchId"] = branchId;
      }

      final trimmed = searchInput.trim();
      if (trimmed.isNotEmpty) {
        query["searchInput"] = trimmed;
      }

      final res = await dio.get(
        "/trainer/api/v1/members",
        queryParameters: query,
      );

      final data = res.data;

      if (data is List) {
        return data.whereType<Map>().map((e) => MemberDto.fromJson(e.cast<String, dynamic>())).toList();
      }

      if (data is Map<String, dynamic>) {
        final list = data["data"];
        if (list is List) {
          return list.whereType<Map>().map((e) => MemberDto.fromJson(e.cast<String, dynamic>())).toList();
        }
      }

      return [];
    } on DioException catch (e) {
      debugPrint("[DIO] ${e.response?.statusCode} ${e.requestOptions.method} ${e.requestOptions.uri}");
      debugPrint("[DIO] data=${e.response?.data}");
      rethrow;
    }
  }

  @override
  Future<List<BranchRoomDto>> fetchBranchRooms({
    required int branchId,
  }) async {
    try {
      final res = await dio.get("/trainer/api/v1/branches/$branchId/rooms");

      final data = res.data;

      if (data is List) {
        return data.whereType<Map>().map((e) => BranchRoomDto.fromJson(e.cast<String, dynamic>())).toList();
      }

      if (data is Map<String, dynamic>) {
        final list = data["data"];
        if (list is List) {
          return list.whereType<Map>().map((e) => BranchRoomDto.fromJson(e.cast<String, dynamic>())).toList();
        }
      }

      return [];
    } on DioException catch (e) {
      debugPrint("[DIO] ${e.response?.statusCode} ${e.requestOptions.method} ${e.requestOptions.uri}");
      debugPrint("[DIO] data=${e.response?.data}");
      rethrow;
    }
  }

  @override
  Future<void> createReservation({
    required ReservationCreateRequestDto dto,
  }) async {
    try {
      final res = await dio.post(
        "/trainer/api/v1/course/classes",
        data: dto.toJson(),
      );

      debugPrint("[DIO] ${res.statusCode} POST ${res.requestOptions.uri}");
      debugPrint("[DIO] data=${res.data}");
    } on DioException catch (e) {
      debugPrint("[DIO] ${e.response?.statusCode} ${e.requestOptions.method} ${e.requestOptions.uri}");
      debugPrint("[DIO] data=${e.response?.data}");
      rethrow;
    }
  }

  @override
  Future<MemberDetailDto> fetchMemberDetail({
    required String memberId,
    required int branchId,
    required String classType,
    String searchInput = "",
  }) async {
    final queryParameters = <String, dynamic>{
      "branchId": branchId,
      "classType": classType,
    };

    if (searchInput.trim().isNotEmpty) {
      queryParameters["searchInput"] = searchInput.trim();
    }

    final res = await dio.get(
      "/trainer/api/v1/members/$memberId",
      queryParameters: queryParameters,
    );

    return MemberDetailDto.fromJson(res.data as Map<String, dynamic>);
  }
}
