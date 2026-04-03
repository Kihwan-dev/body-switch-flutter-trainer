import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class MemberTicketCard extends StatelessWidget {
  final String lessonType; // "그룹 레슨 | 센트리얼 필라테스 선릉점"
  final String ticketName; // "필라테스 그룹레슨 100회 12개월"
  final String validPeriod; // "유효 기간 2022.01.09 ~ 2023.01.09"
  final int usedCount; // 사용 횟수
  final int totalCount; // 총 횟수
  final int reservedCount; // 예약 횟수
  final int attendedCount; // 출석 횟수
  final int absentCount; // 결석 횟수
  final String dailyUsageLimit; // 일일 이용제한
  final String weeklyUsageLimit; // 주간 이용제한
  final String stopTicket; // 중지권
  final String cancelTicket; // 예약 취소권
  final String reservationTicket; // 최대 예약권

  const MemberTicketCard({
    super.key,
    required this.lessonType,
    required this.ticketName,
    required this.validPeriod,
    required this.usedCount,
    required this.totalCount,
    required this.reservedCount,
    required this.attendedCount,
    required this.absentCount,
    required this.dailyUsageLimit,
    required this.weeklyUsageLimit,
    required this.stopTicket,
    required this.cancelTicket,
    required this.reservationTicket,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.primary, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 상단 라벨/지점
            Text(
              lessonType,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
            
            const SizedBox(height: 6),
            
            // 이용권 명칭
            Text(
              ticketName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.black,
              ),
            ),
            
            const SizedBox(height: 10),
            
            // 유효기간
            Text(
              validPeriod,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.red,
              ),
            ),
            
            const SizedBox(height: 12),
            
            // 사용횟수
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.primary, width: 1),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '$usedCount회',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                  const Text(
                    ' / ',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.black,
                    ),
                  ),
                  Text(
                    '$totalCount회',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.black,
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 12),
            
            // 출석/예약/결석 정보
            Row(
              children: [
                _buildStatusBadge('예약', reservedCount, AppColors.blue),
                const SizedBox(width: 12),
                _buildStatusBadge('출석', attendedCount, AppColors.green63),
                const SizedBox(width: 12),
                _buildStatusBadge('결석', absentCount, AppColors.red),
              ],
            ),
            
            const SizedBox(height: 8),
            
            // 이용권 정보 표
            Column(
              children: [
                _buildInfoRow('일일 이용제한', dailyUsageLimit),
                const SizedBox(height: 4),
                _buildInfoRow('주간 이용제한', weeklyUsageLimit),
                const SizedBox(height: 4),
                _buildInfoRow('중지권', stopTicket),
                const SizedBox(height: 4),
                _buildInfoRow('예약 취소권', cancelTicket),
                const SizedBox(height: 4),
                _buildInfoRow('최대 예약권', reservationTicket),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String label, int count, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
        const SizedBox(width: 2),
        Container(
          height: 18,
          constraints: const BoxConstraints(minWidth: 18),
          padding: const EdgeInsets.symmetric(horizontal: 7),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Center(
            child: Text(
              count.toString(),
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: AppColors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.color76,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.black,
            ),
          ),
        ),
      ],
    );
  }
}
