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
    return InkWell(
        onTap: () {
          if (fullRequest != null) {
            AssetRequestDetailsDialog.showForAll(context, fullRequest!);
          } else {
            AssetRequestDetailsDialog.showForAll(
              context,
              allreq.Request(
                status: asset.status,
                priority: asset.priority,
                user: allreq.User(firstName: asset.memberName, lastName: '', id: '', email: '', phone: ''),
                requestType: '-',
                description: '-',
                assetRequestId: '',
                clientId: '',
                userId: '',
                resolutionNotes: null,
                totalEstimatedCost: null,
                requesterId: '',
                createdBy: '',
                updatedBy: '',
                createdAt:DateTime.now(),
                updatedAt: DateTime.now(),
                items: [],
                asset: null,
                allocatedCount: 1,
              ),
            );
          }
        },
        child: Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 4,
          shadowColor: Colors.black26,
          color: AppColors.bottomBarBackColor,
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Asset Name
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        asset.assetType,
                        style: AppTextStyle.largeNormalText.copyWith(
                          color: AppColors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    _buildStatusRow(asset.status),
                  ],
                ),
                10.height,
                // Member Name
                _buildInfoRow(Icons.person, asset.memberName, "Member"),

                const SizedBox(height: 4),

                // Priority
                _buildPriorityRow(asset.priority, "Priority"),
              ],
            ),
          ),
        ));
  }

  Widget _buildInfoRow(IconData icon, String value, String title) {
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

    switch (status.toUpperCase()) {
      case 'ALLOCATED':
        bgColor = AppColors.blue;
        break;
      case 'REJECTED':
        bgColor = Colors.red.shade600;
        break;
      default:
        bgColor = Colors.grey.shade600;
    }

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: bgColor.withOpacity(0.1),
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
            priority.toUpperCase(),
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
}
