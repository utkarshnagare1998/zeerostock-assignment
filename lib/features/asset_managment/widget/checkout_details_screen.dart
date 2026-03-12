import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../../utils/constants/local_storage_key_strings.dart';

class CheckoutDetailsScreen extends StatelessWidget {
  final String assetName;
  final String assetCategory;
  final String status;
  final String employeeName;
  final String email;
  final String phone;
  final String serialNumber;
  final String uniqueIdentifier;
  final String assetCode;
  final DateTime createdDate;
  final DateTime validFrom;
  final DateTime? validTill;
  final String? description;

  const CheckoutDetailsScreen({
    super.key,
    required this.assetName,
    required this.assetCategory,
    required this.status,
    required this.employeeName,
    required this.email,
    required this.phone,
    required this.serialNumber,
    required this.uniqueIdentifier,
    required this.assetCode,
    required this.createdDate,
    required this.validFrom,
    this.validTill,
    this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: _buildRequestDetailsTab(),
    );
  }

  Widget _buildRequestDetailsTab() {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                InkWell(
                    onTap: () =>
                        LocalStorageKeyStrings.appNavKey.currentContext?.pop(),
                    child: const Icon(
                      Icons.arrow_back_outlined,
                      color: AppColors.white,
                      size: 18,
                    )),
                5.width,
                Text(
                  'Asset Checkout Details',
                  style: AppTextStyle.mediumNormalText.copyWith(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.white,
                  ),
                ),
              ],
            ),
        const    Divider(),
            20.height,
        
            RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: 'Status: ',
                    style: AppTextStyle.mediumNormalText.copyWith(
                      color: AppColors.textGreyColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  TextSpan(
                    text: getFormattedAssetStatus(status),
                    style: AppTextStyle.mediumNormalText.copyWith(
                      color: _getStatusColor(status),
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
        
            25.height,
        
            _buildSectionCard(
              title: 'Employee Details',
              children: [
                _buildDetailRow('Employee Name', employeeName),
                _buildDetailRow('Email', email),
                _buildDetailRow('Phone', phone),
              ],
            ),
            20.height,
        
            _buildSectionCard(
              title: 'Asset Details',
              children: [
                _buildDetailRow('Asset Name', assetName),
                _buildDetailRow('Asset Category', assetCategory),
                _buildDetailRow('Serial Number', serialNumber),
                _buildDetailRow('Unique Identifier', uniqueIdentifier),
                _buildDetailRow('Asset Code', assetCode),
              ],
            ),
            20.height,
        
            _buildSectionCard(
              title: 'Date Details',
              children: [
                _buildDetailRow('Created Date', _formatDate(createdDate)),
                _buildDetailRow('Valid From', _formatDate(validFrom)),
                _buildDetailRow(
                  'Valid Till',
                  validTill != null ? _formatDate(validTill!) : '--',
                ),
              ],
            ),
            20.height,
        
            if (description != null && description!.trim().isNotEmpty)
              _buildSectionCard(
                title: 'Description',
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.backgroundColor,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: AppColors.textGreyColor.withValues(alpha:0.3),
                      ),
                    ),
                    child: Text(
                      description!,
                      style: AppTextStyle.mediumNormalText.copyWith(
                        fontSize: 14,
                        color: AppColors.white,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }


  Widget _buildSectionCard({
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackgroundColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha:0.1),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTextStyle.mediumNormalText.copyWith(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.white,
            ),
          ),
          const Divider(color: AppColors.textGreyColor, height: 20),
          ...children,
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 14,
                color: AppColors.textGreyColor,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 14,
                color: AppColors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }

   Color _getStatusColor(String? status) {
    if (status == null) return Colors.grey;

    switch (status.toLowerCase()) {
      case 'pending':
        return const Color(0xfffacc15);
      case 'allocated':
        return const Color(0xff60a5fa);
      case 'approved':
        return const Color(0xff4ade80);
      case 'rejected':
        return const Color(0xffef4444);
      case 'replaced':
        return const Color(0xff22d3ee);
      case 'in_progress' || 'in progress':
        return const Color(0xffc084fc);
      case 'replaced':
        return const Color(0xff22d3ee);
      case 'returned':
        return const Color(0xff818cf8);
      case 'pending approval' || 'pending_approval':
        return const Color(0xfffacc15);
      case 'disallocated':
        return const Color(0xfffb923c);
        case 'resolved':
        return const Color(0xff22c55e);
        case 'repaired':
        return const Color(0xff2dd4bf);

      default:
        return  AppColors.lightGrey;
    }
  }

  String getFormattedAssetStatus(String? status) {
    if (status == null || status.isEmpty) return 'Unknown';

    final cleanStatus = status.trim().toLowerCase();

    final statusValue =
        cleanStatus.contains('.') ? cleanStatus.split('.').last : cleanStatus;

    switch (statusValue) {
      case 'pending':
        return 'Pending';
      case 'in_progress':
      case 'inprogress':
        return 'In Progress';
      case 'allocated':
        return 'Allocated';
      case 'approved':
        return 'Approved';
      case 'rejected':
        return 'Rejected';
      case 'replaced':
        return 'Replaced';
      case 'returned':
        return 'Returned';
      case 'pending_approval':
      case 'pendingapproval': 
        return 'Pending Approval';
      case 'resolved':
        return 'Resolved';
      case 'repaired':
        return 'Repaired';
      case 'disallocated':
        return 'Disallocated';
      default:
        return statusValue
            .split('_')
            .map((word) => word[0].toUpperCase() + word.substring(1))
            .join(' ');
    }
  }


  String _formatStatus(String status) {
    return status.substring(0, 1).toUpperCase() +
        status.substring(1).toLowerCase();
  }
}
