import 'package:flutter/material.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';
import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/extension/sized_box_extension.dart';

class NoticeCardWidget extends StatelessWidget {
  final String title;
  final String message;
  final String validTill;
  final String status;
  final String createdAt;
  final List<String> attachmentTypes;
  final VoidCallback? onTap;
  final VoidCallback? onAttachmentTap;

  const NoticeCardWidget({
    super.key,
    required this.title,
    required this.message,
    required this.validTill,
    required this.status,
    required this.createdAt,
    this.attachmentTypes = const [],
    this.onTap,
    this.onAttachmentTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool isExpired = _isExpired(validTill);
    final bool isActive = status.toLowerCase() == 'active';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: isExpired 
                ? Colors.red.withOpacity(0.3)
                : isActive 
                    ? Colors.green.withOpacity(0.3)
                    : Colors.grey.withOpacity(0.3),
            width: 1,
          ),
        ),
        color: AppColors.cardBackgroundColor,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with title and status
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: AppTextStyle.mediumNormalText.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.white,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    8.width,
                    _buildStatusChip(status, isExpired),
                  ],
                ),

                12.height,

                // Message content
                Text(
                  message,
                  style: AppTextStyle.mediumNormalText.copyWith(
                    fontSize: 14,
                    color: AppColors.textGreyColor,
                    height: 1.4,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),

                16.height,

                // Attachments section
                if (attachmentTypes.isNotEmpty) ...[
                  _buildAttachmentSection(),
                  12.height,
                ],

                // Footer with dates
                Row(
                  children: [
                    Icon(
                      Icons.access_time,
                      size: 14,
                      color: AppColors.textGreyColor.withOpacity(0.7),
                    ),
                    4.width,
                    Text(
                      'Created: ${_formatDate(createdAt)}',
                      style: AppTextStyle.mediumNormalText.copyWith(
                        fontSize: 12,
                        color: AppColors.textGreyColor.withOpacity(0.8),
                      ),
                    ),
                    const Spacer(),
                    Icon(
                      isExpired ? Icons.schedule : Icons.event,
                      size: 14,
                      color: isExpired ? Colors.red : AppColors.textGreyColor.withOpacity(0.7),
                    ),
                    4.width,
                    Text(
                      'Valid till: ${_formatDate(validTill)}',
                      style: AppTextStyle.mediumNormalText.copyWith(
                        fontSize: 12,
                        color: isExpired ? Colors.red : AppColors.textGreyColor.withOpacity(0.8),
                        fontWeight: isExpired ? FontWeight.w500 : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusChip(String status, bool isExpired) {
    Color chipColor;
    Color textColor;
    String displayStatus;

    if (isExpired) {
      chipColor = Colors.red.withOpacity(0.1);
      textColor = Colors.red;
      displayStatus = 'Expired';
    } else {
      switch (status.toLowerCase()) {
        case 'active':
          chipColor = Colors.green.withOpacity(0.1);
          textColor = Colors.green;
          displayStatus = 'Active';
          break;
        case 'inactive':
          chipColor = Colors.red.withOpacity(0.1);
          textColor = Colors.red;
          displayStatus = 'Inactive';
          break;
        default:
          chipColor = Colors.orange.withOpacity(0.1);
          textColor = Colors.orange;
          displayStatus = status ?? status;
      }
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: chipColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        displayStatus,
        style: AppTextStyle.mediumNormalText.copyWith(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }

  Widget _buildAttachmentSection() {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.parentBgColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.attach_file,
            size: 16,
            color: AppColors.parentBgColor,
          ),
          6.width,
          Expanded(
            child: Text(
              '${attachmentTypes.length} attachment${attachmentTypes.length > 1 ? 's' : ''}',
              style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 12,
                color: AppColors.parentBgColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          ...attachmentTypes.take(3).map((type) => Padding(
            padding: const EdgeInsets.only(left: 4),
            child: Icon(
              _getAttachmentIcon(type),
              size: 16,
              color: AppColors.parentBgColor.withOpacity(0.8),
            ),
          )),
          if (attachmentTypes.length > 3) ...[
            4.width,
            Text(
              '+${attachmentTypes.length - 3}',
              style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 11,
                color: AppColors.parentBgColor.withOpacity(0.8),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
          if (onAttachmentTap != null) ...[
            8.width,
            GestureDetector(
              onTap: onAttachmentTap,
              child: const Icon(
                Icons.open_in_new,
                size: 14,
                color: AppColors.parentBgColor,
              ),
            ),
          ],
        ],
      ),
    );
  }

  IconData _getAttachmentIcon(String attachmentType) {
    switch (attachmentType.toLowerCase()) {
      case 'image':
        return Icons.image;
      case 'pdf':
        return Icons.picture_as_pdf;
      case 'document':
        return Icons.description;
      default:
        return Icons.attach_file;
    }
  }

  bool _isExpired(String validTill) {
    try {
      final expiryDate = DateTime.parse(validTill);
      return DateTime.now().isAfter(expiryDate);
    } catch (e) {
      return false;
    }
  }

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return "${date.day}/${date.month}/${date.year}";
    } catch (e) {
      return dateString;
    }
  }
}