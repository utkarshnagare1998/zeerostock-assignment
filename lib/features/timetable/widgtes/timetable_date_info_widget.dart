import 'package:flutter/material.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';
import '../../../../utils/constants/app_colors.dart';
import '../controller/time_table_calendar_controller.dart';

class TimetableDateInfoWidget extends StatelessWidget {
  final TimetableController controller;

  const TimetableDateInfoWidget({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final String formattedDate = controller.getFormattedSelectedDate();
    final int classCount = controller.getClassCountForSelectedDay();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.hideCalendar();
    });
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.parentBgColor,
            AppColors.parentBgColor.withValues(alpha:0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: AppColors.parentBgColor.withValues(alpha:0.3),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                formattedDate,
                style: AppTextStyle.mediumNormalText.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.white,
                ),
              ),
              5.height,
              Text(
                "$classCount Lecture scheduled",
                style: AppTextStyle.mediumNormalText.copyWith(
                  fontSize: 14,
                  color: AppColors.white.withValues(alpha:0.9),
                ),
              ),
            ],
          ),
          GestureDetector(
            onTap: () {
              controller.toggleCalendar();
            },
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.white.withValues(alpha:0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.calendar_month,
                color: AppColors.white,
                size: 28,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
