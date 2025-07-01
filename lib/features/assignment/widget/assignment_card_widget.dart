// assignment_card_widget.dart (Enhanced Version)
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:office_book_app/features/assignment/model/assignment_model.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';

class AssignmentCard extends StatelessWidget {
  // Core assignment data
  final String? title;
  final String? assignmentType;
  final String? status;
  final String? description;
  final String? dueDate;
  final String? createdDate;
  final List<AssignmentLink>? attachmentLinks;
  final String? assignmentId;
  final VoidCallback? onTap;

  // Customization parameters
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

  // Status color mapping
  final Map<String, Color>? statusColors;
  final Map<String, String>? statusLabels;

  const AssignmentCard({
    Key? key,
    // Core data
    this.title,
    this.assignmentType,
    this.status,
    this.description,
    this.dueDate,
    this.createdDate,
    this.attachmentLinks,
    this.assignmentId,
    this.onTap,
    
    // Customization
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
    this.dateFormat = 'dd/MM/yyyy',
    this.showAttachments = true,
    this.showCreatedDate = true,
    this.showDueDate = true,
    this.createdDateLabel = 'Date',
    this.dueDateLabel = 'Due Date',
    this.statusColors,
    this.statusLabels,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        margin: cardMargin,
        padding: cardPadding,
        decoration: BoxDecoration(
          color: cardBackgroundColor ?? AppColors.cardBackgroundColor ?? const Color(0xFF2C3E50),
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
                      // Assignment Title
                      Text(
                        title ?? 'No Title',
                        style: AppTextStyle.mediumNormalText.copyWith(
                          color: titleColor ?? AppColors.white,
                          fontSize: titleFontSize,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    4.height,
                      // Assignment Type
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
                // Status Badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _getStatusColor(status),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _getStatusText(status),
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
            
            // Description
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
            
            // Date Information Row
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
                            _formatCreatedDate(),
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
                            _formatDueDate(),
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
            
            // Assignment Links/Attachments Indicator
            if (showAttachments! && attachmentLinks != null && attachmentLinks!.isNotEmpty)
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
                      '${attachmentLinks!.length} attachment(s)',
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
    if (statusColors != null && statusColors!.containsKey(status?.toUpperCase())) {
      return statusColors![status?.toUpperCase()]!;
    }
    
    switch (status?.toUpperCase()) {
      case 'A': // Active
        return Colors.green;
      case 'P': // Pending
        return Colors.orange;
      case 'C': // Completed
        return Colors.blue;
      case 'I': // Inactive
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _getStatusText(String? status) {
    if (statusLabels != null && statusLabels!.containsKey(status?.toUpperCase())) {
      return statusLabels![status?.toUpperCase()]!;
    }
    
    switch (status?.toUpperCase()) {
      case 'A':
        return 'Active';
      case 'P':
        return 'Pending';
      case 'C':
        return 'Completed';
      case 'I':
        return 'Inactive';
      default:
        return 'Unknown';
    }
  }

  String _formatDueDate() {
    if (dueDate == null) return 'No due date';
    
    try {
      final DateTime date = DateTime.parse(dueDate!);
      final DateFormat formatter = DateFormat(dateFormat);
      return formatter.format(date);
    } catch (e) {
      return dueDate!;
    }
  }
  
  String _formatCreatedDate() {
    if (createdDate != null) {
      try {
        final DateTime date = DateTime.parse(createdDate!);
        final DateFormat formatter = DateFormat(dateFormat);
        return formatter.format(date);
      } catch (e) {
        return createdDate!;
      }
    }
    
    // Fallback to current date if no created date provided
    final DateFormat formatter = DateFormat(dateFormat);
    return formatter.format(DateTime.now());
  }

  bool _isOverdue() {
    if (dueDate == null) return false;
    
    try {
      final DateTime date = DateTime.parse(dueDate!);
      return date.isBefore(DateTime.now());
    } catch (e) {
      return false;
    }
  }
}