import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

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
    final String assetName = data['assetName'] ?? 'Unknown';
    final String status = data['status'] ?? 'Unknown';
    final String priority = data['priority'] ?? 'Unknown';
    final String requestType = data['requestType'] ?? 'Unknown';
    final String description = data['description'] ?? '--';
    final String requestedBy = data['requestedBy'] ?? '';
    final String email = data['email'] ?? '';
    final String phone = data['phone'] ?? '';
    final int quantity = data['quantity'] ?? 0;
    final DateTime? createdAt = data['createdAt'];
    final DateTime? updatedAt = data['updatedAt'];
    final DateTime? assignedAt = data['assignedAt'];
    final List<dynamic>? allocatedItems = data['allocatedItems'];

    return Column(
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
        Divider(),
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
                text: _formatStatus(status),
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
          title: 'Request Information',
          children: [
            _buildDetailRow('Asset Category', assetName),
            _buildDetailRow('Priority', _formatPriority(priority)),
            _buildDetailRow('Request Type', _formatRequestType(requestType)),
            if (quantity > 0)
              _buildDetailRow('Quantity', quantity.toString()),
            if (data['requestId'] != null)
              _buildDetailRow('Request ID', data['requestId']),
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
            if (assignedAt != null)
              _buildDetailRow('Assigned Date', _formatDate(assignedAt)),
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
                        color: AppColors.textGreyColor.withOpacity(0.3),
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
    
        if (data['resolutionNotes'] != null &&
            data['resolutionNotes'] != '--' &&
            data['resolutionNotes'] != 'N/A')
          Column(
            children: [
              _buildSectionCard(
                title: 'Resolution Notes',
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.backgroundColor,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: AppColors.textGreyColor.withOpacity(0.3),
                      ),
                    ),
                    child: Text(
                      data['resolutionNotes'],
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
    );
  }

  Widget _buildAllocatedItemsSection(List<dynamic> allocatedItems) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackgroundColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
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
                  color: AppColors.textGreyColor.withOpacity(0.3),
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
                          itemMap['assetCategory'] ?? 'Unknown',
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
                              .withOpacity(0.2),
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
                      'Serial Number', itemMap['serialNumber'] ?? 'N/A'),
                  _buildItemDetailRow(
                      'Unique ID', itemMap['uniqueIdentifier'] ?? 'N/A'),
                  _buildItemDetailRow('Assigned Date',
                      itemMap['assignedDateFormatted'] ?? 'N/A'),
                  if (itemMap['returnDate'] != null)
                    _buildItemDetailRow(
                        'Return Date', itemMap['returnDateFormatted'] ?? 'N/A'),
                  _buildItemDetailRow(
                      'Asset Status', itemMap['assetStatus'] ?? 'N/A'),
                ],
              ),
            );
          }).toList(),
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
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 13,
                color: AppColors.textGreyColor,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 13,
                color: AppColors.white,
                fontWeight: FontWeight.w500,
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
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackgroundColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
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
    return DateFormat('dd MMM yyyy, hh:mm a').format(date);
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'allocated':
      case 'approved':
      case 'assigned':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'rejected':
        return Colors.red;
      case 'in_progress':
        return Colors.blue;
      default:
        return Colors.grey;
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
