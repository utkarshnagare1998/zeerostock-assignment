import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/extension/sized_box_extension.dart';
import '../../../utils/themes/app_text_style.dart';
import '../controller/new_assets_controller.dart';
import '../model/asset_request_response.dart' as asset_request;
import 'add_new_asset_widget.dart';

class AddNewAssetCard extends StatelessWidget {
  final String assetName;
  final String priority;
  final String status;
  final String? description;
  final String? requestType;
  final asset_request.Request? assetRequest;
  final bool showEditDeleteButtons;

  const AddNewAssetCard({
    super.key,
    required this.assetName,
    required this.status,
    this.description,
    required this.priority,
    this.requestType,
    this.assetRequest,
    this.showEditDeleteButtons = true,
  });

  @override
  Widget build(BuildContext context) {
    final NewAssetsController controller = Get.find<NewAssetsController>();

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4.0),
      decoration: BoxDecoration(
        color: AppColors.cardBackgroundColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha:0.1),
            spreadRadius: 1,
            blurRadius: 2,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  assetName,
                  style: AppTextStyle.mediumNormalText.copyWith(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: AppColors.white,
                  ),
                  softWrap: true,
                  maxLines: 3,
                  overflow: TextOverflow.visible,
                ),
              ),
              8.width,
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: controller
                      .getCheckoutStatusColor(status)
                      .withValues(alpha:0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: controller.getCheckoutStatusColor(status),
                    width: 1,
                  ),
                ),
                child: Text(
                  controller.getFormattedAssetStatus(status),
                  style: AppTextStyle.mediumNormalText.copyWith(
                    color: controller.getCheckoutStatusColor(status),
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
                if (showEditDeleteButtons && status.toLowerCase().contains('pending') && 
                    (status.toLowerCase().contains('approval') || status.toLowerCase() == 'pending')) ...[
                8.width,
                InkWell(
                  onTap: () => _handleEdit(context, controller, assetRequest),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppColors.parentBgColor.withValues(alpha:0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.edit_outlined,
                      size: 20,
                      color: AppColors.parentBgColor,
                    ),
                  ),
                ),
                8.width,
                InkWell(
                    onTap: () => _showDeleteConfirmationDialog(
                      context, 
                      controller, 
                      assetName, 
                      assetRequest?.assetRequestId
                    ),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppColors.redColor.withValues(alpha:0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.delete_outline,
                      size: 20,
                      color: AppColors.redColor,
                    ),
                  ),
                ),
              ],
            ],
          ),
          10.height,
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.topLeft,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Priority :',
                        style: AppTextStyle.mediumNormalText.copyWith(
                          fontSize: 13,
                          fontWeight: FontWeight.w400,
                          color: AppColors.white,
                        ),
                      ),
                      4.height,
                      Text(
                        controller.getPriorityText(priority), // LOW
                        style: AppTextStyle.mediumNormalText.copyWith(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: controller.getCheckPriority(priority),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: Align(
                  alignment: Alignment.topRight,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Request Type :',
                        style: AppTextStyle.mediumNormalText.copyWith(
                          fontSize: 13,
                          fontWeight: FontWeight.w400,
                          color: AppColors.white,
                        ),
                      ),
                      4.height,
                      Text(
                        requestType ?? 'RETIRED',
                        style: AppTextStyle.mediumNormalText.copyWith(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textGreyColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          5.height,
          if (description != null &&
              description!.trim().isNotEmpty &&
              description!.toLowerCase() != 'null' &&
              description != '--') ...[
            const Divider(color: AppColors.textGreyColor),
            Text(
              'Description :',
              style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 15,
                color: AppColors.white,
              ),
            ),
            Text(
              description!,
              maxLines: 4,
              style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 13,
                color: AppColors.textGreyColor,
                overflow: TextOverflow.ellipsis,
              ),
            ),
        ]]),
      ),
    );
  }

  void _handleEdit(BuildContext context, NewAssetsController controller, asset_request.Request? assetRequest) async {
    if (assetRequest != null) {
      await controller.getAssetsNames(1, controller.pageAssetSize, isRefresh: true);

      controller.selectedAssetId = assetRequest.items.isNotEmpty
          ? assetRequest.items.first.assetCategory.assetCategoryId
          : null;
      controller.selectedAssetName = assetRequest.items.isNotEmpty
          ? assetRequest.items.first.assetCategory.name
          : null;

      String priority = assetRequest.priority?.toLowerCase() ?? 'low';
      if (controller.priorityList.contains(priority)) {
        controller.selectedPriority = priority;
      } else {
        controller.selectedPriority = 'low';
      }

      String requestType = assetRequest.requestType.name.toLowerCase();
      if (controller.requestTypeList.contains(requestType)) {
        controller.selectedRequestType = requestType;
      } else {
        controller.selectedRequestType = 'new';
      }

      String? retiredAssetId;
      if (requestType == 'retired') {
        final fullRequest = await controller.getAssetRequestDetails(assetRequest.assetRequestId ?? '');
        if (fullRequest != null && fullRequest.details.isNotEmpty) {
          retiredAssetId = fullRequest.details.first.asset.id;
        } else {
          retiredAssetId = assetRequest.details.isNotEmpty
              ? assetRequest.details.first.asset?.id
              : assetRequest.asset?.id;
        }

        if (controller.selectedAssetId != null) {
          await controller.getAssetCategoryDetails(controller.selectedAssetId!,
              initialId: retiredAssetId);
        }
      }

      controller.descriptionController.text = assetRequest.description ?? '';
      controller.selectedQuantity =
          assetRequest.items.isNotEmpty ? assetRequest.items.first.quantity : 1;
      controller.quantityController.text = (assetRequest.items.isNotEmpty
              ? assetRequest.items.first.quantity
              : 1)
          .toString();

      controller.selectedUserId = assetRequest.user?.id;
      controller.originalRequesterId = assetRequest.requesterId;
      controller.selectedUserName = [
        assetRequest.user?.firstName ?? '',
        assetRequest.user?.lastName ?? ''
      ].where((e) => e.isNotEmpty).join(' ').trim();

      controller.update([controller.listKey]);

      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => AddNewAssetWidget(
            assetRequestId: assetRequest.assetRequestId,
            isEditing: true,
          ),
        ),
      );
    }
  }

  void _showDeleteConfirmationDialog(BuildContext context, NewAssetsController controller, String assetName, String? requestId) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: AppColors.cardBackgroundColor,
          title: Text(
            'Confirm Delete',
            style: AppTextStyle.mediumNormalText.copyWith(color: AppColors.white),
          ),
          content: Text(
            'Are you sure you want to delete the asset request for "$assetName"?',
            style: AppTextStyle.mediumNormalText.copyWith(color: AppColors.textGreyColor),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(
                'Cancel',
                style: AppTextStyle.mediumNormalText.copyWith(color: AppColors.textGreyColor),
              ),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();
                if (requestId != null) {
                  await controller.deleteAssetRequest(requestId);
                }
              },
              child: Text(
                'Delete',
                style: AppTextStyle.mediumNormalText.copyWith(color: AppColors.redColor),
              ),
            ),
          ],
        );
      },
    );
  }
}