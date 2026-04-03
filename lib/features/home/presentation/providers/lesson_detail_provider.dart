import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";

import "../../di/home_providers.dart";
import "../../domain/entities/lesson_detail_entity.dart";
import "../../domain/repositories/home_repository.dart";

final lessonDetailProvider = AsyncNotifierProviderFamily<LessonDetailNotifier, LessonDetailEntity, int>(
  LessonDetailNotifier.new,
);

class LessonDetailNotifier extends FamilyAsyncNotifier<LessonDetailEntity, int> {
  late final HomeRepository _repo;

  bool _isChangingTime = false;
  bool _isSavingMemo = false;

  bool _isCancellingLesson = false;
  bool _isCancellingReservation = false;
  bool _isChangingStatus = false;

  @override
  Future<LessonDetailEntity> build(int lessonId) async {
    _repo = ref.read(homeRepositoryProvider);
    return _repo.fetchLessonDetail(id: lessonId);
  }

  Future<void> refresh() async {
    debugPrint("[DETAIL] refresh start");

    final lessonId = arg;
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _repo.fetchLessonDetail(id: lessonId));
  }

  Future<void> changeClassTime({required String startTime}) async {
    if (_isChangingTime) return;
    _isChangingTime = true;

    final lessonId = arg;

    try {
      await _repo.changeClassTime(
        courseClassTimeId: lessonId,
        startTime: startTime,
      );
      await refresh();
    } finally {
      _isChangingTime = false;
    }
  }

  Future<void> saveMemo({
    required int courseClassId,
    required String memo,
  }) async {
    if (_isSavingMemo) return;
    _isSavingMemo = true;

    try {
      await _repo.saveMemo(
        id: courseClassId,
        memo: memo,
      );
    } finally {
      _isSavingMemo = false;
    }
  }

  Future<void> cancelLesson({
    required int courseClassTimeId,
  }) async {
    if (_isCancellingLesson) return;
    _isCancellingLesson = true;

    try {
      await _repo.cancelLesson(courseClassTimeId: courseClassTimeId);
    } finally {
      _isCancellingLesson = false;
    }
  }

  Future<void> cancelReservation({
    required int courseClassTimeId,
    required int memberReservationID,
  }) async {
    if (_isCancellingReservation) return;
    _isCancellingReservation = true;

    try {
      await _repo.cancelReservation(
        courseClassTimeId: courseClassTimeId,
        memberReservationID: memberReservationID,
      );
    } finally {
      _isCancellingReservation = false;
    }
  }

  Future<void> changeLessonStatus({
    required int courseClassTimeId,
    required int memberReservationID,
    required String status,
  }) async {
    if (_isChangingStatus) return;
    _isChangingStatus = true;

    try {
      await _repo.changeLessonStatus(
        courseClassTimeId: courseClassTimeId,
        memberReservationID: memberReservationID,
        status: status,
      );
    } finally {
      _isChangingStatus = false;
    }
  }
}
