import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/features/leave/view/invalid_attendance_workflow_screen.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';
import 'package:office_book_app/utils/date_conversion.dart';
import 'package:office_book_app/features/leave/model/invalid_attendance_response_model.dart';

class CustomInvalidAttendanceCardWidget extends StatelessWidget {
  final InvalidAttendanceData data;
  final int index;
  final bool isExpanded;
  final VoidCallback onToggle;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const CustomInvalidAttendanceCardWidget({
    Key? key,
    required this.data,
    required this.index,
    required this.isExpanded,
    required this.onToggle,
    this.onEdit,
    this.onDelete,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final String date = data.date ?? '';
    final String reason = data.reason ?? 'No reason provided';
    final String status = data.status ?? 'pending';
    final bool isPending =
        status.toLowerCase() == 'pending' || status.toLowerCase() == 'p';

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        if (data.id != null) {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) =>
                  InvalidAttendanceWorkflowScreen(requestId: data.id!),
            ),
          );
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.cardBackgroundColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isPending ? AppColors.orangeColor : _getStatusColor(status),
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
      
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        "Date: ",
                        style: AppTextStyle.mediumNormalText.copyWith(
                          color: AppColors.white.withValues(alpha: 0.7),
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        DateTimeConversion.formatDateDynamic(date,
                            outputFormat: 'dd/MM/yyyy'),
                        style: AppTextStyle.mediumNormalText.copyWith(
                          color: AppColors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),

           
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Edit Icon
                    if (isPending && onEdit != null)
                      Padding(
                        padding: const EdgeInsets.only(right: 6.0),
                        child: GestureDetector(
                          onTap: onEdit,
                          child: Container(
                            padding: const EdgeInsets.all(5),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: AppColors.textGreyColor
                                    .withValues(alpha: 0.5),
                                width: 1,
                              ),
                            ),
                            child: const Icon(
                              Icons.edit,
                              color: AppColors.textGreyColor,
                              size: 16,
                            ),
                          ),
                        ),
                      ),

                    // Delete Icon
                    if (isPending && onDelete != null)
                      Padding(
                        padding: const EdgeInsets.only(right: 6.0),
                        child: GestureDetector(
                          onTap: onDelete,
                          child: Container(
                            padding: const EdgeInsets.all(5),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color:
                                    AppColors.redColor.withValues(alpha: 0.5),
                                width: 1,
                              ),
                            ),
                            child: const Icon(
                              Icons.delete,
                              color: AppColors.redColor,
                              size: 16,
                            ),
                          ),
                        ),
                      ),

                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color:
                            _getStatusColor(status).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color:
                              _getStatusColor(status).withValues(alpha: 0.5),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        _getStatusText(status),
                        style: AppTextStyle.smallNormalText.copyWith(
                          color: _getStatusColor(status),
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),

            12.height,

            if (reason.isNotEmpty)
              _ReasonTextWidget(
                label: "Reason:",
                text: reason,
                isExpanded: isExpanded,
                onToggle: onToggle,
                labelColor: AppColors.white.withValues(alpha: 0.7),
              ),

            if (status.toLowerCase() == 'rejected' || status.toLowerCase() == 'r') ...[
              12.height,
              _ReasonTextWidget(
                label: "Reject Reason:",
                text: (data.cancelReason ?? '').isEmpty ? "-" : data.cancelReason!,
                isExpanded: isExpanded,
                onToggle: onToggle,
                labelColor: AppColors.white.withValues(alpha: 0.7),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
      case 'a':
        return AppColors.parentBgColor;
      case 'pending':
      case 'p':
        return AppColors.orangeColor;
      case 'rejected':
      case 'r':
        return Colors.red;
      case 'cancelled':
      case 'c':
        return AppColors.textGreyColor;
      default:
        return AppColors.textGreyColor;
    }
  }

  String _getStatusText(String status) {
    switch (status.toLowerCase()) {
      case 'a':
      case 'approved':
        return 'APPROVED';
      case 'p':
      case 'pending':
        return 'PENDING';
      case 'r':
      case 'rejected':
        return 'REJECTED';
      case 'c':
      case 'cancelled':
        return 'CANCELLED';
      default:
        return status.toUpperCase();
    }
  }
}

class _ReasonTextWidget extends StatelessWidget {
  final String label;
  final String text;
  final bool isExpanded;
  final VoidCallback onToggle;
  final Color labelColor;

  const _ReasonTextWidget({
    Key? key,
    required this.label,
    required this.text,
    required this.isExpanded,
    required this.onToggle,
    required this.labelColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onToggle,
      child: RichText(
        maxLines: isExpanded ? null : 1,
        overflow: isExpanded ? TextOverflow.visible : TextOverflow.ellipsis,
        text: TextSpan(
          children: [
            TextSpan(
              text: label,
              style: AppTextStyle.mediumNormalText.copyWith(
                color: labelColor,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            const TextSpan(text: " "),
            TextSpan(
              text: text,
              style: AppTextStyle.mediumNormalText.copyWith(
                color: AppColors.white,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}