import 'package:flutter/material.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';
import 'package:office_book_app/utils/date_conversion.dart';
import '../model/regularization_response_model.dart';
import 'reason_popup_widget.dart';

class CustomRegularizationCardWidget extends StatelessWidget {
  final RegularizationData regularizationData;
  final int index;

  const CustomRegularizationCardWidget({
    super.key,
    required this.regularizationData,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _getStatusColor().withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with date and status
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  DateTimeConversion.formatDateStringsWithIST(regularizationData.date),
                  style: AppTextStyle.mediumNormalText.copyWith(
                    color: AppColors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _getStatusColor().withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _getStatusColor().withOpacity(0.5),
                    width: 1,
                  ),
                ),
                child: Text(
                  _getStatusText(),
                  style: AppTextStyle.smallNormalText.copyWith(
                    color: _getStatusColor(),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          
          // Time information
          Row(
            children: [
              Expanded(
                child: _buildInfoItem(
                  "In Time",
                  DateTimeConversion.formatTimeStringWithIST(regularizationData.inTime),
                  Icons.access_time,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildInfoItem(
                  "Out Time",
                  DateTimeConversion.formatTimeStringWithIST(regularizationData.outTime),
                  Icons.access_time_filled,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          
          // Reason
          if (regularizationData.reason != null && regularizationData.reason!.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.description,
                      color: AppColors.white.withOpacity(0.7),
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      "Reason",
                      style: AppTextStyle.smallNormalText.copyWith(
                        color: AppColors.white.withOpacity(0.7),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: () {
                    ReasonPopupWidget.show(
                      context,
                      "Regularization Reason",
                      regularizationData.reason!,
                    );
                  },
                  child: Text(
                    regularizationData.reason!,
                    style: AppTextStyle.mediumNormalText.copyWith(
                      color: AppColors.white,
                      fontSize: 14,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ),
          
          // Approver
          if (regularizationData.approverNames != null && regularizationData.approverNames!.isNotEmpty)
            Row(
              children: [
                Icon(
                  Icons.person,
                  color: AppColors.white.withOpacity(0.7),
                  size: 16,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    "Approver: ${regularizationData.approverNames!.join(", ")}",
                    style: AppTextStyle.smallNormalText.copyWith(
                      color: AppColors.white.withOpacity(0.8),
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(String label, String value, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              icon,
              color: AppColors.white.withOpacity(0.7),
              size: 14,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: AppTextStyle.smallNormalText.copyWith(
                color: AppColors.white.withOpacity(0.7),
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: AppTextStyle.mediumNormalText.copyWith(
            color: AppColors.white,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Color _getStatusColor() {
    switch (regularizationData.status?.toLowerCase()) {
      case 'approved':
        return AppColors.parentBgColor;
      case 'pending':
        return AppColors.orangeColor;
      case 'rejected':
        return AppColors.redColor;
      default:
        return AppColors.textGreyColor;
    }
  }

  String _getStatusText() {
    switch (regularizationData.status?.toLowerCase()) {
      case 'approved':
        return 'APPROVED';
      case 'pending':
        return 'PENDING';
      case 'rejected':
        return 'REJECTED';
      default:
        return 'UNKNOWN';
    }
  }
}
