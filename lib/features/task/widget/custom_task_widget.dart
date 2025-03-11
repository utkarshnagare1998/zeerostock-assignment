import 'package:flutter/material.dart';
import 'package:office_book_app/utils/constants/app_strings.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';

class CustomTaskWidget extends StatelessWidget {
  final String title;
  final String priority;
  final String dueDate;
  final String status;
  final Color statusColor;

  const CustomTaskWidget({
    super.key,
    required this.title,
    required this.priority,
    required this.dueDate,
    required this.status,
    required this.statusColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.bottomBarBackColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTextStyle.mediumNormalText.copyWith(
              color: AppColors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          10.height,
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                  priority,
                    style: AppTextStyle.mediumNormalText
                        .copyWith(color: AppColors.textGreyColor, fontSize: 13),
                  ),
                  Text(
                    priority,
                    style: AppTextStyle.mediumNormalText.copyWith(
                        color: AppColors.outButtonColor, // High priority color
                        fontWeight: FontWeight.bold,
                        fontSize: 14),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppStrings.dueonText,
                    style: AppTextStyle.mediumNormalText
                        .copyWith(color: AppColors.textGreyColor, fontSize: 13),
                  ),
                  Text(
                    dueDate,
                    style: AppTextStyle.mediumNormalText
                        .copyWith(color: AppColors.white, fontSize: 14),
                  ),
                ],
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: statusColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  status,
                  style: AppTextStyle.mediumNormalText.copyWith(
                    color: AppColors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
