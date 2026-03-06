// document_card_widget.dart
import 'package:flutter/material.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';

import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/date_conversion.dart';
import '../../../../utils/widgets/buttons/primary_elevated_button.dart';
import '../model/document_model.dart';

class DocumentCardWidget extends StatelessWidget {
  final DocumentRequirement requirement;
  final VoidCallback onUpload;
  final VoidCallback? onView;
  final VoidCallback? onDelete;
  final bool isUploading;

  const DocumentCardWidget({
    super.key,
    required this.requirement,
    required this.onUpload,
    this.onView,
    this.onDelete,
    this.isUploading = false,
  });

  @override
  Widget build(BuildContext context) {
    final isUploaded = requirement.uploadedDocument != null;
    final documentType = requirement.documentTypes;
    final uploadedDoc = requirement.uploadedDocument;
    // Check if document is approved
    final isApproved = uploadedDoc?.approvalStatus?.toLowerCase() == 'approved';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bottomBarBackColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha:0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with document type and status
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      documentType?.name ?? 'Unknown Document',
                      style: AppTextStyle.mediumNormalText.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textGreyColor,
                      ),
                    ),
                    if (documentType?.documentCategory?.name != null) ...[
                      4.height,
                      Text(
                        documentType!.documentCategory!.name!,
                        style: AppTextStyle.mediumNormalText.copyWith(
                          fontSize: 12,
                          color: AppColors.textGreyColor,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              // Status badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _getStatusColor(_getStatusText()).withValues(alpha:0.1),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: _getStatusColor(_getStatusText()),
                    width: 1,
                  ),
                ),
                child: Text(
                  _getStatusText(),
                  style: AppTextStyle.mediumNormalText.copyWith(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: _getStatusColor(_getStatusText()),
                  ),
                ),
              ),
            ],
          ),
          12.height,
          // Document details
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.backgroundColor.withValues(alpha:0.3),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDescriptionRow(context, 'Description', documentType?.description ?? 'No description'),
                8.height,
                _buildDetailRow('Max File Size', '${documentType?.maxFileSizeMb ?? 5} MB'),
                8.height,
                _buildDetailRow('Allowed Formats', _getAllowedFormatsText()),
                8.height, 
                Row(
                  children: [
                    _buildRequiredBadge(requirement.isMandatory ?? false),
                    8.width,
                    if (requirement.approvalRequired == true)
                      _buildApprovalBadge(),
                  ],
                ),
              ],
            ),
          ),

          // Uploaded document info (if exists)
          if (isUploaded && uploadedDoc != null) ...[
            12.height,
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green.withValues(alpha:0.05),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.green.withValues(alpha:0.2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.check_circle, color: Colors.green, size: 16),
                      8.width,
                      Text(
                        'Uploaded Document',
                        style: AppTextStyle.mediumNormalText.copyWith(
                          fontWeight: FontWeight.w600,
                          color: Colors.green,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  8.height,
                  _buildDetailRow('File Name', uploadedDoc.originalFilename ?? 'Unknown'),
                  4.height,
                  if (uploadedDoc.createdAt != null)
                    _buildDetailRow('Upload Date', 
                      DateTimeConversion.formatDateTime(uploadedDoc.createdAt!)),
                  4.height,
                  _buildDetailRow('Approval Status', 
                    (uploadedDoc.approvalStatus ?? 'unknown').toUpperCase()),
                  if (uploadedDoc.approvalStatus?.toLowerCase() == 'rejected' &&
                      uploadedDoc.notes != null &&
                      uploadedDoc.notes!.isNotEmpty) ...[
                    4.height,
                    _buildRejectedReasonRow(context, 'Rejected Reason', uploadedDoc.notes!),
                  ],
                ],
              ),
            ),
          ],
        

          16.height,

          // Action buttons
          if (!isUploaded) ...[
            // Single upload button when not uploaded
            SizedBox(
              width: double.infinity,
              child: PrimaryElevatedButton(
                label: isUploading ? "Uploading..." : "Upload Document",
                onPressed: isUploading ? null : onUpload,
                buttonColor: AppColors.parentBgColor,
                borderRadius: 8,
                height: 40,
              ),
            ),
          ] else ...[
            // Action buttons when uploaded - conditional based on approval status
            if (isApproved) ...[
              // Only show View button for approved documents
              SizedBox(
                width: double.infinity,
                child: PrimaryElevatedButton(
                  label: "View Document",
                  onPressed: onView,
                  buttonColor: AppColors.parentBgColor,
                  borderRadius: 8,
                  height: 40,
                ),
              ),
            ] else ...[
              // Show both View and Re-upload buttons for non-approved documents
              Row(
                children: [
                  Expanded(
                    child: PrimaryElevatedButton(
                      label: "View",
                      onPressed: onView,
                      buttonColor: AppColors.parentBgColor,
                      borderRadius: 8,
                      height: 40,
                    ),
                  ),
                  12.width,
                  Expanded(
                    child: PrimaryElevatedButton(
                      label: "Re-upload",
                      onPressed: isUploading ? null : onUpload,
                      buttonColor: Colors.orange,
                      borderRadius: 8,
                      height: 40,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ],
      ),
    );
  }

  String _getStatusText() {
    if (requirement.uploadedDocument == null) return 'Not Uploaded';
    return (requirement.uploadedDocument?.approvalStatus ?? 'unknown').toUpperCase();
  }

  /// ENHANCED: Get allowed formats with better display
  String _getAllowedFormatsText() {
    final allowedFormats = requirement.documentTypes?.allowedFormats;
    if (allowedFormats == null || allowedFormats.isEmpty) {
      return 'No formats specified';
    }
    
    return allowedFormats.map((format) => format.toUpperCase()).join(', ');
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 100,
          child: Text(
            '$label:',
            style: AppTextStyle.mediumNormalText.copyWith(
              fontSize: 12,
              color: AppColors.textGreyColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: AppTextStyle.mediumNormalText.copyWith(
              fontSize: 12,
              color: AppColors.textGreyColor,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDescriptionRow(
      BuildContext context, String label, String fullValue) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 100,
          child: Text(
            '$label:',
            style: AppTextStyle.mediumNormalText.copyWith(
              fontSize: 12,
              color: AppColors.textGreyColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(
          child: GestureDetector(
            onTap: () {
              showDialog<void>(
                context: context,
                builder: (ctx) {
                  return AlertDialog(
                    backgroundColor: AppColors.cardBackgroundColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    title: Text(
                      label,
                      style: AppTextStyle.mediumNormalText.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textGreyColor,
                      ),
                    ),
                    content: SingleChildScrollView(
                      child: Text(
                        fullValue.isEmpty ? 'No description' : fullValue,
                        style: AppTextStyle.mediumNormalText.copyWith(
                          fontSize: 13,
                          color: AppColors.textGreyColor,
                        ),
                      ),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(ctx).pop(),
                        child: const Text('Close'),
                      ),
                    ],
                  );
                },
              );
            },
            child: Text(
              fullValue.isEmpty ? 'No description' : fullValue,
              style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 12,
                color: AppColors.textGreyColor,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRejectedReasonRow(
      BuildContext context, String label, String fullValue) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 100,
          child: Text(
            '$label:',
            style: AppTextStyle.mediumNormalText.copyWith(
              fontSize: 12,
              color: AppColors.textGreyColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(
          child: GestureDetector(
            onTap: () {
              showDialog<void>(
                context: context,
                builder: (ctx) {
                  return AlertDialog(
                    backgroundColor: AppColors.cardBackgroundColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    title: Text(
                      label,
                      style: AppTextStyle.mediumNormalText.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textGreyColor,
                      ),
                    ),
                    content: SingleChildScrollView(
                      child: Text(
                        fullValue,
                        style: AppTextStyle.mediumNormalText.copyWith(
                          fontSize: 13,
                          color: AppColors.textGreyColor,
                        ),
                      ),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(ctx).pop(),
                        child: const Text('Close'),
                      ),
                    ],
                  );
                },
              );
            },
            child: Text(
              fullValue,
              style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 12,
                color: AppColors.textGreyColor,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              ),
          ),
        ),
      ],
    );
  }

  Widget _buildRequiredBadge(bool isRequired) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: isRequired ? Colors.red.withValues(alpha:0.1) : Colors.grey.withValues(alpha:0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        isRequired ? 'MANDATORY' : 'OPTIONAL',
        style: AppTextStyle.mediumNormalText.copyWith(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: isRequired ? Colors.red : Colors.grey,
        ),
      ),
    );
  }

  Widget _buildApprovalBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.blue.withValues(alpha:0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child:  Text(
        'APPROVAL REQUIRED',
        style: AppTextStyle.mediumNormalText.copyWith(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: Colors.blue,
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
      case 'not uploaded':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }
}

// document_stats_widget.dart - NO CHANGES NEEDED, keeping original
class DocumentStatsWidget extends StatefulWidget {
  final Map<String, int> stats;

  const DocumentStatsWidget({
    super.key,
    required this.stats,
  });

  @override
  State<DocumentStatsWidget> createState() => _DocumentStatsWidgetState();
}

class _DocumentStatsWidgetState extends State<DocumentStatsWidget>
    with SingleTickerProviderStateMixin {
  bool _isExpanded = false;
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _animation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _toggleExpanded() {
    setState(() {
      _isExpanded = !_isExpanded;
      if (_isExpanded) {
        _animationController.forward();
      } else {
        _animationController.reverse();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bottomBarBackColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha:0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with dropdown icon
          InkWell(
            onTap: _toggleExpanded,
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Document Status Overview',
                    style: AppTextStyle.mediumNormalText.copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textGreyColor,
                    ),
                  ),
                  AnimatedRotation(
                    turns: _isExpanded ? 0.5 : 0.0,
                    duration: const Duration(milliseconds: 300),
                    child: const Icon(
                      Icons.keyboard_arrow_down,
                      color: AppColors.textGreyColor,
                      size: 24,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Expandable content
          SizeTransition(
            sizeFactor: _animation,
            child: Column(
              children: [
                16.height,
                Row(
                  children: [
                    Expanded(
                      child: _buildStatItem(
                        'Total',
                        widget.stats['total'] ?? 0,
                        Colors.blue,
                        Icons.description,
                      ),
                    ),
                    Expanded(
                      child: _buildStatItem(
                        'Uploaded',
                        widget.stats['uploaded'] ?? 0,
                        Colors.green,
                        Icons.upload_file,
                      ),
                    ),
                  ],
                ),
                12.height,
                Row(
                  children: [
                    Expanded(
                      child: _buildStatItem(
                        'Pending',
                        widget.stats['pending'] ?? 0,
                        Colors.orange,
                        Icons.pending,
                      ),
                    ),
                    Expanded(
                      child: _buildStatItem(
                        'Approved',
                        widget.stats['approved'] ?? 0,
                        Colors.green,
                        Icons.check_circle,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, int count, Color color, IconData icon) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha:0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          8.height,
          Text(
            count.toString(),
            style: AppTextStyle.mediumNormalText.copyWith(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          4.height,
          Text(
            label,
            style: AppTextStyle.mediumNormalText.copyWith(
              fontSize: 12,
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}