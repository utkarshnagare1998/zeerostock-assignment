
import 'package:flutter/material.dart';
import '../../../utils/extension/sized_box_extension.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';
import '../model/get_hybrid_requests_model.dart' as hybrid_model;
import '../../../utils/date_conversion.dart';

class CustomHybridWorkCardWidget extends StatelessWidget {
  final hybrid_model.Datum hybridData;
  final int index;
  final bool isExpanded;
  final VoidCallback onToggle;
  final bool isRejectedReasonExpanded;
  final VoidCallback? onToggleRejectedReason;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onTap;

  const CustomHybridWorkCardWidget({
    super.key,
    required this.hybridData,
    required this.index,
    required this.isExpanded,
    required this.onToggle,
    this.isRejectedReasonExpanded = false,
    this.onToggleRejectedReason,
    this.onEdit,
    this.onDelete,
    this.onTap,
  });

  Color _getStatusColor(String? rawStatus) {
    if (rawStatus == null) return AppColors.textGreyColor;
    switch (rawStatus.toUpperCase()) {
      case 'APPROVED':
      case 'A':
        return Colors.green;
      case 'PENDING':
      case 'PA':
        return Colors.orange;
      case 'REJECTED':
      case 'R':
        return Colors.red;
      case 'CANCELLED':
        return Colors.grey;
      default:
        return Colors.orange;
    }
  }

  String _formatText(String? raw) {
    if (raw == null || raw.isEmpty) return '-';
    final String upper = raw.toUpperCase();
    if (upper == 'PA') return 'PENDING';
    if (upper == 'A') return 'APPROVED';
    if (upper == 'R') return 'REJECTED';
    if (upper == 'RT') return 'REMOTE';
    if (upper == 'C') return 'CANCELLED';

    List<String> words = raw.replaceAll(RegExp(r'[_]'), ' ').split(' ');
    words = words.map((word) {
      if (word.isEmpty) return '';
      return word[0].toUpperCase() + word.substring(1).toLowerCase();
    }).toList();
    return words.join(' ');
  }

  @override
  Widget build(BuildContext context) {
    final effectiveStatus = (hybridData.workflowLevelStatus != null && hybridData.workflowLevelStatus!.trim().isNotEmpty)
        ? hybridData.workflowLevelStatus!
        : hybridData.status;

    final statusColor = _getStatusColor(effectiveStatus);
    final startStr = DateTimeConversion.formatDateTimeWithIST(hybridData.workStartDate);
    final endStr = DateTimeConversion.formatDateTimeWithIST(hybridData.workEndDate);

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
                    "${hybridData.user.firstName} ${hybridData.user.lastName}".trim(),
                    style: AppTextStyle.mediumNormalText.copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.white,
                    ),
                  ),
                ),
                if (hybridData.status.toUpperCase() == 'PENDING' || hybridData.status.toUpperCase() == 'PA') ...[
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
                if (effectiveStatus.isNotEmpty)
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
            Text(
              '$startStr to $endStr',
              style: AppTextStyle.mediumNormalText.copyWith(
                color: AppColors.white,
                fontSize: 14,
              ),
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
                      text: hybridData.reason.isNotEmpty ? hybridData.reason : 'No reason provided',
                      style: AppTextStyle.mediumNormalText.copyWith(
                        color: AppColors.white,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if ((effectiveStatus.toUpperCase() == 'REJECTED' ||
                    effectiveStatus.toUpperCase() == 'R') &&
                hybridData.workflowReason != null &&
                hybridData.workflowReason!.trim().isNotEmpty) ...[
              8.height,
              GestureDetector(
                onTap: onToggleRejectedReason ?? onToggle,
                child: RichText(
                  maxLines: isRejectedReasonExpanded ? null : 1,
                  overflow: isRejectedReasonExpanded
                      ? TextOverflow.clip
                      : TextOverflow.ellipsis,
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: "Cancle Reason: ",
                        style: AppTextStyle.mediumNormalText.copyWith(
                          color: AppColors.textGreyColor,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextSpan(
                        text: hybridData.workflowReason!,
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
          ],
        ),
      ),
    );
    
  }

  Widget _buildInfoRow(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyle.smallNormalText.copyWith(
            color: AppColors.textGreyColor,
            fontSize: 11,
          ),
        ),
        2.height,
        Text(
          value,
          style: AppTextStyle.mediumNormalText.copyWith(
            color:AppColors.white,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ],
    );
  }
}
 
 
