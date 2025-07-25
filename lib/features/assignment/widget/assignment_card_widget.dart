import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:office_book_app/features/assignment/model/assignment_model.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/date_conversion.dart';

class AssignmentCard extends StatelessWidget {
  final String? title;
  final String? assignmentType;
  final String? status;
  final String? description;
  final DateTime? dueDate;
  final String? createdDate;
  final List<AssignmentLink>? attachmentLinks;
  final String? assignmentId;
  final VoidCallback? onTap;

  final Color? cardBackgroundColor;
  final Color? titleColor;
  final Color? subtitleColor;
  final Color? descriptionColor;
  final double? titleFontSize;
  final double? subtitleFontSize;
  final double? descriptionFontSize;
  final int? descriptionMaxLines;
  final EdgeInsets? cardMargin;
  final EdgeInsets? cardPadding;
  final double? borderRadius;
  final String? dateFormat;
  final bool? showAttachments;
  final bool? showCreatedDate;
  final bool? showDueDate;
  final String? createdDateLabel;
  final String? dueDateLabel;

  final Map<String, Color>? statusColors;
  final Map<String, String>? statusLabels;

  const AssignmentCard({
    super.key,
    this.title,
    this.assignmentType,
    this.status,
    this.description,
    this.dueDate,
    this.createdDate,
    this.attachmentLinks,
    this.assignmentId,
    this.onTap,
    this.cardBackgroundColor,
    this.titleColor,
    this.subtitleColor,
    this.descriptionColor,
    this.titleFontSize = 18,
    this.subtitleFontSize = 14,
    this.descriptionFontSize = 14,
    this.descriptionMaxLines = 2,
    this.cardMargin = const EdgeInsets.symmetric(vertical: 4),
    this.cardPadding = const EdgeInsets.all(16),
    this.borderRadius = 12,
    this.dateFormat,
    this.showAttachments = true,
    this.showCreatedDate = true,
    this.showDueDate = true,
    this.createdDateLabel = 'Date',
    this.dueDateLabel = 'Due Date',
    this.statusColors,
    this.statusLabels,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        margin: cardMargin,
        padding: cardPadding,
        decoration: BoxDecoration(
          color: cardBackgroundColor ?? AppColors.cardBackgroundColor,
          borderRadius: BorderRadius.circular(borderRadius!),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title and Status Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title ?? 'No Title',
                        style: AppTextStyle.mediumNormalText.copyWith(
                          color: titleColor ?? AppColors.white,
                          fontSize: titleFontSize,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      4.height,
                      Text(
                        assignmentType ?? 'General',
                        style: AppTextStyle.mediumNormalText.copyWith(
                          color: subtitleColor ?? AppColors.textGreyColor,
                          fontSize: subtitleFontSize,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _getStatusColor(status),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    status ?? 'Unknown',
                    style: AppTextStyle.mediumNormalText.copyWith(
                      color: AppColors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            16.height,
            if (description != null && description!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Text(
                  description!,
                  style: AppTextStyle.mediumNormalText.copyWith(
                    color: descriptionColor ?? AppColors.textGreyColor,
                    fontSize: descriptionFontSize,
                  ),
                  maxLines: descriptionMaxLines,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            if (showCreatedDate! || showDueDate!)
              Row(
                children: [
                  if (showCreatedDate!)
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            createdDateLabel!,
                            style: AppTextStyle.mediumNormalText.copyWith(
                              color: subtitleColor ?? AppColors.textGreyColor,
                              fontSize: 12,
                            ),
                          ),
                          4.height,
                          Text(
                            DateTimeConversion.formatDateString(createdDate),
                            style: AppTextStyle.mediumNormalText.copyWith(
                              color: titleColor ?? AppColors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (showDueDate!)
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            dueDateLabel!,
                            style: AppTextStyle.mediumNormalText.copyWith(
                              color: subtitleColor ?? AppColors.textGreyColor,
                              fontSize: 12,
                            ),
                          ),
                          4.height,
                          Text(
                            DateTimeConversion.formatDateTime(dueDate),
                            style: AppTextStyle.mediumNormalText.copyWith(
                              color: _isOverdue() ? Colors.red : (titleColor ?? AppColors.white),
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            if (showAttachments! &&
                attachmentLinks != null &&
                attachmentLinks!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Row(
                  children: [
                    Icon(
                      Icons.attachment,
                      color: subtitleColor ?? AppColors.textGreyColor,
                      size: 16,
                    ),
                    4.width,
                    Text(
                      '${attachmentLinks!.length} attachments',
                      style: AppTextStyle.mediumNormalText.copyWith(
                        color: subtitleColor ?? AppColors.textGreyColor,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String? status) {
    final normalizedStatus = status?.toLowerCase();
    if (statusColors != null && statusColors!.containsKey(normalizedStatus)) {
      return statusColors![normalizedStatus]!;
    }
    switch (normalizedStatus) {
      case 'submitted':
        return Colors.green;
      case 'not submitted':
        return Colors.red;
      case 'pending':
        return Colors.orange;
      case 'active':
        return Colors.blue;
      case 'inactive':
        return Colors.grey;
      default:
        return Colors.grey.shade400;
    }
  }

  String _formatDueDate() {
    if (dueDate == null) return 'No due date';
    try {
      final date = DateTime.parse(dueDate.toString());
      return DateFormat(DateTimeConversion.dateFormat).format(date);
    } catch (e) {
      return dueDate!.toString();
    }
  }
  String _formatCreatedDate() {
    if (createdDate != null) {
      try {
        final date = DateTime.parse(createdDate!);
        return DateFormat(DateTimeConversion.dateFormat).format(date);
      } catch (e) {
        return createdDate!;
      }
    }
    return DateFormat(DateTimeConversion.dateFormat).format(DateTime.now());
  }

  bool _isOverdue() {
    if (dueDate == null) return false;
    try {
      final date = DateTime.parse(dueDate!.toString());
      return date.isBefore(DateTime.now());
    } catch (e) {
      return false;
    }
  }
}