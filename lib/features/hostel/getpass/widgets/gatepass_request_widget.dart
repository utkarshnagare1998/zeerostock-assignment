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
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _getStatusColor().withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _getStatusColor(), width: 1),
                ),
                child: Text(
                  status.toUpperCase(),
                  style: AppTextStyle.mediumNormalText.copyWith(
                    fontSize: 12,
                    color: _getStatusColor(),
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
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton(
                  onPressed:onReject,
                  
                  
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    side: const BorderSide(color: AppColors.redColor, width: 1),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  child:  Text("Reject", style:  AppTextStyle.largeHeader.copyWith(fontSize: 12,color: AppColors.redColor)),
                ),
                13.width,
                ElevatedButton(
                  onPressed: onApprove,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  child:Text("Approve", style:  AppTextStyle.largeHeader.copyWith(fontSize: 12,color: AppColors.white)),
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
      barrierDismissible: true,
      barrierColor: Colors.black.withOpacity(0.6),
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
          child: Container(
            constraints: BoxConstraints(
              maxWidth: 500,
              maxHeight: MediaQuery.of(context).size.height * 0.75,
            ),
            decoration: BoxDecoration(
              color: AppColors.cardBackgroundColor,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 30,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.parentBgColor.withOpacity(0.15),
                        AppColors.parentBgColor.withOpacity(0.05),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(24),
                      topRight: Radius.circular(24),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.parentBgColor.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.description_outlined,
                          color: AppColors.parentBgColor,
                          size: 24,
                        ),
                      ),
                      16.width,
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Gatepass Reason',
                              style: AppTextStyle.mediumHeader.copyWith(
                                fontSize: 20,
                                color: AppColors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            4.height,
                            Text(
                              '$firstname $lastname',
                              style: AppTextStyle.mediumNormalText.copyWith(
                                fontSize: 14,
                                color: AppColors.white.withOpacity(0.7),
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.close_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                ),
                
                Flexible(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'REASON',
                          style: AppTextStyle.mediumNormalText.copyWith(
                            fontSize: 12,
                            color: AppColors.parentBgColor,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.2,
                          ),
                        ),
                        12.height,
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: AppColors.backgroundColor.withOpacity(0.5),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: AppColors.parentBgColor.withOpacity(0.2),
                              width: 1,
                            ),
                          ),
                          child: Text(
                            reason.isNotEmpty ? reason : 'No reason provided',
                            style: AppTextStyle.mediumNormalText.copyWith(
                              fontSize: 15,
                              color: AppColors.white,
                              fontWeight: FontWeight.w400,
                              height: 1.6,
                            ),
                          ),
                        ),
                        24.height,
                        
                        Text(
                          'REQUEST DETAILS',
                          style: AppTextStyle.mediumNormalText.copyWith(
                            fontSize: 12,
                            color: AppColors.parentBgColor,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.2,
                          ),
                        ),
                        12.height,
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: AppColors.backgroundColor.withOpacity(0.3),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            children: [
                              _buildDetailRow(
                                icon: Icons.calendar_today_rounded,
                                label: 'Start Date',
                                value: startDate,
                              ),
                              16.height,
                              _buildDetailRow(
                                icon: Icons.event_rounded,
                                label: 'Return Date',
                                value: returnDate,
                              ),
                              16.height,
                              _buildDetailRow(
                                icon: Icons.info_outline_rounded,
                                label: 'Status',
                                value: status,
                                valueColor: _getStatusColor(),
                              ),
                              if (returnedDate != null) ...[
                                16.height,
                                _buildDetailRow(
                                  icon: Icons.check_circle_outline_rounded,
                                  label: 'Returned Date',
                                  value: returnedDate!,
                                  valueColor: isApproved ? AppColors.parentBgColor : Colors.red,
                                ),
                              ],
                              if (fineAmount > 0) ...[
                                16.height,
                                _buildDetailRow(
                                  icon: Icons.payment_rounded,
                                  label: 'Fine Amount',
                                  value: '₹$fineAmount',
                                  valueColor: Colors.red,
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColors.backgroundColor.withOpacity(0.3),
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(24),
                      bottomRight: Radius.circular(24),
                    ),
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppColors.parentBgColor,
                          AppColors.parentBgColor.withOpacity(0.8),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.parentBgColor.withOpacity(0.4),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.check_circle_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                          8.width,
                          Text(
                            'Got it',
                            style: AppTextStyle.mediumNormalText.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ],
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

  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
    Color? valueColor,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.parentBgColor.withOpacity(0.15),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            color: AppColors.parentBgColor,
            size: 18,
          ),
        ),
        12.width,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTextStyle.mediumNormalText.copyWith(
                  fontSize: 12,
                  color: AppColors.greyTextColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
              4.height,
              Text(
                value,
                style: AppTextStyle.mediumNormalText.copyWith(
                  fontSize: 15,
                  color: valueColor ?? AppColors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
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