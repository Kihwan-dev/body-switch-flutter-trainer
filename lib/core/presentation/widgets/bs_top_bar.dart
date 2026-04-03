import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:flutter_svg/flutter_svg.dart";
import "package:go_router/go_router.dart";

import "../../theme/app_colors.dart";
import "../main_screen.dart";

class BsTopBar extends ConsumerWidget implements PreferredSizeWidget {
  const BsTopBar({
    super.key,
    required this.title,
    this.showBack = true,
    this.showHome = true,
    this.onBack,
    this.onHome,
  });

  final String title;
  final bool showBack;
  final bool showHome;
  final VoidCallback? onBack;
  final VoidCallback? onHome;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  static void goHome(BuildContext context, WidgetRef ref) {
    ref.read(selectedTabIndexProvider.notifier).state = 0;
    context.go("/main");
  }

  void _defaultBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppBar(
      backgroundColor: AppColors.white,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      shape: const Border(bottom: BorderSide(color: AppColors.colorF1, width: 1)),
      centerTitle: true,
      leading: showBack
          ? IconButton(
              icon: SvgPicture.asset("assets/icons/ic_back.svg", width: 16, height: 16),
              onPressed: onBack ?? () => _defaultBack(context),
            )
          : null,
      title: Text(
        title,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.black),
      ),
      actions: showHome
          ? [
              IconButton(
                icon: const Icon(Icons.home_outlined, color: AppColors.black),
                onPressed: onHome ?? () => BsTopBar.goHome(context, ref),
              ),
            ]
          : null,
    );
  }
}
