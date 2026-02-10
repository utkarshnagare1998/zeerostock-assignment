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
  final String? breakTime;
  final String? resumeTime;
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
    this.breakTime,
    this.resumeTime,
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
              Expanded(child: _buildInfoRow("Break Time", breakTime ?? "--")),
              12.width,
              Expanded(child: _buildInfoRow("Resume Time", resumeTime ?? "--")),
            ],
          ),
          8.height,

          Row(
            children: [
              Expanded(child: _buildInfoRow("Adjusted Break", breakStartTime)),
              12.width,
              Expanded(child: _buildInfoRow("Adjusted Resume", resumedTime)),
            ],
          ),
          8.height,

          Row(
            children: [
              Expanded(
                child: _buildInfoRow(
                  "Existing Hours",
                  (existingHours != null && existingHours!.isNotEmpty)
                      ? existingHours!
                      : "--",
                ),
              ),
              12.width,
              Expanded(
                child: _buildInfoRow(
                  "Adjusted Hours",
                  (adjustedHours != null && adjustedHours!.isNotEmpty)
                      ? adjustedHours!
                      : "--",
                ),
              ),
            ],
          ),
          8.height,
          _buildInfoRow("Date", date),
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

  Widget _buildInfoRow(String label, String value) {
    return ExpandableInfoRow(label: label, value: value);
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

class ExpandableInfoRow extends StatefulWidget {
  final String label;
  final String value;

  const ExpandableInfoRow({
    super.key,
    required this.label,
    required this.value,
  });

  @override
  State<ExpandableInfoRow> createState() => _ExpandableInfoRowState();
}

class _ExpandableInfoRowState extends State<ExpandableInfoRow> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "${widget.label}: ",
          style: AppTextStyle.mediumNormalText.copyWith(
            fontSize: 12,
            color: AppColors.textGreyColor,
          ),
        ),
        Expanded(
          child: GestureDetector(
            onTap: () {
              setState(() {
                _isExpanded = !_isExpanded;
              });
            },
            child: Text(
              widget.value,
              style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppColors.parentBgColor,
              ),
              maxLines: _isExpanded ? null : 1,
              overflow: _isExpanded ? null : TextOverflow.ellipsis,
            ),
          ),
        ),
      ],
    );
  }
}