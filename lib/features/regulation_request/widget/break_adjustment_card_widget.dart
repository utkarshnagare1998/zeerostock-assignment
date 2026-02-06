import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/widgets/buttons/primary_elevated_button.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';

class BreakAdjustmentCardWidget extends StatelessWidget {
  final String employeeName;
  final String? status;
  final String date;
  final String breakStartTime;
  final String resumedTime;
  final String? adjustedHours;
  final String? existingHours;
  final String reason;
  final String? rejectionReason;
  final List<String>? proof;
  final VoidCallback? onApprove;
  final VoidCallback? onReject;
  final VoidCallback? onViewProof;
  final int index;
  final bool isExpanded;
  final VoidCallback onToggle;

  const BreakAdjustmentCardWidget({
    super.key,
    required this.employeeName,
    this.status,
    required this.date,
    required this.breakStartTime,
    required this.resumedTime,
    this.adjustedHours,
    this.existingHours,
    required this.reason,
    this.rejectionReason,
    this.proof,
    this.onApprove,
    this.onReject,
    this.onViewProof,
    required this.index,
    required this.isExpanded,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.bottomBarBackColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  employeeName,
                  style: AppTextStyle.mediumNormalText.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.white,
                  ),
                ),
              ),
              if (status != null) _buildStatusBadge(status!),
            ],
          ),
          12.height,

          Row(
            children: [
              Expanded(child: _buildInfoColumn("Date", date)),
              Expanded(child: _buildInfoColumn("Break", breakStartTime)),
              Expanded(child: _buildInfoColumn("Resumed", resumedTime)),
            ],
          ),
          12.height,

          Row(
            children: [
              Expanded(
                child: _buildInfoColumn(
                  "Existing Hours",
                  (existingHours != null && existingHours!.isNotEmpty)
                      ? existingHours!
                      : "--",
                ),
              ),
              Expanded(
                child: _buildInfoColumn(
                  "Adjusted Hours",
                  (adjustedHours != null && adjustedHours!.isNotEmpty)
                      ? adjustedHours!
                      : "--",
                ),
              ),
               Expanded(child: _buildInfoColumn("", '')),
            ],
          ),
          12.height,

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Reason: ",
                style: AppTextStyle.mediumNormalText.copyWith(
                  fontSize: 13,
                  color: Colors.grey[400],
                ),
              ),
              Expanded(
                child: GestureDetector(
                  onTap: onToggle,
                  child: Text(
                    reason.isNotEmpty ? reason : 'No reason provided',
                    maxLines: isExpanded ? null : 1,
                    overflow: isExpanded ? null : TextOverflow.ellipsis,
                    style: AppTextStyle.mediumNormalText.copyWith(
                      fontSize: 14,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),

          if (rejectionReason != null && rejectionReason!.isNotEmpty) ...[
            8.height,
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Rejection Reason: ",
                  style: AppTextStyle.mediumNormalText.copyWith(
                    fontSize: 13,
                    color: Colors.red[300],
                  ),
                ),
                Expanded(
                  child: Text(
                    rejectionReason!,
                    style: AppTextStyle.mediumNormalText.copyWith(
                      fontSize: 14,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ],

          15.height,

          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (proof != null && proof!.isNotEmpty)
                _breakAttachmentActionButtons(
                  onViewProof ?? () {},
                  "View Proof",
                ),
              if (status?.toLowerCase() == 'pending') ...[
                if (proof != null && proof!.isNotEmpty) 12.width,
                _breakAttachmentActionButtons(
                  onApprove ?? () {},
                  "Approve",
                  backgroundColor: Colors.green,
                ),
                12.width,
                _breakAttachmentActionButtons(
                  onReject ?? () {},
                  "Reject",
                  backgroundColor: Colors.red,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _breakAttachmentActionButtons(
    VoidCallback onPressed,
    String label, {
    Color? backgroundColor,
  }) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: backgroundColor ?? AppColors.parentBgColor,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      child: Text(
        label,
        style: AppTextStyle.largeHeader.copyWith(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildInfoColumn(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyle.mediumNormalText.copyWith(
            fontSize: 12,
            color: AppColors.textGreyColor,
          ),
        ),
        4.height,
        Text(
          value,
          style: AppTextStyle.mediumNormalText.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: AppColors.parentBgColor,
          ),
        ),
      ],
    );
  }

  Widget _buildStatusBadge(String rawStatus) {
    final s = rawStatus.toLowerCase();
    Color statusColor;
    String statusText;

    switch (s) {
      case 'approved':
        statusColor = Colors.green;
        statusText = 'Approved';
        break;
      case 'pending':
        statusColor = Colors.orange;
        statusText = 'Pending';
        break;
      case 'rejected':
        statusColor = Colors.red;
        statusText = 'Rejected';
        break;
      default:
        statusColor = Colors.grey;
        statusText = rawStatus;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: statusColor, width: 1),
      ),
      child: Text(
        statusText.toUpperCase(),
        style: AppTextStyle.smallNormalText.copyWith(
          color: statusColor,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}