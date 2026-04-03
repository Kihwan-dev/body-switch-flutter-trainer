import "../providers/lecture_notes_state.dart";

class CreateNoteRouteArgs {
  final String memberId;
  final String memberName;
  final LectureNoteItem? note;

  const CreateNoteRouteArgs({
    required this.memberId,
    required this.memberName,
    this.note,
  });

  bool get isEdit => note != null;
}
