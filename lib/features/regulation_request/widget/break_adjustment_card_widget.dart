import 'package:flutter/material.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';

class BreakAdjustmentCardWidget extends StatelessWidget {
  final String employeeName;
  final String? status;
  final String date;
  final String? breakStartTime;
  final String? resumedTime;
  final String? adjustedHours;
  final String? existingHours;
  final String reason;
  final String? rejectionReason;
  final List<String>? proof;
  final VoidCallback? onApprove;
  final VoidCallback? onReject;
  final VoidCallback? onViewProof;
  final String? breakTime;
  final String? resumeTime;
  final int index;
  final bool isExpanded;
  final VoidCallback onToggle;

  final String? approvedBy;
  final bool showFullDetails;
  final bool showStatusBorder;
  final bool Function(String id)? isSubRowExpanded;
  final void Function(String id)? onToggleSubRow;

  const BreakAdjustmentCardWidget({
    super.key,
    required this.employeeName,
    this.status,
    required this.date,
    this.breakStartTime,
    this.resumedTime,
    this.adjustedHours,
    this.existingHours,
    required this.reason,
    this.rejectionReason,
    this.proof,
    this.onApprove,
    this.onReject,
    this.onViewProof,
    this.breakTime,
    this.resumeTime,
    required this.index,
    required this.isExpanded,
    required this.onToggle,
    this.approvedBy,
    this.showFullDetails = true,
    this.showStatusBorder = false,
    this.isSubRowExpanded,
    this.onToggleSubRow,
  });

  Color _getStatusColor(String? rawStatus) {
    if (rawStatus == null) return Colors.grey;
    final s = rawStatus.toLowerCase();
    switch (s) {
      case 'approved':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _getStatusColor(status);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.bottomBarBackColor,
        borderRadius: BorderRadius.circular(10),
        border: showStatusBorder
            ? Border.all(
                color: statusColor.withValues(alpha: 0.5),
                width: 1,
              )
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showFullDetails)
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
            )
          else
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    "Break Adjustment",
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
              Expanded(
                  child: _buildInfoRow(
                      "Break Time", breakStartTime ?? "--", "break-$index")),
              12.width,
              Expanded(
                  child: _buildInfoRow(
                      "Resume Time", resumedTime ?? "--", "resume-$index")),
            ],
          ),
          8.height,
          if (showFullDetails) ...[
            Row(
              children: [
                Expanded(
                  child: _buildInfoRow(
                    "Existing Hours",
                    (existingHours != null && existingHours!.isNotEmpty)
                        ? existingHours!
                        : "--",
                    "existing-$index",
                  ),
                ),
                12.width,
                Expanded(
                  child: _buildInfoRow(
                    "Adjusted Hours",
                    (adjustedHours != null && adjustedHours!.isNotEmpty)
                        ? adjustedHours!
                        : "--",
                    "adjusted-$index",
                  ),
                ),
              ],
            ),
            8.height,
          ],
          Row(
            children: [
              Expanded(child: _buildInfoRow("Date", date, "date-$index")),
              if (approvedBy != null &&
                  approvedBy!.isNotEmpty &&
                  approvedBy != " " &&
                  approvedBy != "null null") ...[
                12.width,
                Expanded(
                    child: _buildInfoRow(
                        "Approved By", approvedBy!, "approved-$index")),
              ],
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
          8.height,
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Rejected Reason: ",
                style: AppTextStyle.mediumNormalText.copyWith(
                  fontSize: 13,
                  color: AppColors.textGreyColor,
                ),
              ),
              Expanded(
                child: GestureDetector(
                  onTap: onToggle,
                  child: Text(
                    (rejectionReason != null && rejectionReason!.isNotEmpty)
                        ? rejectionReason!
                        : "-",
                    maxLines: isExpanded ? null : 1,
                    overflow: isExpanded ? null : TextOverflow.ellipsis,
                    style: AppTextStyle.mediumNormalText.copyWith(
                      fontSize: 14,
                      color: AppColors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
          15.height,
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (proof != null && proof!.isNotEmpty)
                _breakAttachmentActionButtons(
                  onViewProof ?? () {},
                  "View Proof",
                ),
              if (status?.toLowerCase() == 'pending' &&
                  onApprove != null &&
                  onReject != null) ...[
                if (proof != null && proof!.isNotEmpty) 12.width,
                _breakAttachmentActionButtons(
                  onApprove!,
                  "Approve",
                  backgroundColor: Colors.green,
                ),
                12.width,
                _breakAttachmentActionButtons(
                  onReject!,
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

  Widget _buildInfoRow(String label, String value, String id) {
    return ExpandableInfoRow(
      label: label,
      value: value,
      id: id,
      isExpanded: isSubRowExpanded?.call(id) ?? false,
      onToggle: () => onToggleSubRow?.call(id),
    );
  }

  Widget _buildStatusBadge(String rawStatus) {
    final statusColor = _getStatusColor(rawStatus);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: statusColor.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: statusColor, width: 1),
      ),
      child: Text(
        rawStatus.toUpperCase(),
        style: AppTextStyle.smallNormalText.copyWith(
          color: statusColor,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class ExpandableInfoRow extends StatelessWidget {
  final String label;
  final String value;
  final String id;
  final bool isExpanded;
  final VoidCallback onToggle;

  const ExpandableInfoRow({
    super.key,
    required this.label,
    required this.value,
    required this.id,
    required this.isExpanded,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "$label: ",
          style: AppTextStyle.mediumNormalText.copyWith(
            fontSize: 12,
            color: AppColors.textGreyColor,
          ),
        ),
        Expanded(
          child: GestureDetector(
            onTap: onToggle,
            child: Text(
              value,
              style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              maxLines: isExpanded ? null : 1,
              overflow: isExpanded ? null : TextOverflow.ellipsis,
            ),
          ),
        ),
      ],
    );
  }
}
