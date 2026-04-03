import "package:body_switch_flutter_trainer/core/di/providers.dart";
import "package:body_switch_flutter_trainer/core/utils/app_dialogs.dart";
import "package:body_switch_flutter_trainer/features/home/di/home_providers.dart";
import "package:body_switch_flutter_trainer/features/members/domain/entities/member_entity.dart";
import "package:body_switch_flutter_trainer/features/members/presentation/routes/member_detail_route_args.dart";
import "package:dio/dio.dart";
import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:flutter_svg/flutter_svg.dart";
import "package:go_router/go_router.dart";

import "package:body_switch_flutter_trainer/core/presentation/widgets/bs_top_bar.dart";

import "../../../../core/theme/app_colors.dart";
import "../widgets/member_ticket_card.dart";

final memberDetailProvider = FutureProvider.autoDispose.family<MemberDetailEntity, MemberDetailRouteArgs>((ref, args) async {
  final repo = ref.read(homeRepositoryProvider);

  return repo.fetchMemberDetail(
    memberId: args.memberId,
    branchId: args.branchId,
    classType: args.classType,
    searchInput: "",
  );
});

class MemberDetailPage extends ConsumerWidget {
  final MemberDetailRouteArgs args;

  const MemberDetailPage({
    super.key,
    required this.args,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final safeMemberId = args.memberId.trim();
    final safeClassType = args.classType.trim();
    final safeBranchId = args.branchId;

    if (safeMemberId.isEmpty || safeClassType.isEmpty || safeBranchId == -1) {
      return Scaffold(
        backgroundColor: AppColors.white,
        appBar: _buildAppBar(context),
        body: const Center(
          child: Text("회원 상세 조회 파라미터가 올바르지 않습니다."),
        ),
      );
    }

    final providerKey = memberDetailProvider(args);

    ref.listen<AsyncValue<MemberDetailEntity>>(providerKey, (prev, next) async {
      final prevHadError = prev?.hasError == true;
      final nextHasError = next.hasError;

      if (prevHadError || !nextHasError) return;

      final info = _extractErrorInfo(next.error);

      if (!context.mounted) return;

      if (info.statusCode == 403 && info.message == _kCompletedTokenMessage) {
        await showAppMessageDialog(
          context,
          title: _kTokenCompletedDialogText,
        );

        await ref.read(tokenStorageProvider).clear();

        if (!context.mounted) return;
        context.go("/login");
        return;
      }

      if (info.statusCode == 500) {
        await showAppMessageDialog(
          context,
          title: _kServiceErrorDialogText,
        );
        return;
      }
    });

    final asyncValue = ref.watch(providerKey);

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: _buildAppBar(context),
      body: asyncValue.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
        error: (e, _) {
          final info = _extractErrorInfo(e);

          return ListView(
            children: [
              const SizedBox(height: 140),
              const Center(
                child: Text(
                  "회원 정보를 불러오지 못했습니다.",
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Text(
                  info.message,
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 18),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () => ref.invalidate(providerKey),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Text(
                      "다시 시도",
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
        data: (member) {
          final name = _safe(member.memberName, fallback: _safe(args.memberName, fallback: "회원정보"));
          final place = _safe(member.branchName, fallback: _safe(args.branchName, fallback: ""));

          final registerDate = _formatDateDot(member.registeredDate);
          final phone = _safe(member.phoneNumber, fallback: "");
          final birth = _safe(member.birthDate, fallback: "");
          final gender = _genderToKor(member.gender);

          final memo = _safe(member.memo, fallback: "");

          final tickets = member.activeTickets ?? <ActiveTicketEntity>[];

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 30, 16, 0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 90,
                        height: 90,
                        decoration: BoxDecoration(
                          color: AppColors.colorF1,
                          borderRadius: BorderRadius.circular(50),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(50),
                          child: _buildProfileImage(member.profileImage),
                        ),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppColors.black,
                              ),
                            ),
                            const SizedBox(height: 4),
                            if (place.isNotEmpty)
                              Text(
                                place,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.black,
                                ),
                              ),
                            if (place.isNotEmpty) const SizedBox(height: 2),
                            Text(
                              "휴대폰 : $phone",
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.black,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              "생년월일 : $birth",
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.black,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              "성별 : $gender",
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.black,
                              ),
                            ),
                            if (registerDate.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                registerDate,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w400,
                                  color: AppColors.color94,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  height: 1,
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 30),
                  color: AppColors.colorF1,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "메모",
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.black),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        constraints: const BoxConstraints(minHeight: 100),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          border: Border.all(color: AppColors.colorDe),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          memo,
                          style: const TextStyle(fontSize: 16, color: AppColors.black, height: 1.3),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  height: 10,
                  margin: const EdgeInsets.symmetric(vertical: 30),
                  color: AppColors.colorF8,
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    "사용 중인 수강권",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.black),
                  ),
                ),
                if (tickets.isEmpty)
                  const Padding(
                    padding: EdgeInsets.fromLTRB(16, 18, 16, 0),
                    child: Text(
                      "사용 중인 수강권이 없습니다.",
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.color94),
                    ),
                  )
                else
                  ...tickets.map(_ticketToCard).toList(),
                const SizedBox(height: 50),
              ],
            ),
          );
        },
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return const BsTopBar(title: "회원정보");
  }

  static Widget _buildProfileImage(String? url) {
    final u = (url ?? "").trim();
    if (u.isEmpty) {
      return Image.asset(
        "assets/images/ic_profile_def.png",
        width: 90,
        height: 90,
        fit: BoxFit.cover,
      );
    }

    return Image.network(
      u,
      width: 90,
      height: 90,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) {
        return Image.asset(
          "assets/images/ic_profile_def.png",
          width: 90,
          height: 90,
          fit: BoxFit.cover,
        );
      },
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return const Center(
          child: SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
          ),
        );
      },
    );
  }

  static MemberTicketCard _ticketToCard(ActiveTicketEntity t) {
    final lessonTypeKor = _enToKorLessonType(t.classType);
    final branch = _safe(t.branchName, fallback: "");

    final issue = _formatDateDot(t.issueDate);
    final expire = _formatDateDot(t.expireDate);

    final used = t.usedCount ?? 0;
    final total = t.usageCount ?? 0;

    final reserved = t.reservedCount ?? 0;
    final attended = t.attendedCount ?? 0;
    final absent = t.absentCount ?? 0;

    final daily = _dailyLimitText(t.dailyUsageLimit, t.ticketDailyUsageLimit);
    final weekly = _weeklyLimitText(t.weeklyUsageLimit, t.ticketWeeklyUsageLimit);
    final stop = _stopText(t.stopCount, t.ticketStopCount);
    final cancel = _remainText(t.cancelCount, t.ticketCancelCount);
    final reservation = _remainText(t.reservationCount, t.ticketReservationCount);

    return MemberTicketCard(
      lessonType: branch.isEmpty ? lessonTypeKor : "$lessonTypeKor | $branch",
      ticketName: _safe(t.ticketName, fallback: ""),
      validPeriod: "유효 기간 $issue ~ $expire",
      usedCount: used,
      totalCount: total,
      reservedCount: reserved,
      attendedCount: attended,
      absentCount: absent,
      dailyUsageLimit: daily,
      weeklyUsageLimit: weekly,
      stopTicket: stop,
      cancelTicket: cancel,
      reservationTicket: reservation,
    );
  }

  static String _safe(String? v, {required String fallback}) {
    final s = (v ?? "").trim();
    return s.isEmpty ? fallback : s;
  }

  static String _formatDateDot(String? raw) {
    final s = (raw ?? "").trim();
    if (s.isEmpty) return "";
    return s.replaceAll("-", ".");
  }

  static String _genderToKor(String? raw) {
    final s = (raw ?? "").trim().toUpperCase();
    if (s == "MALE") return "남성";
    if (s == "FEMALE") return "여성";
    return "";
  }

  static String _enToKorLessonType(String? raw) {
    final s = (raw ?? "").trim().toUpperCase();
    if (s == "PRIVATE_LESSON") return "개인 레슨";
    if (s == "GROUP_LESSON") return "그룹 레슨";
    if (s == "ONLINE_LESSON") return "온라인 레슨";
    return (raw ?? "").trim();
  }

  static String _dailyLimitText(String? user, String? total) {
    final t = (total ?? "").trim();
    if (t.isEmpty || t == "무제한") return "무제한";
    final u = (user ?? "").trim();
    final uCount = u.isEmpty ? "0" : u;
    return "${uCount}회 / ${t}회";
  }

  static String _weeklyLimitText(String? user, String? total) {
    final t = (total ?? "").trim();
    if (t.isEmpty || t == "무제한") return "무제한";
    final u = (user ?? "").trim();
    final uCount = u.isEmpty ? "0" : u;
    return "${uCount}회 / ${t}회";
  }

  static String _stopText(String? used, String? total) {
    final u = (used ?? "").trim();
    final t = (total ?? "").trim();

    final usedText = u.isEmpty ? "0회" : "${u}회";
    final totalText = (t.isEmpty || t == "무제한") ? "무제한" : "${t}회";
    return "$usedText / $totalText";
  }

  static String _remainText(String? base, String? limit) {
    final l = (limit ?? "").trim();
    if (l.isEmpty || l == "무제한") return "무제한";

    final baseVal = int.tryParse((base ?? "").trim()) ?? 0;
    final limitVal = int.tryParse(l) ?? 0;
    final remain = (limitVal - baseVal);
    final safeRemain = remain < 0 ? 0 : remain;

    return "${safeRemain}회 남음 / ${limitVal}회";
  }

  static _ErrorInfo _extractErrorInfo(Object? e) {
    if (e is DioException) {
      final status = e.response?.statusCode;
      final data = e.response?.data;
      final messageFromBody = (data is Map) ? data["message"]?.toString() : null;

      return _ErrorInfo(
        statusCode: status,
        message: (messageFromBody != null && messageFromBody.trim().isNotEmpty) ? messageFromBody.trim() : (e.message ?? "요청에 실패했습니다."),
      );
    }

    return _ErrorInfo(
      statusCode: null,
      message: (e == null) ? "알 수 없는 오류가 발생했습니다." : e.toString(),
    );
  }
}

class _ErrorInfo {
  final int? statusCode;
  final String message;

  const _ErrorInfo({
    required this.statusCode,
    required this.message,
  });
}

const String _kCompletedTokenMessage = "Full authentication is required to access this resource";
const String _kServiceErrorDialogText = "서비스 오류입니다. 다시 시도하십시오!";
const String _kTokenCompletedDialogText = "토큰 완료 됐습니다!";
