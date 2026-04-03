class ReservationCreateEntity {
  final int branchId;
  final String classType; // "PRIVATE_LESSON" | "GROUP_LESSON"
  final String className;
  final int ticketId;
  final int memberCourseTicketId; // AOS 정책: 기본 0
  final int exerciseRoomId;
  final String reservationDate; // "yyyy-MM-dd"
  final String startTime; // "HH:mm"
  final String memberId;
  final String memo;

  const ReservationCreateEntity({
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
}
