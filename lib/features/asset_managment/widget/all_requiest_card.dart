import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../utils/extension/sized_box_extension.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';
import '../controller/assets_requiest_controller.dart';
import '../model/get_all_requiest_model.dart' as allreq;
import '../model/asset_request_response.dart' as assetResp;
import 'assets_alloketed.dart';

class GetAllAssetCard extends StatelessWidget {
  final GetAllocatedAsset asset;
  final allreq.Request? fullRequest;
  final assetResp.Request? assetRequestResponse;

  const GetAllAssetCard({
    super.key,
    required this.asset,
    this.fullRequest,
    this.assetRequestResponse,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 0, vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      elevation: 4,
      shadowColor: Colors.black26,
      color: AppColors.bottomBarBackColor,
      child: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
               crossAxisAlignment: CrossAxisAlignment.start, 
              children: [
                Expanded(
                  child: Text(
                    asset.assetType,
                    style: AppTextStyle.largeNormalText.copyWith(
                      color: AppColors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                _buildStatusRow(asset.status),
              ],
            ),
6.height,
            _buildInfoRow(asset.memberName, "Member"),

            if (asset.quantity != null) ...[
              4.height,
              _buildInfoRow(asset.quantity.toString(), "Quantity"),
            ],

              4.height,

            _buildPriorityRow(asset.priority, "Priority"),

            if (_getRequestType() != null && _getRequestType()!.isNotEmpty) ...[
              4.height,
              _buildInfoRow(_getRequestType()!, "Request Type"),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String value, String title) {
    return Row(
      children: [
        Text(
          "$title: ",
          style: AppTextStyle.largeNormalText.copyWith(
            color: AppColors.white,
            fontWeight: FontWeight.w500,
            fontSize: 15,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: AppTextStyle.largeNormalText.copyWith(
              color: AppColors.textGreyColor,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatusRow(
    String status,
  ) {
    Color bgColor;

    switch (status.toLowerCase()) {
      case 'pending':
        bgColor = const Color(0xfffacc15);
        break;
      case 'allocated':
        bgColor = const Color(0xff60a5fa);
        break;
      case 'approved':
        bgColor = const Color(0xff4ade80);
        break;
      case 'rejected':
        bgColor = const Color(0xffef4444);
        break;
      case 'replaced':
        bgColor = const Color(0xff22d3ee);
        break;
      case 'in_progress' || 'in progress':
        bgColor = const Color(0xffc084fc);
        break;
      case 'replaced':
        bgColor = const Color(0xff22d3ee);
        break;
      case 'returned':
        bgColor = const Color(0xff818cf8);
        break;
      case 'pending approval' || 'pending_approval':
        bgColor = const Color(0xfffacc15);
        break;
      case 'disallocated':
        bgColor = const Color(0xfffb923c);
        break;
      case 'resolved':
        bgColor = const Color(0xff22c55e);
        break;
      case 'repaired':
        bgColor = const Color(0xff2dd4bf);
        break;

      default:
        bgColor = AppColors.lightGrey;
    }

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: bgColor.withValues(alpha:0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: bgColor,
              width: 1,
            ),
          ),
          child: Text(
            status.toUpperCase(),
            style: AppTextStyle.largeNormalText.copyWith(
              color: bgColor,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPriorityRow(String priority, String title) {
    Color priorityColor;

    switch (priority.toLowerCase()) {
      case 'high':
        priorityColor = Colors.red.shade600;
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
      children: [
        Text(
          "$title: ",
          style: AppTextStyle.largeNormalText.copyWith(
            color: AppColors.white,
            fontWeight: FontWeight.w500,
            fontSize: 15,
          ),
        ),
        Expanded(
          child: Text(
            Get.find<AssetsController>().capFirst(priority),
            style: AppTextStyle.largeNormalText.copyWith(
              color: priorityColor,
              fontSize: 13,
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
          color: _getStatusColor(status),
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

  String? _getRequestType() {
    // Prioritize the pre-computed string from GetAllocatedAsset
    if (asset.requestType != null && asset.requestType!.isNotEmpty) {
      return Get.find<AssetsController>().capFirst(asset.requestType!);
    }

    if (assetRequestResponse != null) {
      return Get.find<AssetsController>().capFirst(assetResp.requestTypeValues.reverse[assetRequestResponse!.requestType] ?? '');
    }
    
    if (fullRequest != null) {
      return Get.find<AssetsController>().capFirst(allreq.requestTypeValues.reverse[fullRequest!.requestType] ?? '');
    }
    
    return null;
  }

}
