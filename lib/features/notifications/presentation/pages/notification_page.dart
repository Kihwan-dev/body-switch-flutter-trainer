import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:intl/intl.dart";

import "../../../../core/presentation/widgets/bs_top_bar.dart";
import "../../../../core/theme/app_colors.dart";
import "../../domain/entities/alarm_entity.dart";
import "../providers/notification_provider.dart";

class NotificationPage extends ConsumerWidget {
  const NotificationPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(notificationProvider);

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: const BsTopBar(title: "알림"),
      body: RefreshIndicator(
        onRefresh: () => ref.read(notificationProvider.notifier).fetch(),
        child: _buildBody(state),
      ),
    );
  }

  Widget _buildBody(state) {
    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.error != null) {
      return Center(
        child: Text(
          "알림을 불러오지 못했습니다.",
          style: TextStyle(fontSize: 14, color: AppColors.color94),
        ),
      );
    }

    if (state.alarms.isEmpty) {
      return ListView(
        children: [
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 30),
              child: Text(
                "알림이 없습니다.",
                style: TextStyle(fontSize: 14, color: AppColors.color94),
              ),
            ),
          ),
        ],
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: state.alarms.length,
      separatorBuilder: (context, index) => Container(
        height: 1,
        color: AppColors.color94,
      ),
      itemBuilder: (context, index) => _buildAlarmItem(state.alarms[index]),
    );
  }

  Widget _buildAlarmItem(AlarmEntity alarm) {
    final date = DateTime.tryParse(alarm.receivedDate);
    final dateStr = date != null
        ? DateFormat("yyyy.MM.dd").format(date)
        : alarm.receivedDate;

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
            dateStr,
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
