class ReservationStatusRequestDto {
  final int courseClassTimeId;
  final int memberReservationID;
  final String status;

  const ReservationStatusRequestDto({
    required this.courseClassTimeId,
    required this.memberReservationID,
    required this.status,
  });

  Map<String, dynamic> toJson() => {
        "courseClassTimeId": courseClassTimeId,
        "memberReservationID": memberReservationID,
        "status": status,
      };
}
