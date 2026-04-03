class SearchMemberRouteArgs {
  final int? branchId;
  final String classType;

  const SearchMemberRouteArgs({
    required this.classType,
    this.branchId,
  });

  @override
  bool operator ==(Object other) {
    return other is SearchMemberRouteArgs && other.branchId == branchId && other.classType == classType;
  }

  @override
  int get hashCode => Object.hash(branchId, classType);
}
