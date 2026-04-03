class LectureNoteItem {
  final int lectureNoteId;
  final String trainerName;
  final String branchName;
  final String? profileImage;
  final String createdAt;
  final String note;
  final List<String> images;

  const LectureNoteItem({
    required this.lectureNoteId,
    required this.trainerName,
    required this.branchName,
    required this.profileImage,
    required this.createdAt,
    required this.note,
    required this.images,
  });
}

class LectureNotesState {
  final bool isLoading;
  final String? errorMessage;
  final List<LectureNoteItem> notes;

  const LectureNotesState({
    required this.isLoading,
    required this.errorMessage,
    required this.notes,
  });

  factory LectureNotesState.initial() {
    return const LectureNotesState(
      isLoading: true,
      errorMessage: null,
      notes: [],
    );
  }

  LectureNotesState copyWith({
    bool? isLoading,
    String? errorMessage,
    List<LectureNoteItem>? notes,
  }) {
    return LectureNotesState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      notes: notes ?? this.notes,
    );
  }
}
