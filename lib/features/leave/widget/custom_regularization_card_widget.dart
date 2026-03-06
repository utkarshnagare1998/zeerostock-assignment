import 'package:flutter/material.dart';

import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';
import 'package:office_book_app/utils/date_conversion.dart';
import '../model/regularization_response_model.dart';

class CustomRegularizationCardWidget extends StatelessWidget {
  final RegularizationData regularizationData;
  final int index;
  final bool isExpanded;
  final bool isCancelReasonExpanded;
  final VoidCallback onToggle;
  final VoidCallback? onToggleCancelReason;
  final VoidCallback? onEdit;
  final VoidCallback? onCancel;

  CustomRegularizationCardWidget({
    Key? key,
    required this.regularizationData,
    required this.index,
    required this.isExpanded,
    this.isCancelReasonExpanded = false,
    required this.onToggle,
    this.onToggleCancelReason,
    this.onEdit,
    this.onCancel,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final hasTotalHours = regularizationData.logs != null &&
        regularizationData.logs!.isNotEmpty &&
        regularizationData.logs!.last.totalHours != null &&
        regularizationData.logs!.last.totalHours!.trim().isNotEmpty;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _getStatusColor(),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with Date and Status
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Date: ", style: AppTextStyle.mediumNormalText.copyWith(
                    color: AppColors.white.withOpacity(0.7),
                    fontSize: 16,
                    fontWeight: FontWeight.bold,)),
              Expanded(
                child: Text(
                  DateTimeConversion.formatDateStringsWithIST(
                      regularizationData.date),
                  style: AppTextStyle.mediumNormalText.copyWith(
                    color: AppColors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (regularizationData.status?.toLowerCase() == 'pending' && onEdit != null)
                GestureDetector(
                  onTap: onEdit,
                  child: Container(
                            padding: const EdgeInsets.all(5),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: AppColors.textGreyColor,
                                width: 1,
                              ),
                            ),
                            child: Icon(
                              Icons.edit,
                              color: AppColors.textGreyColor,
                              size: 16,
                            ),
                          ),
                ),
             8.width,
              if (regularizationData.status?.toLowerCase() == 'pending' && onCancel != null)
                GestureDetector(
                  onTap: onCancel,
                  child: Container(
                            padding: const EdgeInsets.all(5),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: AppColors.redColor,
                                width: 1,
                              ),
                            ),
                            child:const Icon(
                              Icons.close,
                              color: AppColors.redColor,
                              size: 16,
                            ),
                          ),
                ),
             8.width,
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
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
          const SizedBox(height: 10),

          // In & Out Time Row
          _buildInfoRow(
            DateTimeConversion.formatTimeStringWithIST(
                regularizationData.inTime),
            DateTimeConversion.formatTimeStringWithIST(
                regularizationData.outTime),
          ),
          const SizedBox(height: 10),
          if (regularizationData.approverNames != null &&
              regularizationData.approverNames!.isNotEmpty)
            Column(
              children: [
          if (hasTotalHours) ...[
  Row(
    children: [
      Text(
        "Total Hours : ",
        style: AppTextStyle.smallNormalText.copyWith(
          color: AppColors.white.withOpacity(0.7),
          fontSize: 15,
          fontWeight: FontWeight.w500,
        ),
      ),
      Text(
        regularizationData.logs!.last.totalHours!,
        style: AppTextStyle.smallNormalText.copyWith(
          color: AppColors.white,
          fontSize: 14,
        ),
      ),
    ],
  ),
           const SizedBox(height: 10),
          ],
                Row(
                  children: [
                    Expanded(
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: "Approver: ",
                              style: AppTextStyle.smallNormalText.copyWith(
                                color: AppColors.white.withOpacity(0.7),
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            TextSpan(
                              text: regularizationData.approverNames!.join(", "),
                              style: AppTextStyle.smallNormalText.copyWith(
                                color: AppColors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
              ],
            ),
          
          if ((regularizationData.status?.toLowerCase() == "cancelled" ||
               regularizationData.status?.toLowerCase() == "rejected") &&
              regularizationData.cancelReason != null &&
              regularizationData.cancelReason!.trim().isNotEmpty)
            Column(
              children: [
                ReasonTextWidget(
                  label: "Cancel Reason:",
                  text: regularizationData.cancelReason!,
                  isExpanded: isCancelReasonExpanded,
                  onToggle: onToggleCancelReason ?? onToggle,
                  labelColor: AppColors.white.withOpacity(0.7),
                ),
                const SizedBox(height: 10),
              ],
            ),
          
          if (regularizationData.reason != null &&
              regularizationData.reason!.trim().isNotEmpty)
            Column(
              children: [
                ReasonTextWidget(
                  label: "Reason:",
                  text: regularizationData.reason ?? 'No reason provided',
                  isExpanded: isExpanded,
                  onToggle: onToggle,
                  labelColor: AppColors.white.withOpacity(0.7),
                ),
                const SizedBox(height: 10),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String inTime, String outTime) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // In Time
          Row(
            children: [
              Text(
                "In Time : ",
                style: AppTextStyle.smallNormalText.copyWith(
                  color: AppColors.white.withOpacity(0.7),
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                inTime,
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: AppColors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),

          // Out Time
          Row(
            children: [
              Text(
                "Out Time : ",
                style: AppTextStyle.smallNormalText.copyWith(
                  color: AppColors.white.withOpacity(0.7),
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                outTime,
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: AppColors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _getStatusColor() {
    switch (regularizationData.status?.toLowerCase()) {
      case 'approved':
        return AppColors.parentBgColor;
      case 'pending':
        return AppColors.orangeColor;
      case 'rejected':
        return Colors.red;
      case 'cancelled':
        return AppColors.textGreyColor;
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
      case 'cancelled':
        return 'CANCELLED';
      default:
        return 'UNKNOWN';
    }
  }
}

class ReasonTextWidget extends StatelessWidget {
  final String label;
  final String text;
  final bool isExpanded;
  final VoidCallback onToggle;
  final Color labelColor;

  ReasonTextWidget({
    Key? key,
    required this.label,
    required this.text,
    required this.isExpanded,
    required this.onToggle,
    required this.labelColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onToggle,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTextStyle.smallNormalText.copyWith(
              color: labelColor,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          6.width,
          Expanded(
            child: Text(
              text,
              style: AppTextStyle.mediumNormalText.copyWith(
                color: AppColors.white,
                fontSize: 14,
              ),
              maxLines: isExpanded ? null : 1,
              overflow: isExpanded
                  ? TextOverflow.visible
                  : TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
