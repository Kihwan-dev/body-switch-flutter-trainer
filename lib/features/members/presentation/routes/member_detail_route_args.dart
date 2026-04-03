class MemberDetailRouteArgs {
  final String memberId;
  final int branchId;
  final String classType;

  final String? memberName;
  final String? branchName;

  const MemberDetailRouteArgs({
    required this.memberId,
    required this.branchId,
    required this.classType,
    this.memberName,
    this.branchName,
  });
}
