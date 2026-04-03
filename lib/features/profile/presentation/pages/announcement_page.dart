import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/theme/app_colors.dart';

class AnnouncementPage extends StatelessWidget {
  const AnnouncementPage({super.key});

  Widget _buildAnnouncementItem({
    required String title,
    required String date,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: AppColors.black,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    date,
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.color94,
                    ),
                  ),
                ],
              ),
            ),
            SvgPicture.asset(
              'assets/icons/ic_right_arrow.svg',
              width: 8,
              height: 13,
              color: AppColors.color94,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        shape: const Border(
          bottom: BorderSide(
            color: AppColors.colorF1,
            width: 1,
          ),
        ),

        centerTitle: true,
        leading: IconButton(
          icon: SvgPicture.asset(
            'assets/icons/ic_back.svg',
            width: 16,
            height: 16,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          '공지사항',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.black),
        ),
      ),
      body: ListView(
        children: [
          _buildAnnouncementItem(
            title: '공지사항 제목입니다',
            date: '2024.01.06',
            onTap: () {
              // TODO: 공지사항 상세
            },
          ),
          const Divider(height: 1, color: AppColors.colorF1),
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Text(
                '공지사항이 없습니다.',
                style: TextStyle(fontSize: 16, color: AppColors.color94),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
