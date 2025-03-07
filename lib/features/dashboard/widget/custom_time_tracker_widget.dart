import 'package:flutter/material.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';

class CustomTimeTrackerWidget extends StatelessWidget {
  final String title;
  final String time;

  const CustomTimeTrackerWidget({
    super.key,
    required this.title,
    required this.time,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
            height: 82,
      width: 120,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.bottomBarBackColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: AppTextStyle.mediumNormalText.copyWith(
                  color: AppColors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold)),
          Text("…….",
              style: AppTextStyle.mediumNormalText.copyWith(
                  color: AppColors.textGreyColor,
                  fontSize: 12,
                  fontWeight: FontWeight.bold)),
          Row(
            children: [
              Text(time,
                  style: AppTextStyle.mediumNormalText.copyWith(
                      color: AppColors.parentBgColor,
                      fontSize: 15,
                      fontWeight: FontWeight.w700)),
            ],
          ),
        ],
      ),
    );
  }
}
