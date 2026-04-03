// lib/features/profile/presentation/pages/profile_detail_page.dart

import "package:body_switch_flutter_trainer/core/presentation/main_screen.dart";
import "package:cached_network_image/cached_network_image.dart";
import "package:go_router/go_router.dart";
import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:flutter_svg/flutter_svg.dart";

import "../../../../core/theme/app_colors.dart";
import "../../domain/entities/personal_info_entity.dart";
import "../providers/personal_info_provider.dart";

class ProfileDetailPage extends ConsumerWidget {
  const ProfileDetailPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final infoAsync = ref.watch(personalInfoProvider);

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        surfaceTintColor: Colors.transparent,
        shape: const Border(
          bottom: BorderSide(color: AppColors.colorF1, width: 1),
        ),
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "인사정보",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.black),
        ),
        leading: IconButton(
          icon: SvgPicture.asset("assets/icons/ic_back.svg", width: 16, height: 16),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: Image.asset(
              "assets/images/img_home.png",
              width: 18,
              height: 18,
              fit: BoxFit.contain,
            ),
            onPressed: () {
              ref.read(selectedTabIndexProvider.notifier).state = 0;
              context.go("/main");
            },
          ),
        ],
      ),
      body: infoAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "정보를 불러오지 못했습니다.\n$e",
                style: const TextStyle(fontSize: 14, color: AppColors.color94),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => ref.read(personalInfoProvider.notifier).refresh(),
                child: const Text("다시 시도"),
              ),
            ],
          ),
        ),
        data: (PersonalInfoEntity info) {
          final responsibilities = (info.responsibilities ?? []).map(_enToKorLessonType).where((e) => e.isNotEmpty).join(", ");

          final classificationText = info.classification == "WORKING" ? "재직중" : "퇴직";

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                _buildProfileImage(info.profileImage),
                const SizedBox(height: 16),
                Container(height: 10, color: AppColors.colorF8),
                const SizedBox(height: 16),
                _buildInfoSection(title: "소속 지점", content: info.branchName ?? "-"),
                _buildDivider(),
                _buildInfoSection(title: "담당 직무", content: responsibilities.isEmpty ? "-" : responsibilities),
                _buildDivider(),
                _buildInfoSection(title: "재직 상태", content: classificationText),
                _buildDivider(),
                _buildInfoSection(title: "입사일", content: info.hiredDate),
                _buildDivider(),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    "* 인사 정보는 매장에서 작성/수정 할 수 있습니다.\n매장 관리자에게 요청하여 주세요.",
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: AppColors.color94,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildProfileImage(String? url) {
    return Center(
      child: SizedBox(
        width: 100,
        height: 100,
        child: ClipOval(
          child: Container(
            color: AppColors.colorF1,
            child: (url == null || url.trim().isEmpty)
                ? Image.asset("assets/images/ic_profile_def.png", fit: BoxFit.cover)
                : CachedNetworkImage(
                    imageUrl: url,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => const Center(
                      child: SizedBox(width: 30, height: 30, child: CircularProgressIndicator()),
                    ),
                    errorWidget: (_, __, ___) => Image.asset("assets/images/ic_profile_def.png", fit: BoxFit.cover),
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoSection({required String title, required String content}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.black)),
          const SizedBox(height: 6),
          Text(content, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: AppColors.black)),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Container(
      height: 1,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 30),
      color: AppColors.colorF1,
    );
  }

  String _enToKorLessonType(String en) {
    switch (en.toUpperCase()) {
      case "PRIVATE_LESSON":
        return "개인 레슨";
      case "GROUP_LESSON":
        return "그룹 레슨";
      case "ONLINE_LESSON":
        return "온라인 레슨";
      default:
        return en;
    }
  }
}
