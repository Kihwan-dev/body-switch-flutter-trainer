class ReservationMemberDetailRouteArgs {
  final String memberId;
  final String? memberName;

  const ReservationMemberDetailRouteArgs({
    required this.memberId,
    this.memberName,
  });

  @override
  bool operator ==(Object other) {
    return other is ReservationMemberDetailRouteArgs && other.memberId == memberId && other.memberName == memberName;
  }

  @override
  int get hashCode => Object.hash(memberId, memberName);
}
