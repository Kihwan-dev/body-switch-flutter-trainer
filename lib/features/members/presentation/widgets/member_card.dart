import "package:body_switch_flutter_trainer/core/theme/app_colors.dart";
import "package:flutter/material.dart";

class MemberCard extends StatelessWidget {
  final String name;
  final String? imageUrl;
  final VoidCallback? onTap;
  final String? actionLabel;
  final VoidCallback? onActionTap;

  const MemberCard({
    super.key,
    required this.name,
    this.imageUrl,
    this.onTap,
    this.actionLabel,
    this.onActionTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool hasAction = actionLabel != null && actionLabel!.isNotEmpty;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE6E6E6)),
        ),
        child: Row(
          children: [
            _ProfileImage(imageUrl: imageUrl),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                name,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
            ),
            if (hasAction)
              GestureDetector(
                onTap: onActionTap,
                behavior: HitTestBehavior.translucent,
                child: Text(
                  actionLabel!,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF9E9E9E),
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ProfileImage extends StatelessWidget {
  final String? imageUrl;
  final double size;

  const _ProfileImage({
    this.imageUrl,
    this.size = 44,
  });

  @override
  Widget build(BuildContext context) {
    final String u = (imageUrl ?? "").trim();
    final bool hasImage = u.isNotEmpty;

    return ClipOval(
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // AOS: ImageView 기본 src + 원형 배경(tint color_f1) 느낌
            Container(
              color: AppColors.colorF1,
              child: Image.asset(
                "assets/images/ic_profile_def.png",
                fit: BoxFit.cover,
              ),
            ),

            // 성공 시에만 위에 덮음 / 실패하면 바닥 기본 아바타 유지
            if (hasImage)
              Image.network(
                u,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) {
                  return const SizedBox.shrink();
                },
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return const Center(
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
