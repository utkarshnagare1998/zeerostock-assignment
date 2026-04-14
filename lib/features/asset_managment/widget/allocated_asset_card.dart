import 'package:flutter/material.dart';
import '../../../utils/themes/app_text_style.dart';
import './assets_alloketed.dart';
import '../../../utils/constants/app_colors.dart';
import '../model/assets_approved_requiest_model.dart' as approved;
import '../../../utils/extension/sized_box_extension.dart';

import 'package:get/get.dart';
import '../controller/assets_requiest_controller.dart';

class AllocatedAssetCard extends StatelessWidget {
  final AllocatedAsset asset;
  final VoidCallback? onAllocate;
  final approved.Request? fullRequest;
  final VoidCallback? onTap;

  const AllocatedAssetCard({
    super.key,
    required this.asset,
    this.onAllocate,
    this.fullRequest,
     this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Widget cardWidget = Card(
      margin: const EdgeInsets.symmetric(horizontal: 0, vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      elevation: 3,
      shadowColor: Colors.black12,
      color:AppColors.bottomBarBackColor,
      child: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header with Asset Name + Allocate button
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    asset.assetType,
                    style: AppTextStyle.largeHeader.copyWith(
                      color: AppColors.white,
                      fontSize: 19,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              // Allocate Button 

                // ElevatedButton(
                //   onPressed: onAllocate,
                //   style: ElevatedButton.styleFrom(
                //     backgroundColor: Colors.green,
                //     padding:
                //         const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                //     minimumSize: Size.zero,
                //     tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                //     shape: RoundedRectangleBorder(
                //         borderRadius: BorderRadius.circular(8)),
                //   ),
                //   child: Text("Allocate", style: AppTextStyle.largeNormalText.copyWith(fontSize: 12,color: AppColors.whiteColor)),
                // ),


                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 150),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                    decoration: BoxDecoration(
                      color: _getStatusBorderColor(asset.status).withValues(alpha:0.1),
                      border: Border.all(color: _getStatusBorderColor(asset.status)),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Text(
                      _formatStatusLabel(asset.status).toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      softWrap: false,
                      style: AppTextStyle.mediumNormalText.copyWith(
                        fontSize: 12,
                        color: _getStatusTextColor(asset.status),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
6.height,
            // Member Name
            _buildInfoRow( "Member", asset.memberName),
          
            // Quantity
            if (asset.quantity != null)
              _buildInfoRow( "Quantity", asset.quantity.toString()),

            // Status with badge color
            //_buildStatusRow(asset.status, ),

            // Priority with colored text
            _buildPriorityRow(asset.priority),
            
            // Request Type
            if (asset.requestType != null && asset.requestType!.isNotEmpty)
              _buildInfoRow( "Request Type", Get.find<AssetsController>().capFirst(asset.requestType!)),
          ],
        ),
      ),
    );
    
    if (onTap != null) {
      return InkWell(
        onTap: onTap,
        child: cardWidget,
      );
    }
    
    return cardWidget;
  }

  Widget _buildInfoRow( String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Text(
            "$title: ",
            style:  AppTextStyle.largeNormalText.copyWith(
              color: AppColors.white,
              fontWeight: FontWeight.w500,
              fontSize: 15,
            ),
          ),
          Text(
            value,
            style:  AppTextStyle.largeNormalText.copyWith(
              fontSize: 13,
              color: AppColors.textGreyColor,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildStatusRow(String status) {
    Color bgColor;
    Color textColor;

    switch (status.toLowerCase()) {
      case 'approved':
        bgColor = Colors.green.shade100;
        textColor = AppColors.greenColor;
        break;
      case 'pending':
        bgColor = Colors.orange.shade100;
        textColor = Colors.orange.shade800;
        break;
      case 'rejected':
        bgColor = Colors.red.shade100;
        textColor = Colors.red.shade800;
        break;
      default:
        bgColor = Colors.grey.shade200;
        textColor = Colors.black87;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
           Text(
            "Status: ",
            style:  AppTextStyle.largeNormalText.copyWith(
              color: AppColors.white,
              fontWeight: FontWeight.w500,
              fontSize: 15,
            ),
          ),
          Text(
            Get.find<AssetsController>().capFirst(status),
            style:  AppTextStyle.largeNormalText.copyWith(
              fontSize: 14,
              color: textColor,
              fontWeight: FontWeight.bold
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriorityRow(String priority) {
    Color textColor;
    switch (priority.toLowerCase()) {
      case 'high':
        textColor = Colors.red;
        break;
      case 'medium':
        textColor = Colors.blue;
        break;
      case 'low':
        textColor = Colors.yellow;

        break;
         case 'urgent':
        textColor = AppColors.orange;
        
        break;
      default:
        textColor = Colors.black87;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
           Text(
            "Priority: ",
            style:  AppTextStyle.largeNormalText.copyWith(
              color: AppColors.white,
              fontWeight: FontWeight.w500,
              fontSize: 15,
            ),
          ),
          Text(
            Get.find<AssetsController>().capFirst(priority),
            style:  AppTextStyle.largeNormalText.copyWith(fontSize: 13, color: textColor,fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }


  Color _getStatusBorderColor(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Color _getStatusTextColor(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _formatStatusLabel(String status) {
    final clean = status.trim().toLowerCase();
    switch (clean) {
      case "pending_approval":
      case "pending approval":
        return "Pending Approval";
      case "in_progress":
      case "in progress":
        return "In Progress";
      default:
        return clean
            .split('_')
            .map((word) => word.isEmpty
                ? word
                : word[0].toUpperCase() + word.substring(1))
            .join(' ');
    }
  }
}
