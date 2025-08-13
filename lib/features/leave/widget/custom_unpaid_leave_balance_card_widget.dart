import 'package:flutter/material.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';

class CustomUnpaidLeaveBalanceCardWidget extends StatelessWidget {
  final String title;
  final int unpaid;

  const CustomUnpaidLeaveBalanceCardWidget({
    super.key,
    required this.title,
    required this.unpaid,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.bottomBarBackColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.max,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTextStyle.mediumNormalText.copyWith(
              color: AppColors.white,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            "…….",
            style: AppTextStyle.mediumNormalText.copyWith(
              color: AppColors.textGreyColor,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            "$unpaid",
            style: AppTextStyle.mediumNormalText.copyWith(
              color: AppColors.redColor, 
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
