import "package:dio/dio.dart";
import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";

import "../../../../core/theme/app_colors.dart";
import "../providers/lesson_detail_provider.dart";

class LessonMemoPage extends ConsumerStatefulWidget {
  final int lessonId;
  final String initialMemo;

  const LessonMemoPage({
    super.key,
    required this.lessonId,
    required this.initialMemo,
  });

  @override
  ConsumerState<LessonMemoPage> createState() => _LessonMemoPageState();
}

class _LessonMemoPageState extends ConsumerState<LessonMemoPage> {
  late final TextEditingController _controller;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialMemo);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_isSaving) return;

    final memo = _controller.text; // AOS처럼 입력 그대로 저장 시도
    final detail = ref.read(lessonDetailProvider(widget.lessonId)).value;
    final courseClassId = detail?.courseClassId;

    if (courseClassId == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("수업 정보를 불러오지 못했습니다. 다시 시도해주세요.")),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      await ref.read(lessonDetailProvider(widget.lessonId).notifier).saveMemo(
            courseClassId: courseClassId,
            memo: memo,
          );

      if (!mounted) return;

      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) {
          return AlertDialog(
            title: const Text("저장 완료"),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text("확인"),
              ),
            ],
          );
        },
      );

      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;

      String message = "메모 저장 실패";
      if (e is DioException) {
        final data = e.response?.data;
        final serverMsg = (data is Map) ? data["message"]?.toString() : null;
        if (serverMsg != null && serverMsg.isNotEmpty) {
          message = serverMsg;
        } else {
          message = "메모 저장 실패: ${e.message}";
        }
      } else {
        message = "메모 저장 실패: $e";
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        surfaceTintColor: Colors.transparent,
        shape: const Border(
          bottom: BorderSide(
            color: AppColors.colorF1,
            width: 1,
          ),
        ),
        elevation: 0,
        title: const Text(
          "메모",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.black),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.black),
          onPressed: () => Navigator.of(context).pop(false),
        ),
        actions: [
          TextButton(
            onPressed: _isSaving ? null : _save,
            child: Text(
              _isSaving ? "저장중..." : "저장",
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(0),
        child: TextField(
          controller: _controller,
          maxLines: null,
          textAlignVertical: TextAlignVertical.top,
          expands: true,
          decoration: InputDecoration(
            filled: true,
            fillColor: AppColors.white,
            hintText: "회원 메모 내용이 출력되는 영역입니다.",
            hintStyle: const TextStyle(color: AppColors.color94),
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
          ),
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, height: 1.3),
        ),
      ),
    );
  }
}
