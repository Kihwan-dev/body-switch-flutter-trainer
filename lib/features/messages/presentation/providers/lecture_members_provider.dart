import "package:flutter_riverpod/flutter_riverpod.dart";
import "lecture_members_notifier.dart";
import "lecture_members_state.dart";

final lectureMembersProvider = NotifierProvider<LectureMembersNotifier, LectureMembersState>(
  LectureMembersNotifier.new,
);
