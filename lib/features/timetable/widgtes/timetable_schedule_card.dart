import 'package:flutter/material.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/themes/app_text_style.dart';

class TimetableScheduleCard extends StatelessWidget {
  final Map<String, dynamic> schedule;

  const TimetableScheduleCard({
    super.key,
    required this.schedule,
  });

  @override
  Widget build(BuildContext context) {
    final bool isNow = schedule['isCurrentTime'] ?? false;
    final bool isPast = schedule['isPast'] ?? false;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isNow 
            ? AppColors.parentBgColor.withOpacity(0.1)
            : AppColors.cardBackgroundColor,
        borderRadius: BorderRadius.circular(15),
        border: isNow 
            ? Border.all(color: AppColors.parentBgColor, width: 2)
            : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Time indicator
            _buildTimeIndicator(isNow, isPast),
            15.width,
            
            // Time
            _buildTimeSection(),
            20.width,
            
            // Class details
            Expanded(
              child: _buildClassDetails(isPast),
            ),
            
            // Status indicator
            _buildStatusIndicator(isNow, isPast),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeIndicator(bool isNow, bool isPast) {
    return Container(
      width: 4,
      height: 60,
      decoration: BoxDecoration(
        color: isPast 
            ? AppColors.textGreyColor.withOpacity(0.3)
            : isNow 
                ? AppColors.parentBgColor 
                : Colors.blue,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }

  Widget _buildTimeSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          schedule['startTime'].toString(),
          style: AppTextStyle.mediumNormalText.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.textGreyColor,
          ),
        ),
        Text(
          schedule['endTime'].toString(),
          style: AppTextStyle.mediumNormalText.copyWith(
            fontSize: 12,
            color: AppColors.textGreyColor,
          ),
        ),
      ],
    );
  }

  Widget _buildClassDetails(bool isPast) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          schedule['subject'].toString(),
          style: AppTextStyle.mediumNormalText.copyWith(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: isPast 
                ? AppColors.textGreyColor 
                : AppColors.textGreyColor,
          ),
        ),
        5.height,
        Row(
          children: [
            Icon(
              Icons.location_on_outlined,
              size: 16,
              color: AppColors.textGreyColor,
            ),
            5.width,
            Text(
              schedule['room'].toString(),
              style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 14,
                color: AppColors.textGreyColor,
              ),
            ),
          ],
        ),
        if (schedule['teacher'] != null) ...[
          5.height,
          Row(
            children: [
             const Icon(
                Icons.person_outline,
                size: 16,
                color: AppColors.textGreyColor,
              ),
              5.width,
              Text(
                schedule['teacher'].toString(),
                style: AppTextStyle.mediumNormalText.copyWith(
                  fontSize: 14,
                  color: AppColors.textGreyColor,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildStatusIndicator(bool isNow, bool isPast) {
    if (isNow) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.parentBgColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          "NOW",
          style: AppTextStyle.mediumNormalText.copyWith(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: AppColors.white,
          ),
        ),
      );
    } else if (isPast) {
      return Icon(
        Icons.check_circle_outline,
        color: AppColors.textGreyColor.withOpacity(0.5),
        size: 24,
      );
    } else {
      return Icon(
        Icons.schedule,
        color: Colors.blue.withOpacity(0.7),
        size: 24,
      );
    }
  }
}