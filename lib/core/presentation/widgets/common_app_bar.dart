import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../theme/app_colors.dart';

class CommonAppBar extends StatelessWidget implements PreferredSizeWidget {
  final bool showNotification;
  final VoidCallback? onNotificationTap;
  final Widget? trailing;
  final Widget? logo;

  const CommonAppBar({super.key, this.showNotification = true, this.onNotificationTap, this.trailing, this.logo});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        height: 56,
        decoration: const BoxDecoration(
          color: AppColors.white,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            // Body Switch 로고
            logo ??
                SvgPicture.asset(
                  'assets/icons/ic_main_text_logo.svg',
                  width: 150,
                  height: 16,
                  fit: BoxFit.contain,
                ),
            const Spacer(),

            // 추가 trailing 위젯
            if (trailing != null) trailing!,

            // 알림 버튼
            if (showNotification)
              IconButton(
                icon: SvgPicture.asset(
                  'assets/icons/ic_notification.svg',
                  width: 24,
                  height: 24,
                  colorFilter: ColorFilter.mode(
                    AppColors.black,
                    BlendMode.srcIn,
                  ),
                ),
                onPressed: onNotificationTap ??
                    () {
                      // TODO: 알림 페이지로 이동
                    },
              ),
          ],
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(56);
}
