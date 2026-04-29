import 'package:flutter/material.dart';
import '../../../utils/extension/sized_box_extension.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';
import '../model/get_outdoor_duty_requests_model.dart' as od_model;
import '../../../utils/date_conversion.dart';

class CustomOutdoorDutyCardWidget extends StatelessWidget {
  final od_model.Datum odData;
  final int index;
  final bool isExpanded;
  final VoidCallback onToggle;
  final bool isRejectedReasonExpanded;
  final VoidCallback? onToggleRejectedReason;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onCancel;
  final VoidCallback? onTap;

  const CustomOutdoorDutyCardWidget({
    super.key,
    required this.odData,
    required this.index,
    required this.isExpanded,
    required this.onToggle,
    this.isRejectedReasonExpanded = false,
    this.onToggleRejectedReason,
    this.onEdit,
    this.onDelete,
    this.onCancel,
    this.onTap,
  });

  Color _getStatusColor(String? rawStatus) {
    if (rawStatus == null) return AppColors.textGreyColor;
    switch (rawStatus.toUpperCase()) {
      case 'PENDING':
      case 'PA':
      case 'P':
        return Colors.orange;
      case 'APPROVED':
      case 'A':
        return Colors.green;
      case 'REJECTED':
      case 'R':
        return Colors.red;
      case 'CANCELLED':
      case 'C':
        return const Color(0xFFE64E16);
      default:
        return Colors.orange;
    }
  }

  String _formatText(String? raw) {
    if (raw == null || raw.isEmpty) return '-';
    final String upper = raw.toUpperCase();
    if (upper == 'PA' || upper == 'P') return 'PENDING';
    if (upper == 'A') return 'APPROVED';
    if (upper == 'R') return 'REJECTED';
    if (upper == 'RT') return 'REMOTE';
    if (upper == 'C' || upper == 'CANCELLED') return 'CANCELLED';

    List<String> words = raw.replaceAll(RegExp(r'[_]'), ' ').split(' ');
    words = words.map((word) {
      if (word.isEmpty) return '';
      return word[0].toUpperCase() + word.substring(1).toLowerCase();
    }).toList();
    return words.join(' ');
  }

  @override
  Widget build(BuildContext context) {
    final effectiveStatus = odData.status ?? 'PENDING';
    final statusColor = _getStatusColor(effectiveStatus);
    
    final startStr = DateTimeConversion.formatDateTimeWithIST(odData.workStartDate);
    final endStr = DateTimeConversion.formatDateTimeWithIST(odData.workEndDate);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.all(12),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppColors.bottomBarBackColor,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: statusColor.withValues(alpha:0.3), width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    "${odData.user?.firstName ?? ''} ${odData.user?.lastName ?? ''}".trim(),
                    style: AppTextStyle.mediumNormalText.copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.white,
                    ),
                  ),
                ),
                if ((effectiveStatus.toUpperCase() == 'PENDING' || 
                    effectiveStatus.toUpperCase() == 'PA' || 
                    effectiveStatus.toUpperCase() == 'P') && 
                    (odData.createdBy == odData.userId)) ...[
                  if (onEdit != null)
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
                        child: const Icon(
                          Icons.edit,
                          color: AppColors.textGreyColor,
                          size: 16,
                        ),
                      ),
                    ),
                  8.width,
                  if (onDelete != null)
                    GestureDetector(
                      onTap: onDelete,
                      child: Container(
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AppColors.redColor,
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
                  8.width,
                ],
                if (effectiveStatus.toUpperCase() == 'APPROVED' || effectiveStatus.toUpperCase() == 'A') ...[
                  if (onCancel != null)
                    GestureDetector(
                      onTap: onCancel,
                      child: Container(
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AppColors.textGreyColor,
                            width: 1,
                          ),
                        ),
                        child: const Icon(
                          Icons.cancel_outlined,
                          color: AppColors.textGreyColor,
                          size: 16,
                        ),
                      ),
                    ),
                  8.width,
                ],
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: statusColor, width: 1),
                  ),
                  child: Text(
                    _formatText(effectiveStatus),
                    style: AppTextStyle.smallNormalText.copyWith(
                      color: statusColor,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            8.height,
            Builder(
              builder: (context) {
                final bool isSameDate = odData.workStartDate?.year == odData.workEndDate?.year &&
                                      odData.workStartDate?.month == odData.workEndDate?.month &&
                                      odData.workStartDate?.day == odData.workEndDate?.day;
                
                return Text(
                  isSameDate ? startStr : '$startStr to $endStr',
                  style: AppTextStyle.mediumNormalText.copyWith(
                    color: AppColors.white,
                    fontSize: 14,
                  ),
                );
              },
            ),
            10.height,
            GestureDetector(
              onTap: onToggle,
              child: RichText(
                maxLines: isExpanded ? null : 1,
                overflow: isExpanded ? TextOverflow.clip : TextOverflow.ellipsis,
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: "Reason: ",
                      style: AppTextStyle.mediumNormalText.copyWith(
                        color: AppColors.textGreyColor,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    TextSpan(
                      text: (odData.reason?.isNotEmpty ?? false) ? odData.reason : 'No reason provided',
                      style: AppTextStyle.mediumNormalText.copyWith(
                        color: AppColors.white,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            8.height,
            GestureDetector(
              onTap: onToggleRejectedReason ?? onToggle,
              child: RichText(
                maxLines: isRejectedReasonExpanded ? null : 1,
                overflow: isRejectedReasonExpanded ? TextOverflow.clip : TextOverflow.ellipsis,
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: "Rejected Reason: ",
                      style: AppTextStyle.mediumNormalText.copyWith(
                        color: AppColors.textGreyColor,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    TextSpan(
                      text: (odData.rejectedReason != null && odData.rejectedReason.toString().isNotEmpty) ? odData.rejectedReason.toString() : '-',
                      style: AppTextStyle.mediumNormalText.copyWith(
                        color: AppColors.white,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
