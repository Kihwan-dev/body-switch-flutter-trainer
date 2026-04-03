class CourseTicketEntity {
  final int ticketId;
  final String ticketName;
  final int usageCount;
  final int usagePeriod;

  const CourseTicketEntity({
    required this.ticketId,
    required this.ticketName,
    required this.usageCount,
    required this.usagePeriod,
  });
}
