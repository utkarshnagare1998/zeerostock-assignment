import 'package:flutter/material.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';

class RegulationWidget extends StatelessWidget {
  final String employeeName;
  final String? status;
  final String date;
  final String inTime;
  final String outTime;
  final String reason;
  final String? cancelReason;
  final bool isApproved;
  final VoidCallback? onApprove;
  final VoidCallback? onReject;
  final VoidCallback? onCancel;
  final bool showInAndOutTime;
  final int index;
  final bool isExpanded;
  final VoidCallback onToggle;
  final bool isCancelReasonExpanded;
  final VoidCallback onCancelReasonToggle;
  final String? totalHours;
  final String? shiftTotalTime;
  final bool showSelection;
  final bool isSelected;
  final ValueChanged<bool?>? onSelectionChanged;

  const RegulationWidget({
    super.key,
    required this.employeeName,
    this.status,
    required this.date,
    required this.inTime,
    required this.outTime,
    required this.reason,
    this.cancelReason,
    required this.isApproved,
    this.onApprove,
    this.onReject,
    this.onCancel,
    required this.showInAndOutTime,
    required this.index,
    required this.isExpanded,
    required this.onToggle,
    required this.isCancelReasonExpanded,
    required this.onCancelReasonToggle,
    this.totalHours,
    this.shiftTotalTime,
    this.showSelection = false,
    this.isSelected = false,
    this.onSelectionChanged,
  });

  Color _getTotalHoursColor() {
    if (totalHours == null || shiftTotalTime == null) {
      return AppColors.white;
    }

    try {
      final totalMinutes = _parseTimeToMinutes(totalHours!);
      final shiftMinutes = _parseTimeToMinutes(shiftTotalTime!);
      if (totalMinutes > shiftMinutes) {
        return AppColors.parentBgColor;
      } else if (totalMinutes < shiftMinutes) {
        return AppColors.redColorDark;
      } else {
        return AppColors.parentBgColor;
      }
    } catch (e) {
      return AppColors.white;
    }
  }

  int _parseTimeToMinutes(String time) {
    final parts = time.split(':');
    if (parts.length >= 2) {
      final hours = int.parse(parts[0]);
      final minutes = int.parse(parts[1]);
      return (hours * 60) + minutes;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.bottomBarBackColor,
        borderRadius: BorderRadius.circular(10),
        border: showSelection && isSelected
            ? Border.all(color: AppColors.parentBgColor, width: 2)
            : null,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (showSelection) ...[
                GestureDetector(
                  onTap: () => onSelectionChanged?.call(!isSelected),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeInOut,
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.parentBgColor : Colors.transparent,
                      border: Border.all(
                        color: isSelected ? AppColors.parentBgColor : Colors.grey.shade600,
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: isSelected
                        ? const Icon(
                            Icons.check_rounded,
                            size: 16,
                            color: Colors.white,
                          )
                        : null,
                  ),
                ),
                12.width,
              ],
              Expanded(
                child: Text(
                  employeeName,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyle.mediumNormalText.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.white,
                  ),
                ),
              ),
              _buildTimeColumn("Date", date),
            ],
          ),
          10.height,

          if (showInAndOutTime)
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Expanded(child: _buildTimeColumn("In", inTime)),
                _buildTimeColumn("Out", outTime),
              ],
            ),

          if (showInAndOutTime &&
              totalHours != null &&
              totalHours!.isNotEmpty) ...[
            8.height,
            _buildTotalHoursRow("Total Hours", totalHours!),
          ],

          8.height,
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
              4.width,
              Expanded(
                child: GestureDetector(
                  onTap: onToggle,
                  child: AnimatedCrossFade(
                    firstChild: Text(
                      reason.isNotEmpty ? reason : 'No reason provided',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyle.mediumNormalText.copyWith(
                        fontSize: 14,
                        color: Colors.white,
                      ),
                    ),
                    secondChild: Text(
                      reason.isNotEmpty ? reason : 'No reason provided',
                      style: AppTextStyle.mediumNormalText.copyWith(
                        fontSize: 14,
                        color: Colors.white,
                      ),
                    ),
                    crossFadeState: isExpanded
                        ? CrossFadeState.showSecond
                        : CrossFadeState.showFirst,
                    duration: const Duration(milliseconds: 300),
                  ),
                ),
              ),
            ],
          ),

          if (cancelReason != null && cancelReason!.isNotEmpty) ...[
            10.height,
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Cancel Reason: ",
                  style: AppTextStyle.mediumNormalText.copyWith(
                    fontSize: 13,
                    color: Colors.grey[400],
                  ),
                ),
                4.width,
                Expanded(
                  child: GestureDetector(
                    onTap: onCancelReasonToggle,
                    child: AnimatedCrossFade(
                      firstChild: Text(
                        cancelReason!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyle.mediumNormalText
                            .copyWith(fontSize: 14, color: Colors.white),
                      ),
                      secondChild: Text(
                        cancelReason!,
                        style: AppTextStyle.mediumNormalText
                            .copyWith(fontSize: 14, color: Colors.white),
                      ),
                      crossFadeState: isCancelReasonExpanded
                          ? CrossFadeState.showSecond
                          : CrossFadeState.showFirst,
                      duration: const Duration(milliseconds: 300),
                    ),
                  ),
                ),
              ],
            ),
          ],

          10.height,
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (status != null && status!.isNotEmpty) _buildStatusBadge(status!),
              if (onApprove != null || onReject != null || onCancel != null) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (onReject != null)
                      _actionButton(
                        "Reject",
                        AppColors.buttonBackgroundColor,
                        AppColors.redColorDark,
                        onReject,
                      ),
                    if (onReject != null && onApprove != null) 10.width,
                    if (onApprove != null)
                      ElevatedButton(
                        onPressed: onApprove,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 8),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8)),
                        ),
                        child: Text(
                          "Approve",
                          style: AppTextStyle.largeHeader.copyWith(
                            fontSize: 12,
                            color: AppColors.white,
                          ),
                        ),
                      ),
                    if (onCancel != null && isApproved) ...[
                      if (onApprove != null || onReject != null) 10.width,
                      _actionButton(
                        "Cancel",
                        AppColors.buttonBackgroundColor,
                        AppColors.redColorDark,
                        onCancel,
                      ),
                    ],
                  ],
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTimeColumn(String label, String time) {
    return Row(
      children: [
        Text(
          '$label: ',
          style: AppTextStyle.mediumNormalText.copyWith(
            fontSize: 13,
            color: AppColors.textGreyColor,
          ),
        ),
        Text(
          time,
          style: AppTextStyle.mediumNormalText.copyWith(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: AppColors.parentBgColor,
          ),
        ),
      ],
    );
  }

  Widget _buildTotalHoursRow(String label, String time) {
    final color = _getTotalHoursColor();    
    return Row(
      children: [
        Text(
          '$label: ',
          style: AppTextStyle.mediumNormalText.copyWith(
            fontSize: 13,
            color: AppColors.textGreyColor,
          ),
        ),
        Text(
          time,
          style: AppTextStyle.mediumNormalText.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _actionButton(
    String text,
    Color color,
    Color buttonTextColor,
    VoidCallback? onPressed,
  ) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        backgroundColor: AppColors.backgroundColor,
        foregroundColor: buttonTextColor,
        side: BorderSide(
          color: buttonTextColor,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        minimumSize: const Size(60, 32),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      child: Text(
        text,
        style: AppTextStyle.largeHeader.copyWith(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: buttonTextColor,
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String rawStatus) {
    final s = rawStatus.toLowerCase();
    Color statusColor;
    String statusText;

    switch (s) {
      case 'approved':
        statusColor = AppColors.parentBgColor;
        statusText = 'Approved';
        break;
      case 'pending':
        statusColor = AppColors.orangeColor;
        statusText = 'Pending';
        break;
      case 'rejected':
        statusColor = AppColors.redColorDark;
        statusText = 'Rejected';
        break;
      case 'canceled':
      case 'cancelled':
        statusColor = Colors.grey;
        statusText = s == 'canceled' ? 'Canceled' : 'Cancelled';
        break;
      default:
        statusColor = AppColors.regularizationPendingColor;
        statusText = rawStatus;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: statusColor.withValues(alpha:0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: statusColor, width: 1),
      ),
      child: Text(
        statusText.toUpperCase(),
        style: AppTextStyle.smallNormalText.copyWith(
          color: statusColor,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}