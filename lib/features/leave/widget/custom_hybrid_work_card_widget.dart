import 'package:flutter/material.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';
import '../model/get_hybrid_requests_model.dart' as hybrid_model;
import '../../../utils/date_conversion.dart';

class CustomHybridWorkCardWidget extends StatelessWidget {
  final hybrid_model.Datum hybridData;
  final int index;
  final bool isExpanded;
  final VoidCallback onToggle;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const CustomHybridWorkCardWidget({
    super.key,
    required this.hybridData,
    required this.index,
    required this.isExpanded,
    required this.onToggle,
    this.onEdit,
    this.onDelete,
  });

  Color _getStatusColor(String? rawStatus) {
    if (rawStatus == null) return Colors.grey;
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
    if (upper == 'PA') return 'Pending';
    if (upper == 'A') return 'Approved';
    if (upper == 'R') return 'Rejected';
    if (upper == 'RT') return 'Remote';

    List<String> words = raw.replaceAll(RegExp(r'[_]'), ' ').split(' ');
    words = words.map((word) {
      if (word.isEmpty) return '';
      return word[0].toUpperCase() + word.substring(1).toLowerCase();
    }).toList();
    return words.join(' ');
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _getStatusColor(hybridData.status);

    final startStr = DateTimeConversion.formatDateTimeWithIST(hybridData.workStartDate);
    final endStr = DateTimeConversion.formatDateTimeWithIST(hybridData.workEndDate);

    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(bottom: 12),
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
              if (hybridData.status.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha:0.15),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: statusColor, width: 1),
                  ),
                  child: Text(
                    _formatText(hybridData.status),
                    style: AppTextStyle.smallNormalText.copyWith(
                      color: statusColor,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
          12.height,
          Row(
            children: [
              Expanded(
                child: _buildInfoRow("Start Date", startStr),
              ),
              12.width,
              Expanded(
                child: _buildInfoRow("End Date", endStr),
              ),
            ],
          ),
          8.height,
          Row(
            children: [
              Expanded(
                child: _buildInfoRow(
                  "Override Mode",
                  _formatText(hybridData.overideMode),
                ),
              ),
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
                    hybridData.reason.isNotEmpty ? hybridData.reason : 'No reason provided',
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
        ],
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
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ],
    );
  }
}
