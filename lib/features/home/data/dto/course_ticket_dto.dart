import 'package:body_switch_flutter_trainer/features/home/domain/entities/course_ticket_entity.dart';

class CourseTicketDto {
  final int ticketId;
  final String ticketName;
  final int usageCount;
  final int usagePeriod;

  const CourseTicketDto({
    required this.ticketId,
    required this.ticketName,
    required this.usageCount,
    required this.usagePeriod,
  });

  factory CourseTicketDto.fromJson(Map<String, dynamic> json) {
    return CourseTicketDto(
      ticketId: json["ticketId"] as int,
      ticketName: json["ticketName"] as String,
      usageCount: json["usageCount"] as int,
      usagePeriod: json["usagePeriod"] as int,
    );
  }

  CourseTicketEntity toEntity() {
    return CourseTicketEntity(
      ticketId: ticketId,
      ticketName: ticketName,
      usageCount: usageCount,
      usagePeriod: usagePeriod,
    );
  }
}
