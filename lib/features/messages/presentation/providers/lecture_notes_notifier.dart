import "package:flutter/foundation.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";

import "lecture_notes_state.dart";

class LectureNotesNotifier extends FamilyNotifier<LectureNotesState, String> {
  static const bool _useMock = kDebugMode;

  String get memberId => arg;

  @override
  LectureNotesState build(String arg) {
    state = LectureNotesState.initial();
    _fetch();
    return state;
  }

  Future<void> refresh() async {
    await _fetch();
  }

  Future<void> deleteByIndex(int index) async {
    if (index < 0 || index >= state.notes.length) return;

    final next = [...state.notes]..removeAt(index);
    state = state.copyWith(notes: next);

    if (_useMock) return;

    // TODO: 실서버 삭제 API 호출 후 실패 시 롤백 정책을 AOS 기준으로 맞추기
  }

  Future<void> _fetch() async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    if (_useMock) {
      await Future<void>.delayed(const Duration(milliseconds: 350));
      state = state.copyWith(
        isLoading: false,
        notes: _mockNotes(),
      );
      return;
    }

    try {
      // TODO: repo 연결 후 memberId로 목록 조회
      state = state.copyWith(isLoading: false, notes: const []);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: "불러오기에 실패했습니다.");
    }
  }

  List<LectureNoteItem> _mockNotes() {
    return const [
      LectureNoteItem(
        lectureNoteId: 1,
        trainerName: "정우성 강사",
        branchName: "센트리얼 필라테스 강남구청점",
        profileImage: null,
        createdAt: "2022.08.10 수 오전 11:30",
        note:
            "별과 같이 산야에 피어나는 군영과 같이 이상은 실로 인간의 부패를 방지하는 소금이라 할지니 인생에 가치를 주는 그들은 피가 더운지라 실현에 대한 자신과 용기가 있다 그러므로 그들은 이상의 보배를 능히 품으며 그들의 이상은 아름답고 소담스러운 열매를 맺어 우리 인생을 풍부하게 하는 것이다",
        images: [
          "https://via.placeholder.com/400x300",
          "https://via.placeholder.com/400x300",
        ],
      ),
    ];
  }
}
