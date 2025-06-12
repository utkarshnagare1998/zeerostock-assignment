import 'package:flutter/material.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';

class StaticsticsCountWidget extends StatelessWidget {
  final String title;
  final int count;

  const StaticsticsCountWidget(
      {super.key, required this.title, required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 80,
      width: 90,
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.bottomBarBackColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        // mainAxisSize: MainAxisSize.max,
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
          Row(
            // mainAxisSize: MainAxisSize.max,
            children: [
              Text(
                "$count",
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: AppColors.parentBgColor,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
