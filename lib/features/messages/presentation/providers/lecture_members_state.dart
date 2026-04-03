import "package:body_switch_flutter_trainer/features/members/domain/entities/member_entity.dart";

class LectureMembersState {
  final bool isLoading;
  final String? errorMessage;
  final List<MemberEntity> members;

  const LectureMembersState({
    required this.isLoading,
    required this.errorMessage,
    required this.members,
  });

  factory LectureMembersState.initial() {
    return const LectureMembersState(
      isLoading: true,
      errorMessage: null,
      members: [],
    );
  }

  LectureMembersState copyWith({
    bool? isLoading,
    String? errorMessage,
    List<MemberEntity>? members,
  }) {
    return LectureMembersState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      members: members ?? this.members,
    );
  }
}
