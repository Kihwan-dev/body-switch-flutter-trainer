import "../../domain/entities/branch_room_entity.dart";
import "../../domain/entities/course_ticket_entity.dart";
import "../../../members/domain/entities/member_entity.dart";

const Object _unset = Object();

class ReservationState {
  final bool isLoading;
  final bool isSubmitting;
  final String? errorMessage;

  final String classType;

  final List<BranchRoomEntity> rooms;
  final List<CourseTicketEntity> tickets;
  final List<MemberEntity> members;

  final BranchRoomEntity? selectedRoom;
  final MemberEntity? selectedMember;
  final MemberTicketEntity? selectedTicket;

  final MemberDetailEntity? memberDetail;

  const ReservationState({
    this.isLoading = false,
    this.isSubmitting = false,
    this.errorMessage,
    this.classType = "PRIVATE_LESSON",
    this.rooms = const [],
    this.tickets = const [],
    this.members = const [],
    this.selectedRoom,
    this.selectedMember,
    this.selectedTicket,
    this.memberDetail,
  });

  factory ReservationState.initial() => const ReservationState();

  ReservationState copyWith({
    bool? isLoading,
    bool? isSubmitting,
    Object? errorMessage = _unset,
    String? classType,
    List<BranchRoomEntity>? rooms,
    List<CourseTicketEntity>? tickets,
    List<MemberEntity>? members,
    Object? selectedRoom = _unset,
    Object? selectedMember = _unset,
    Object? selectedTicket = _unset,
    Object? memberDetail = _unset,
  }) {
    return ReservationState(
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: errorMessage == _unset ? this.errorMessage : errorMessage as String?,
      classType: classType ?? this.classType,
      rooms: rooms ?? this.rooms,
      tickets: tickets ?? this.tickets,
      members: members ?? this.members,
      selectedRoom: selectedRoom == _unset ? this.selectedRoom : selectedRoom as BranchRoomEntity?,
      selectedMember: selectedMember == _unset ? this.selectedMember : selectedMember as MemberEntity?,
      selectedTicket: selectedTicket == _unset ? this.selectedTicket : selectedTicket as MemberTicketEntity?,
      memberDetail: memberDetail == _unset ? this.memberDetail : memberDetail as MemberDetailEntity?,
    );
  }
}
