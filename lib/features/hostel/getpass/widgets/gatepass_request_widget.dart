import 'package:flutter/material.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/themes/app_text_style.dart';

class GatepassRequestContainerWidget extends StatelessWidget {
  final String firstname;
  final String lastname;
  final String reason;
  final String status;
  final String startDate;
  final String returnDate;
  final String? returnedDate;
  final int fineAmount;
  final bool showApprovalButtons;
  final bool isApproved;
  final bool isRejected;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  const GatepassRequestContainerWidget({
    super.key,
    required this.firstname,
    required this.lastname,
    required this.reason,
    required this.status,
    required this.startDate,
    required this.returnDate,
    this.returnedDate,
    required this.fineAmount,
    required this.showApprovalButtons,
    required this.isApproved,
    required this.isRejected,
    required this.onApprove,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bottomBarBackColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with name and status
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  '$firstname $lastname',
                  style: AppTextStyle.mediumHeader.copyWith(
                    fontSize: 16,
                    color: AppColors.lightGrey,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: _getStatusColor(),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status.toUpperCase(),
                  style: AppTextStyle.mediumNormalText.copyWith(
                    fontSize: 12,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          12.height,
          
          // Reason with expandable functionality
          _buildExpandableReasonRow(context),
          8.height,
          
          // Dates
          _buildInfoRow('Start Date:', startDate),
          8.height,
          _buildInfoRow('Return Date:', returnDate),
          
          // Returned date (if available)
          if (returnedDate != null) ...[
            8.height,
            _buildInfoRow('Returned Date:', returnedDate!, 
                color: isApproved ? AppColors.parentBgColor : Colors.red),
          ],
          
          // Fine amount (if any)
          if (fineAmount > 0) ...[
            8.height,
            _buildInfoRow('Fine Amount:', '₹$fineAmount',
                color: Colors.red),
          ],
          
          // Approval buttons
          if (showApprovalButtons) ...[
            16.height,
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: onApprove,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.parentBgColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: Text(
                      'Approve',
                      style: AppTextStyle.mediumNormalText.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                12.width,
                Expanded(
                  child: ElevatedButton(
                    onPressed: onReject,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: Text(
                      'Reject',
                      style: AppTextStyle.mediumNormalText.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildExpandableReasonRow(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 100,
          child: Text(
            'Reason:',
            style: AppTextStyle.mediumNormalText.copyWith(
              fontSize: 14,
              color: AppColors.greyTextColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(
          child: GestureDetector(
            onTap: () => _showReasonDialog(context),
            child: Text(
              reason,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 14,
                color: AppColors.white,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _showReasonDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: AppColors.bottomBarBackColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Container(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.9,
              maxHeight: MediaQuery.of(context).size.height * 0.7,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Dialog Header
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.parentBgColor.withOpacity(0.1),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(16),
                      topRight: Radius.circular(16),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Gatepass Reason',
                              style: AppTextStyle.mediumHeader.copyWith(
                                fontSize: 18,
                                color: AppColors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            4.height,
                            Text(
                              '$firstname $lastname',
                              style: AppTextStyle.mediumNormalText.copyWith(
                                fontSize: 14,
                                color: AppColors.lightGrey,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(
                          Icons.close,
                          color: AppColors.white,
                          size: 24,
                        ),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                ),
                
                // Dialog Content
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.backgroundColor.withOpacity(0.3),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppColors.parentBgColor.withOpacity(0.3),
                              width: 1,
                            ),
                          ),
                          child: Text(
                            reason,
                            style: AppTextStyle.mediumNormalText.copyWith(
                              fontSize: 16,
                              color: AppColors.white,
                              fontWeight: FontWeight.w400,
                              height: 1.5,
                            ),
                          ),
                        ),
                        16.height,
                        
                        // Additional info section
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.parentBgColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Request Details',
                                style: AppTextStyle.mediumHeader.copyWith(
                                  fontSize: 16,
                                  color: AppColors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              12.height,
                              _buildDialogInfoRow('Start Date:', startDate),
                              8.height,
                              _buildDialogInfoRow('Return Date:', returnDate),
                              8.height,
                              _buildDialogInfoRow('Status:', status),
                              if (returnedDate != null) ...[
                                8.height,
                                _buildDialogInfoRow('Returned Date:', returnedDate!),
                              ],
                              if (fineAmount > 0) ...[
                                8.height,
                                _buildDialogInfoRow('Fine Amount:', '₹$fineAmount'),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                
                // Dialog Footer
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.parentBgColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: Text(
                      'Close',
                      style: AppTextStyle.mediumNormalText.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDialogInfoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 100,
          child: Text(
            label,
            style: AppTextStyle.mediumNormalText.copyWith(
              fontSize: 14,
              color: AppColors.greyTextColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: AppTextStyle.mediumNormalText.copyWith(
              fontSize: 14,
              color: AppColors.white,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value, {Color? color}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 100,
          child: Text(
            label,
            style: AppTextStyle.mediumNormalText.copyWith(
              fontSize: 14,
              color: AppColors.greyTextColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: AppTextStyle.mediumNormalText.copyWith(
              fontSize: 14,
              color: color ?? AppColors.white,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
      ],
    );
  }

  Color _getStatusColor() {
    switch (status.toLowerCase()) {
      case 'approved':
        return AppColors.parentBgColor;
      case 'rejected':
        return Colors.red;
      case 'pending':
        return AppColors.orange;
      default:
        return AppColors.greyTextColor;
    }
  }
}