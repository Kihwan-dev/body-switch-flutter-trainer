import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/theme/app_colors.dart';

class SettlementPage extends StatelessWidget {
  const SettlementPage({super.key});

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
          '정산 내역',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.black),
        ),
      ),
      body: const Center(
        child: Text(
          '준비중입니다.',
          style: TextStyle(fontSize: 16, color: AppColors.color94),
        ),
      ),
    );
  }
}
