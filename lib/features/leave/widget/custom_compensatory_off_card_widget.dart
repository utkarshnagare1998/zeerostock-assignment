import 'package:flutter/material.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';
import 'package:office_book_app/utils/date_conversion.dart';
import '../model/compensatory_off_response_model.dart';
import 'reason_popup_widget.dart';

class CustomCompensatoryOffCardWidget extends StatelessWidget {
  final CompensatoryOffData compensatoryOffData;
  final int index;

  const CustomCompensatoryOffCardWidget({
    super.key,
    required this.compensatoryOffData,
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
                  DateTimeConversion.formatDateStringsWithIST(compensatoryOffData.date),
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
          
          // Reason
          if (compensatoryOffData.reason != null && compensatoryOffData.reason!.isNotEmpty)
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
                      "Compensatory Off Reason",
                      compensatoryOffData.reason!,
                    );
                  },
                  child: Text(
                    compensatoryOffData.reason!,
                    style: AppTextStyle.mediumNormalText.copyWith(
                      color: AppColors.white,
                      fontSize: 14,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ),
          
          // Approver
          if (compensatoryOffData.approverNames != null && compensatoryOffData.approverNames!.isNotEmpty)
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
                    "Approver: ${compensatoryOffData.approverNames!.join(", ")}",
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

  Color _getStatusColor() {
    switch (compensatoryOffData.status?.toLowerCase()) {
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
    switch (compensatoryOffData.status?.toLowerCase()) {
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
