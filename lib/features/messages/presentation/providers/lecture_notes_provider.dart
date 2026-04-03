import "package:flutter_riverpod/flutter_riverpod.dart";

import "lecture_notes_notifier.dart";
import "lecture_notes_state.dart";

final lectureNotesProvider = NotifierProviderFamily<LectureNotesNotifier, LectureNotesState, String>(
  LectureNotesNotifier.new,
);
