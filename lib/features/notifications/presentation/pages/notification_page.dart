import 'package:body_switch_flutter_trainer/features/notifications/domain/entities/alarm_entity.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import "package:body_switch_flutter_trainer/core/presentation/widgets/bs_top_bar.dart";
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';

class NotificationPage extends ConsumerWidget {
  final List<AlarmEntity> _alarmList = [
    AlarmEntity(
      alarmId: 1,
      title: "바디스위치",
      message: "정의진님이 테스트 그룹레슨에 참여합니다. (1/1)",
      receivedDate: "receivedDate",
    ),
    AlarmEntity(
      alarmId: 1,
      title: "바디스위치",
      message: "정의진님이 테스트 그룹레슨에 참여합니다. (1/1)",
      receivedDate: "receivedDate",
    ),
    AlarmEntity(
      alarmId: 1,
      title: "바디스위치",
      message: "정의진님이 테스트 그룹레슨에 참여합니다. (1/1)",
      receivedDate: "receivedDate",
    ),
    AlarmEntity(
      alarmId: 1,
      title: "바디스위치",
      message: "정의진님이 테스트 그룹레슨에 참여합니다. (1/1)",
      receivedDate: "receivedDate",
    ),
    AlarmEntity(
      alarmId: 1,
      title: "바디스위치",
      message: "정의진님이 테스트 그룹레슨에 참여합니다. (1/1)",
      receivedDate: "receivedDate",
    ),
    AlarmEntity(
      alarmId: 1,
      title: "바디스위치",
      message: "정의진님이 테스트 그룹레슨에 참여합니다. (1/1)",
      receivedDate: "receivedDate",
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: const BsTopBar(title: "알림"),
      body: RefreshIndicator(
        onRefresh: () async {
          // TODO: 알림 목록 새로고침
        },
        child: ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: _alarmList.length,
          separatorBuilder: (context, index) => Container(
            height: 1,
            color: AppColors.color94,
          ),
          itemBuilder: (context, index) {
            return _alarmList.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 30),
                      child: Text(
                        '알림이 없습니다.',
                        style: TextStyle(fontSize: 14, color: AppColors.color94),
                      ),
                    ),
                  )
                : _buildAlarmItem(_alarmList[index]);
          },
        ),
      ),
    );
  }

  Widget _buildAlarmItem(AlarmEntity alarm) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            alarm.title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.black,
            ),
          ),
          Text(
            alarm.message,
            style: TextStyle(
              fontSize: 14,
              color: AppColors.color73,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            DateFormat("yyyy.MM.dd").format(DateTime.now()),
            style: TextStyle(
              fontSize: 14,
              color: AppColors.color73,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
