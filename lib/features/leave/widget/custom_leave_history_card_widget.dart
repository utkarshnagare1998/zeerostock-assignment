import 'package:flutter/material.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';

class CustomLeaveHistoryCardWidget extends StatelessWidget {
  final String title, days, dateRange, status;

  const CustomLeaveHistoryCardWidget(
      {super.key,
      required this.title,
      required this.days,
      required this.dateRange,
      required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.bottomBarBackColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTextStyle.mediumNormalText.copyWith(
                color: AppColors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold),
          ),
          Text(
            days,
            style: AppTextStyle.mediumNormalText.copyWith(
                color: AppColors.textGreyColor,
                fontSize: 13,
                fontWeight: FontWeight.bold),
          ),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                dateRange,
                style: AppTextStyle.mediumNormalText.copyWith(
                    color: AppColors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold),
              ),
              Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: status == "Approved" ? Colors.green : Colors.orange,
                borderRadius: BorderRadius.circular(5),
              ),
              child: Text(
                status,
                style: AppTextStyle.mediumNormalText.copyWith(
                    color: AppColors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold),
              ),
            ),
            ],
          ),
        ],
      ),
    );
  }
}
