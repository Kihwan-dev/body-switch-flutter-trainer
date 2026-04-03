import "package:body_switch_flutter_trainer/features/messages/presentation/routes/create_notes_route_args.dart";
import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:flutter_svg/flutter_svg.dart";
import "package:go_router/go_router.dart";

import "../../../../core/theme/app_colors.dart";
import "../../../../core/utils/app_toast.dart";
import "../providers/lecture_notes_provider.dart";
import "../providers/lecture_notes_state.dart";

class LectureNotesPage extends ConsumerWidget {
  final String? memberId;
  final String? memberName;

  const LectureNotesPage({
    super.key,
    this.memberId,
    this.memberName,
  });

  void _showOptions(
    BuildContext context,
    WidgetRef ref, {
    required String memberId,
    required LectureNoteItem note,
    required int index,
  }) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: SvgPicture.asset(
                  "assets/icons/ic_edit_for_lecture.svg",
                  width: 24,
                  height: 24,
                  colorFilter: const ColorFilter.mode(AppColors.black, BlendMode.srcIn),
                ),
                title: const Text("수정하기"),
                onTap: () {
                  context.pop();
                  context.push(
                    "/create-note",
                    extra: CreateNoteRouteArgs(
                      memberId: memberId,
                      memberName: memberName ?? "",
                      note: note,
                    ),
                  );
                },
              ),
              ListTile(
                leading: SvgPicture.asset(
                  "assets/icons/ic_delete_for_lecture.svg",
                  width: 24,
                  height: 24,
                  colorFilter: const ColorFilter.mode(AppColors.black, BlendMode.srcIn),
                ),
                title: const Text("삭제하기"),
                onTap: () {
                  context.pop();
                  _confirmDelete(context, ref, memberId: memberId, index: index);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _confirmDelete(
    BuildContext context,
    WidgetRef ref, {
    required String memberId,
    required int index,
  }) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("게시물 삭제 하시겠습니까"),
          actions: [
            TextButton(
              onPressed: () => context.pop(),
              child: const Text("취소"),
            ),
            TextButton(
              onPressed: () async {
                context.pop(); // 1차(삭제 확인) 다이얼로그 닫기

                if (!context.mounted) return;

                // AOS: "삭제 완료 됐습니다" 다이얼로그를 먼저 보여주고,
                // 그 다이얼로그의 확인을 누르면 실제 삭제 실행
                showDialog(
                  context: context,
                  builder: (context) {
                    return AlertDialog(
                      title: const Text("삭제 완료 됐습니다"),
                      actions: [
                        TextButton(
                          onPressed: () async {
                            context.pop(); // 완료 다이얼로그 닫기
                            await ref.read(lectureNotesProvider(memberId).notifier).deleteByIndex(index);
                          },
                          child: const Text("확인"),
                        ),
                      ],
                    );
                  },
                );
              },
              child: const Text("확인", style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = memberId?.trim() ?? "";

    if (id.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        showAppToast(context, "회원 정보가 올바르지 않습니다.");
        context.pop();
      });
      return const SizedBox.shrink();
    }

    final state = ref.watch(lectureNotesProvider(id));

    if (state.errorMessage != null && state.errorMessage!.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        showAppToast(context, state.errorMessage!);
      });
    }

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: const Border(
          bottom: BorderSide(color: AppColors.colorF1, width: 1),
        ),
        leading: IconButton(
          icon: SvgPicture.asset(
            "assets/icons/ic_back.svg",
            width: 16,
            height: 16,
          ),
          onPressed: () => context.pop(),
        ),
        title: const Text(
          "강의노트",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.black,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.home_outlined, color: AppColors.black),
            onPressed: () => context.go("/main"),
          ),
        ],
      ),
      body: state.isLoading
          ? const Center(
              child: SizedBox(
                width: 60,
                height: 60,
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
            )
          : state.notes.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(40),
                    child: Text(
                      "작성 한 게시물  없습니다",
                      style: TextStyle(fontSize: 14, color: Color(0xFF767676)),
                    ),
                  ),
                )
              : ListView.builder(
                  itemCount: state.notes.length,
                  itemBuilder: (context, index) {
                    final note = state.notes[index];
                    return _LectureNoteItem(
                      note: note,
                      onOptionsTap: () => _showOptions(
                        context,
                        ref,
                        memberId: id,
                        note: note,
                        index: index,
                      ),
                      onImageTap: () {},
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          context.push(
            "/create-note",
            extra: CreateNoteRouteArgs(
              memberId: memberId!,
              memberName: memberName ?? "",
              note: null,
            ),
          );
        },
        shape: const CircleBorder(),
        backgroundColor: AppColors.primary,
        child: SvgPicture.asset(
          "assets/icons/ic_pencil.svg",
          width: 32,
          height: 32,
          colorFilter: const ColorFilter.mode(AppColors.white, BlendMode.srcIn),
        ),
      ),
    );
  }
}

class _LectureNoteItem extends StatelessWidget {
  final LectureNoteItem note;
  final VoidCallback onOptionsTap;
  final VoidCallback onImageTap;

  const _LectureNoteItem({
    required this.note,
    required this.onOptionsTap,
    required this.onImageTap,
  });

  @override
  Widget build(BuildContext context) {
    final images = note.images;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 30, 16, 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipOval(
                child: Container(
                  width: 50,
                  height: 50,
                  color: AppColors.colorF1,
                  child: (note.profileImage != null && note.profileImage!.isNotEmpty)
                      ? Image.network(
                          note.profileImage!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) {
                            return Image.asset("assets/images/ic_profile_def.png", fit: BoxFit.cover);
                          },
                        )
                      : Image.asset("assets/images/ic_profile_def.png", fit: BoxFit.cover),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "${note.trainerName}ㅣ${note.branchName}",
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.black,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      note.createdAt,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: AppColors.color94,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: SvgPicture.asset(
                  "assets/icons/ic_review_dot_three.svg",
                  width: 28,
                  height: 28,
                  colorFilter: const ColorFilter.mode(AppColors.black, BlendMode.srcIn),
                ),
                onPressed: onOptionsTap,
              ),
            ],
          ),
          if (images.isNotEmpty) ...[
            const SizedBox(height: 16),
            GestureDetector(
              onTap: onImageTap,
              child: Container(
                height: 250,
                decoration: BoxDecoration(
                  color: AppColors.colorF1,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.network(
                        images[0],
                        width: double.infinity,
                        height: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) {
                          return Container(
                            color: AppColors.colorF1,
                            child: const Center(
                              child: Icon(Icons.image, size: 50, color: AppColors.color94),
                            ),
                          );
                        },
                      ),
                    ),
                    if (images.length > 1)
                      Positioned(
                        bottom: 10,
                        right: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.6),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            "+${images.length}장",
                            style: const TextStyle(fontSize: 12, color: AppColors.white),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),
          Text(
            note.note,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColors.black,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 30),
          Container(height: 1, color: AppColors.colorF1),
        ],
      ),
    );
  }
}
