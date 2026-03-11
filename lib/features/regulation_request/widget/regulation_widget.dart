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
  final String? dateLabel;
  final String? inTimeLabel;
  final String? outTimeLabel;
  final bool showStatusInHeader;
  final bool showDateInHeader;
  final ValueChanged<bool?>? onSelectionChanged;
  final VoidCallback? onTap;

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
    this.dateLabel,
    this.inTimeLabel,
    this.outTimeLabel,
    this.showStatusInHeader = false,
    this.showDateInHeader = true,
    this.onSelectionChanged,
    this.onTap,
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
      decoration: BoxDecoration(
        color: AppColors.bottomBarBackColor,
        borderRadius: BorderRadius.circular(10),
        border: showSelection && isSelected
            ? Border.all(color: AppColors.parentBgColor, width: 2)
            : null,
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.all(12),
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
                  if (showStatusInHeader && status != null && status!.isNotEmpty) ...[
                    8.width,
                    _buildStatusBadge(status!),
                  ],
                  if (showDateInHeader) ...[
                    8.width,
                    _buildTimeColumn(dateLabel ?? "Date", date),
                  ],
                ],
              ),
              10.height,

              if (showInAndOutTime)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    if (!showDateInHeader)
                      Expanded(child: _buildTimeColumn(dateLabel ?? "Date", date)),
                    if (inTime.isNotEmpty)
                      Expanded(child: _buildTimeColumn(inTimeLabel ?? "In", inTime)),
                    if (outTime.isNotEmpty)
                      _buildTimeColumn(outTimeLabel ?? "Out", outTime),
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
                  if (!showStatusInHeader && status != null && status!.isNotEmpty) _buildStatusBadge(status!),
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
        ),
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
            color: AppColors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildTotalHoursRow(String label, String time) {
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
            color: _getTotalHoursColor(),
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildStatusBadge(String status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: _getStatusColor(status).withValues(alpha:0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _getStatusColor(status)),
      ),
      child: Text(
        status.toUpperCase(),
        style: AppTextStyle.mediumNormalText.copyWith(
          fontSize: 12,
          color: _getStatusColor(status),
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      case 'pending':
        return Colors.orange;
      case 'cancelled':
        return Colors.grey;
      default:
        return Colors.blue;
    }
  }

  Widget _actionButton(
    String label,
    Color bgColor,
    Color textColor,
    VoidCallback? onPressed,
  ) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: bgColor,
        foregroundColor: textColor,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: textColor.withOpacity(0.5)),
        ),
      ),
      child: Text(
        label,
        style: AppTextStyle.mediumNormalText.copyWith(
          fontSize: 12,
          color: textColor,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}