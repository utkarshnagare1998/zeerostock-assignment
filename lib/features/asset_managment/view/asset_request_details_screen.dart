import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/date_conversion.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/extension/sized_box_extension.dart';

import '../../../utils/constants/local_storage_key_strings.dart';

class AssetRequestDetailsScreen extends StatelessWidget {
  final Map<String, dynamic> data;

  const AssetRequestDetailsScreen({
    super.key,
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: _buildRequestDetailsTab(),
    );
  }

  Widget _buildRequestDetailsTab() {
      final String assetCategory = data['assetName'] ?? 'Unknown';
  final String? categorySubType = data['categorySubType'];
    final String assetName = categorySubType != null && categorySubType.isNotEmpty
      ? '$assetCategory - $categorySubType'
      : assetCategory;
    final String status = data['status'] ?? 'Unknown';
    final String priority = data['priority'] ?? 'Unknown';
    final String requestType = data['requestType'] ?? 'Unknown';
    final String description = data['description'] ?? '--';
    final String? requestedFor = data['requestedFor'];
    final String? requestedForEmail = data['requestedForEmail'];
    final String? requestedForPhone = data['requestedForPhone'];
    final String requestedBy = data['requestedBy'] ?? '';
    final String email = data['email'] ?? '';
    final String phone = data['phone'] ?? '';
    final int quantity = data['quantity'] ?? 0;
    final DateTime? createdAt = data['createdAt'];
    final DateTime? updatedAt = data['updatedAt'];
    final DateTime? assignedAt = data['assignedAt'];
    final List<dynamic>? allocatedItems = data['allocatedItems'];

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 5, 12, 12),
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
                  'Asset Request Details',
                  style: AppTextStyle.mediumNormalText.copyWith(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.white,
                  ),
                ),
              ],
            ),
         const   Divider(),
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
        
            if (requestedFor != null && requestedFor.isNotEmpty)
              Column(
                children: [
                  _buildSectionCard(
                    title: 'Requested By',
                    children: [
                      _buildDetailRow('Name', requestedFor),
                      if (requestedForEmail != null && requestedForEmail.isNotEmpty)
                        _buildDetailRow('Email', requestedForEmail),
                      if (requestedForPhone != null && requestedForPhone.isNotEmpty)
                        _buildDetailRow('Phone', requestedForPhone),
                    ],
                  ),
                  20.height,
                ],
              ),
        
            if (requestedBy.isNotEmpty || email.isNotEmpty || phone.isNotEmpty)
              _buildSectionCard(
                title: 'Requested by',
                children: [
                  if (requestedBy.isNotEmpty)
                    _buildDetailRow('Name', requestedBy),
                  if (email.isNotEmpty) _buildDetailRow('Email', email),
                  if (phone.isNotEmpty) _buildDetailRow('Phone', phone),
                ],
              ),
            20.height,
        
            _buildSectionCard(
              title: 'Asset Information',
              children: [
                _buildDetailRow('Asset Category', assetName),
                _buildDetailRow('Priority', _formatPriority(priority)),
                _buildDetailRow('Request Type', _formatRequestType(requestType)),
               _buildDetailRow('Quantity', quantity > 0 ? quantity.toString() : '-'),
               
              ],
            ),
            20.height,
        
            _buildSectionCard(
              title: 'Date Information',
              children: [
                
                if (createdAt != null)
                  _buildDetailRow('Request Date', _formatDate(createdAt)),
                if (updatedAt != null)
                  _buildDetailRow('Last Updated', _formatDate(updatedAt)),
               
              ],
            ),
            20.height,
        
            if (data['estimatedUnitCost'] != null ||
                data['totalEstimatedCost'] != null)
              Column(
                children: [
                  _buildSectionCard(
                    title: 'Cost Information',
                    children: [
                      if (data['estimatedUnitCost'] != null)
                        _buildDetailRow('Estimated Unit Cost',
                            '₹${data['estimatedUnitCost']}'),
                      if (data['estimatedTotalCost'] != null)
                        _buildDetailRow(
                            'Item Total Cost', '₹${data['estimatedTotalCost']}'),
                      if (data['totalEstimatedCost'] != null)
                        _buildDetailRow('Total Estimated Cost',
                            '₹${data['totalEstimatedCost']}'),
                    ],
                  ),
                  20.height,
                ],
              ),
        
            if (description.isNotEmpty && description != '--')
              Column(
                children: [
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
                          description,
                          style: AppTextStyle.mediumNormalText.copyWith(
                            fontSize: 14,
                            color: AppColors.white,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                  20.height,
                ],
              ),
        
         
        
            if (allocatedItems != null && allocatedItems.isNotEmpty) ...[
              _buildAllocatedItemsSection(allocatedItems),
              20.height,
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildAllocatedItemsSection(List<dynamic> allocatedItems) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardBackgroundColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha:0.3),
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
            'Allocated Items (${allocatedItems.length})',
            style: AppTextStyle.mediumNormalText.copyWith(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.white,
            ),
          ),
          const Divider(color: AppColors.textGreyColor, height: 20),

          ...allocatedItems.map((item) {
            final Map<String, dynamic> itemMap = item as Map<String, dynamic>;
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.backgroundColor,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppColors.textGreyColor.withValues(alpha:0.3),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '${itemMap['assetCategory'] ?? 'Unknown'}${itemMap['assetSubtype'] != null && itemMap['assetSubtype'].toString().trim().isNotEmpty ? " - ${itemMap['assetSubtype']}" : ""}',
                          style: AppTextStyle.mediumNormalText.copyWith(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.white,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: _getStatusColor(
                                  itemMap['allocationStatus'] ?? 'unknown')
                              .withValues(alpha:0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          (itemMap['allocationStatus'] ?? 'Unknown')
                              .toUpperCase(),
                          style: AppTextStyle.mediumNormalText.copyWith(
                            fontSize: 11,
                            color: _getStatusColor(
                                itemMap['allocationStatus'] ?? 'unknown'),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Divider(color: AppColors.textGreyColor, height: 16),
                  _buildItemDetailRow(
                      'Serial Number', itemMap['serialNumber'] ?? '-'),
                  _buildItemDetailRow(
                      'Unique ID', itemMap['uniqueIdentifier'] ?? '-'),
                  _buildItemDetailRow('Assigned Date',
                      itemMap['assignedDateFormatted'] ?? '-'),
                
                  _buildItemDetailRow(
                      'Asset Status', itemMap['assetStatus'] ?? '-'),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildItemDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: Text(
              '$label:',
              style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 13,
                color: AppColors.textGreyColor,
              ),
            ),
          ),
          12.width,
          Expanded(
            flex: 6,  
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                value,
                textAlign: TextAlign.right,
                style: AppTextStyle.mediumNormalText.copyWith(
                  fontSize: 13,
                  color: AppColors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.all(14),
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
        mainAxisAlignment:MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 14,
                color: AppColors.textGreyColor,
              ),
            ),
          ),
20.width,
          Expanded(
            flex: 6,
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                value,
                textAlign: TextAlign.right,
                style: AppTextStyle.mediumNormalText.copyWith(
                  fontSize: 14,
                  color: AppColors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return DateTimeConversion.formatBackendDateWithIST(date.toString());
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
        return AppColors.lightGrey;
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

  String _formatPriority(String priority) {
    return priority.substring(0, 1).toUpperCase() +
        priority.substring(1).toLowerCase();
  }

  String _formatRequestType(String type) {
    return type.substring(0, 1).toUpperCase() + type.substring(1).toLowerCase();
  }
}
