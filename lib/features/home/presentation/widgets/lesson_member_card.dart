import "package:cached_network_image/cached_network_image.dart";
import "package:flutter/material.dart";
import "../../../../core/theme/app_colors.dart";

class LessonMemberCard extends StatelessWidget {
  final String memberName;
  final String? profileImageUrl;
  final String? pointText;

  // 카드 전체 탭: 출결/예약취소 BottomSheet
  final VoidCallback? onTap;

  // "회원 상세" 텍스트 탭: 회원상세 이동
  final VoidCallback? onDetailTap;

  final String detailLabel;

  const LessonMemberCard({
    super.key,
    required this.memberName,
    this.profileImageUrl,
    this.pointText,
    this.onTap,
    this.onDetailTap,
    this.detailLabel = "회원 상세",
  });

  @override
  Widget build(BuildContext context) {
    final hasPoint = pointText != null && pointText!.trim().isNotEmpty;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.colorF1, width: 1),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _ProfileImage(url: profileImageUrl, size: 50),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              memberName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: AppColors.black,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),

                          // detail 탭은 부모 onTap과 분리 (BottomSheet가 같이 뜨는 문제 방지)
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: onDetailTap,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    detailLabel, // 기본값이 "회원 상세"라서 AOS 1:1 유지
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w400,
                                      color: AppColors.color94,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  const Icon(
                                    Icons.chevron_right,
                                    size: 18,
                                    color: AppColors.color94,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (hasPoint) ...[
                        const SizedBox(height: 4),
                        Text(
                          pointText!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: AppColors.black,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileImage extends StatelessWidget {
  final String? url;
  final double size;

  const _ProfileImage({
    required this.url,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    final isValidUrl = url != null && url!.trim().isNotEmpty;

    return ClipRRect(
      borderRadius: BorderRadius.circular(size / 2),
      child: SizedBox(
        width: size,
        height: size,
        child: isValidUrl
            ? CachedNetworkImage(
                imageUrl: url!,
                fit: BoxFit.cover,
                placeholder: (context, _) {
                  // AOS progressImage 대응
                  return Container(
                    color: AppColors.colorF1,
                    alignment: Alignment.center,
                    child: const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  );
                },
                errorWidget: (context, _, __) => _fallback(),
              )
            : _fallback(),
      ),
    );
  }

  Widget _fallback() {
    return Container(
      color: AppColors.colorF1,
      alignment: Alignment.center,
      child: Image.asset(
        "assets/images/ic_profile_def.png",
        fit: BoxFit.cover,
      ),
    );
  }
}
