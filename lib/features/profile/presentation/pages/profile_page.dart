import "package:body_switch_flutter_trainer/core/presentation/main_screen.dart";
import "package:body_switch_flutter_trainer/core/utils/app_dialogs.dart";
import "package:body_switch_flutter_trainer/features/auth/presentation/providers/auth_session_provider.dart";
import "package:body_switch_flutter_trainer/features/auth/presentation/providers/auth_session_state.dart";
import "package:body_switch_flutter_trainer/features/profile/presentation/providers/profile_provider.dart";
import "package:body_switch_flutter_trainer/features/profile/presentation/providers/profile_state.dart";
import "package:cached_network_image/cached_network_image.dart";
import "package:firebase_messaging/firebase_messaging.dart";
import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:flutter_svg/flutter_svg.dart";
import "package:go_router/go_router.dart";

import "../../../../core/theme/app_colors.dart";

class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authSessionProvider);
    final int? userId = (authState is AuthAuthenticated) ? authState.session.userId : null;

    final state = ref.watch(profileProvider(userId));

    Future<void> refresh() async {
      await ref.read(profileProvider(userId).notifier).refresh();
    }

    Future<void> openAndRefreshOnResult(String path) async {
      final result = await context.push<bool>(path);
      if (result == true) {
        await refresh();
      }
    }

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        title: const Text(
          "마이페이지",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.black),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: refresh,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            children: [
              const SizedBox(height: 24),

              if (state.isLoading) ...[
                const SizedBox(height: 40),
                const CircularProgressIndicator(),
                const SizedBox(height: 40),
              ] else if (state.error != null) ...[
                const SizedBox(height: 40),
                Text(
                  "정보를 불러오지 못했습니다.\n${state.error}",
                  style: const TextStyle(fontSize: 14, color: AppColors.color94),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: refresh,
                  child: const Text("다시 시도"),
                ),
                const SizedBox(height: 40),
              ] else ...[
                _ProfileHeader(
                  trainerName: state.trainer?.trainerName,
                  profileImageUrl: state.trainer?.profileImage,
                ),
              ],

              Container(
                margin: const EdgeInsets.fromLTRB(16, 30, 16, 15),
                height: 1,
                color: AppColors.colorF1,
              ),

              _buildMenuItem(
                context,
                title: "인사정보",
                onTap: () => openAndRefreshOnResult("/profile-detail"),
                enabled: true,
              ),
              _buildMenuItem(
                context,
                title: "강사소개 관리",
                onTap: () => openAndRefreshOnResult("/introduction"),
                enabled: true,
              ),
              _buildMenuItem(
                context,
                title: "내 리뷰 관리",
                onTap: () => context.push("/review-management"),
                enabled: true,
              ),

              // AOS 정책: ProfileFragment에서 정산/공지 클릭 리스너가 주석 처리(동작 안 함)
              _buildMenuItem(
                context,
                title: "정산 내역",
                onTap: () {},
                enabled: false,
              ),
              _buildMenuItem(
                context,
                title: "공지사항",
                onTap: () {},
                enabled: false,
              ),

              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                height: 1,
                color: AppColors.colorF1,
              ),
              _buildMenuItem(
                context,
                title: "로그아웃",
                textColor: AppColors.black,
                enabled: true,
                onTap: () async {
                  final ok = await showAppConfirmDialog(
                    context,
                    title: "로그아웃 하시겠습니까?",
                    cancelText: "취소",
                    confirmText: "확인",
                  );
                  if (ok != true) return;

                  try {
                    await FirebaseMessaging.instance.deleteToken();
                  } catch (_) {}

                  await ref.read(authSessionProvider.notifier).clear();

                  if (!context.mounted) return;
                  ref.read(selectedTabIndexProvider.notifier).state = 0;
                  context.go("/login");
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuItem(
    BuildContext context, {
    required String title,
    required VoidCallback onTap,
    required bool enabled,
    Color? textColor,
  }) {
    return InkWell(
      onTap: enabled ? onTap : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: enabled ? (textColor ?? AppColors.black) : AppColors.color94,
                ),
              ),
            ),
            SvgPicture.asset(
              "assets/icons/ic_right_arrow.svg",
              width: 8,
              height: 13,
              color: enabled ? (textColor ?? AppColors.black) : AppColors.color94,
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({
    required this.trainerName,
    required this.profileImageUrl,
  });

  final String? trainerName;
  final String? profileImageUrl;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(50),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(50),
            child: (profileImageUrl == null || profileImageUrl!.isEmpty)
                ? Image.asset("assets/images/ic_profile_def.png", fit: BoxFit.cover)
                : CachedNetworkImage(
                    imageUrl: profileImageUrl!,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => const Center(
                      child: SizedBox(
                        width: 30,
                        height: 30,
                        child: CircularProgressIndicator(),
                      ),
                    ),
                    errorWidget: (_, __, ___) => Image.asset("assets/images/ic_profile_def.png", fit: BoxFit.cover),
                  ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          "안녕하세요 ${trainerName ?? ""} 강사님!",
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.black),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
