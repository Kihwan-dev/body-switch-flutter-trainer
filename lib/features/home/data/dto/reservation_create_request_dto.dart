import 'package:body_switch_flutter_trainer/features/home/domain/entities/reservation_create_entity.dart';

class ReservationCreateRequestDto {
  final int branchId;
  final String classType;
  final String className;
  final int ticketId;
  final int memberCourseTicketId;
  final int exerciseRoomId;
  final String reservationDate;
  final String startTime;
  final String memberId;
  final String memo;

  const ReservationCreateRequestDto({
    required this.branchId,
    required this.classType,
    required this.className,
    required this.ticketId,
    required this.memberCourseTicketId,
    required this.exerciseRoomId,
    required this.reservationDate,
    required this.startTime,
    required this.memberId,
    required this.memo,
  });

  factory ReservationCreateRequestDto.fromEntity(ReservationCreateEntity e) {
    return ReservationCreateRequestDto(
      branchId: e.branchId,
      classType: e.classType,
      className: e.className,
      ticketId: e.ticketId,
      memberCourseTicketId: e.memberCourseTicketId,
      exerciseRoomId: e.exerciseRoomId,
      reservationDate: e.reservationDate,
      startTime: e.startTime,
      memberId: e.memberId,
      memo: e.memo,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "branchId": branchId,
      "classType": classType,
      "className": className,
      "ticketId": ticketId,
      "memberCourseTicketId": memberCourseTicketId,
      "exerciseRoomId": exerciseRoomId,
      "reservationDate": reservationDate,
      "startTime": startTime,
      "memberId": memberId,
      "memo": memo,
    };
  }
}
