import "package:flutter/material.dart";
import "package:intl/intl.dart";

import "../../../../core/theme/app_colors.dart";
import "../../domain/entities/chat_entity.dart";

class ChatMemberTile extends StatelessWidget {
  final ChatMemberEntity member;
  final VoidCallback onTap;

  const ChatMemberTile({
    super.key,
    required this.member,
    required this.onTap,
  });

  String _formatAosLikeDate(String raw) {
    if (raw.trim().isEmpty) return "";
    try {
      final normalized = raw.replaceAll("T", " ").split(".").first;
      final parts = normalized.split(" ");
      final datePart = parts.first;
      final timePart = (parts.length > 1) ? parts.last : "00:00";

      final hhmm = timePart.split(":").take(2).toList();
      final hh = int.tryParse(hhmm[0]) ?? 0;
      final mm = (hhmm.length > 1) ? hhmm[1] : "00";

      String formatTime;
      if (hh == 0) {
        formatTime = "오전 12:$mm";
      } else if (hh < 10) {
        formatTime = "오전 0$hh:$mm";
      } else if (hh < 12) {
        formatTime = "오전 $hh:$mm";
      } else if (hh == 12 && mm != "00") {
        formatTime = "오후 12:$mm";
      } else if (hh == 12) {
        formatTime = "오전 12:$mm";
      } else {
        final pm = hh - 12;
        formatTime = pm < 10 ? "오후 0$pm:$mm" : "오후 $pm:$mm";
      }

      final dt = DateTime.tryParse("$datePart ${hhmm.join(":")}") ?? DateTime.now();
      final week = DateFormat("E", "ko_KR").format(dt);

      final replaceDate = datePart.replaceAll("-", ".");
      return "$replaceDate $week $formatTime";
    } catch (_) {
      return raw;
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateText = _formatAosLikeDate(member.receivedDate ?? "");
    final isUnread = member.read == false;

    return Material(
      color: AppColors.white,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 85,
                    height: 85,
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: _ProfileImage(imageUrl: member.profileImage),
                          ),
                        ),
                        if (isUnread)
                          Positioned(
                            top: 0,
                            right: 0,
                            child: Container(
                              width: 10,
                              height: 10,
                              decoration: const BoxDecoration(
                                color: AppColors.red23,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            dateText,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.color94,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          member.memberName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.black,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          member.latestMessage ?? "",
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.black,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                height: 1,
                color: AppColors.colorF1,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileImage extends StatelessWidget {
  final String? imageUrl;

  const _ProfileImage({required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    final hasImage = imageUrl != null && imageUrl!.isNotEmpty;

    if (!hasImage) {
      return Image.asset(
        "assets/images/ic_profile_def.png",
        fit: BoxFit.cover,
      );
    }

    return Image.network(
      imageUrl!,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) {
        return Image.asset(
          "assets/images/ic_profile_def.png",
          fit: BoxFit.cover,
        );
      },
    );
  }
}
