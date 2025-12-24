import 'package:flutter/material.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';
import 'asset_request_details_dialog.dart';
import '../model/get_all_requiest_model.dart' as allreq;
import 'assets_alloketed.dart';

class GetAllAssetCard extends StatelessWidget {
  final GetAllocatedAsset asset;
  final allreq.Request? fullRequest;

  const GetAllAssetCard({
    super.key,
    required this.asset,
    this.fullRequest,
  });

  @override
  Widget build(BuildContext context) {
    final request = fullRequest;
    String assetType = asset.assetType;
    if (request != null && request.items.isNotEmpty) {
      final category = request.items.first.assetCategory;
      assetType = _getAssetTypeName(category.name.toString(), category.subType);
    }
    final quantity = request != null && request.items.isNotEmpty
        ? request.items.first.quantity.toString()
        : '-';
    final condition = request != null ? _formatRequestType(request.requestType?.toString() ?? 'New') : 'New';
    final requestedBy = request != null
        ? '${request.user.firstName ?? ''} ${request.user.lastName ?? ''}'.trim()
        : asset.memberName;
    final priority = request?.priority ?? asset.priority ?? 'Medium';
    final status = request?.status ?? asset.status ?? 'Pending';

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      elevation: 4,
      shadowColor: Colors.black26,
      color: AppColors.bottomBarBackColor,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDataRow('Asset Type', assetType, isBold: true),
            const Divider(color: AppColors.textGreyColor, height: 20, thickness: 0.5),
            _buildDataRow('Quantity', quantity),
            8.height,
            _buildPriorityRow(priority.toString()),
            8.height,
            _buildDataRow('Condition', condition),
            8.height,
            _buildDataRow('Requested By', requestedBy),
            8.height,
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Allocation Status:',
                  style: AppTextStyle.largeNormalText.copyWith(
                    color: AppColors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                _buildStatusBadge(status.toString()),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _getAssetTypeName(String name, String? subType) {
    String assetName = name;
    
    if (subType != null && subType.isNotEmpty) {
      assetName = '$assetName - ${subType.toUpperCase()}';
    }
    
    return assetName;
  }

  String _formatRequestType(String requestType) {
    if (requestType.isEmpty) return 'New';
    
    switch (requestType.toLowerCase()) {
      case 'new':
        return 'New';
      case 'issue':
        return 'Issue';
      case 'return':
        return 'Return';
      case 'replacement':
        return 'Replacement';
      case 'repair':
        return 'Repair';
      default:
        return requestType[0].toUpperCase() + requestType.substring(1).toLowerCase();
    }
  }

  Widget _buildDataRow(String label, String value, {bool isBold = false}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 120,
          child: Text(
            '$label:',
            style: AppTextStyle.largeNormalText.copyWith(
              color: AppColors.textGreyColor,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: AppTextStyle.largeNormalText.copyWith(
              color: isBold ? AppColors.white : AppColors.textGreyColor,
              fontSize: isBold ? 16 : 14,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPriorityRow(String priority) {
    final priorityLower = (priority ?? 'medium').toLowerCase();
    
    Color priorityColor;
    switch (priorityLower) {
      case 'high':
        priorityColor = Colors.red;
        break;
      case 'medium':
        priorityColor = Colors.blue.shade600;
        break;
      case 'low':
        priorityColor = AppColors.yellowColor;
        break;
      case 'urgent':
        priorityColor = AppColors.orange;
        break;
      default:
        priorityColor = Colors.grey.shade400;
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 120,
          child: Text(
            'Priority:',
            style: AppTextStyle.largeNormalText.copyWith(
              color: AppColors.textGreyColor,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(
          child: Text(
            priority.toUpperCase(),
            style: AppTextStyle.largeNormalText.copyWith(
              color: priorityColor,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatusBadge(String status) {
    final statusUpper = (status ?? 'PENDING').toUpperCase();
    
    Color bgColor;
    Color textColor;

    switch (statusUpper) {
      case 'ALLOCATED':
        bgColor = AppColors.blue;
        textColor = AppColors.blue;
        break;
      case 'REJECTED':
        bgColor = Colors.red.shade600;
        textColor = Colors.red.shade600;
        break;
      case 'APPROVED':
        bgColor = Colors.green.shade600;
        textColor = Colors.green.shade600;
        break;
      case 'PENDING':
        bgColor = Colors.orange.shade600;
        textColor = Colors.orange.shade600;
        break;
      default:
        bgColor = Colors.grey.shade600;
        textColor = Colors.grey.shade600;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: textColor,
          width: 1,
        ),
      ),
      child: Text(
        statusUpper,
        style: AppTextStyle.largeNormalText.copyWith(
          color: textColor,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}