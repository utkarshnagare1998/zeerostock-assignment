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
    final requestedBy = request!.requestType.name.toString();
    final priority = request?.priority.name ?? asset.priority ?? 'Medium';
    final status = request?.status.name ?? asset.status ?? 'Pending';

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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                        assetType,
                        style: AppTextStyle.largeNormalText.copyWith(
                          color: AppColors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                ),
                                    _buildStatusBadge(status),

              ],
            ),
             8.height,
            _buildDataRow('Quantity', quantity),
            8.height,
            _buildPriorityRow(priority.toString()),
            8.height,
            _buildDataRow('Request type', requestedBy),
            8.height,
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
        return requestType[0].toUpperCase() +
            requestType.substring(1).toLowerCase();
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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _getStatusColor(status),
          width: 1,
        ),
      ),
      child: Text(
        getFormattedAssetStatus(status),
        style: AppTextStyle.largeNormalText.copyWith(
          color: _getStatusColor(status) ,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

   Color _getStatusColor(String? status) {
    if (status == null) return Colors.grey;

    switch (status.toLowerCase()) {
      case 'pending':
        return Color(0xfffacc15);
      case 'allocated':
        return Color(0xff60a5fa);
      case 'approved':
        return Color(0xff4ade80);
      case 'rejected':
        return Color(0xffef4444);
      case 'replaced':
        return Color(0xff22d3ee);
      case 'in_progress' || 'in progress':
        return Color(0xffc084fc);
      case 'replaced':
        return Color(0xff22d3ee);
      case 'returned':
        return Color(0xff818cf8);
      case 'pending approval' || 'pending_approval':
        return Color(0xfffacc15);
      case 'disallocated':
        return Color(0xfffb923c);
        case 'resolved':
        return Color(0xff22c55e);
        case 'repaired':
        return Color(0xff2dd4bf);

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

}
