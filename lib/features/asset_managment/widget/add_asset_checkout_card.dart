import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/features/asset_managment/controller/asset_checkout_controller.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import '../../../utils/themes/app_text_style.dart';
import '../controller/new_assets_controller.dart';
import '../model/get_all_checkout_requests.dart' as checkout_request;
import '../view/add_checkout_screen.dart';

class AddAssetCheckoutCard extends StatelessWidget {
  final String assetName;
  final String? uniqueIdentifier;
  final String status;
  final String? description;
  final DateTime? validTill;
  final DateTime validFrom;
  final String? userName;
  final checkout_request.Datum? checkoutRequest;
  final bool showEditDeleteButtons;

  const AddAssetCheckoutCard({
    super.key,
    required this.assetName,
    required this.status,
    this.description,
    this.uniqueIdentifier,
    this.validTill,
    required this.validFrom,
    this.userName,
    this.checkoutRequest,
    this.showEditDeleteButtons = true,
  });

  @override
  Widget build(BuildContext context) {
    final AssetCheckoutController controller =
        Get.find<AssetCheckoutController>();

    final displayUserName = userName ?? '--';

    return GetBuilder<AssetCheckoutController>(
      id: controller.assetCheckoutKey,
      builder: (controller) {
        final bool isUserNameExpanded =
            controller.expandedUserNameCardId == checkoutRequest?.id &&
                checkoutRequest?.id != null;

        return Container(
          margin: const EdgeInsets.symmetric(vertical: 4.0),
          decoration: BoxDecoration(
            color: AppColors.cardBackgroundColor,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.1),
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
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    8.width,
                    Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                    color: controller.getStatusColor(status).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: controller.getStatusColor(status),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        controller.getFormattedAssetStatus(status),
                        style: AppTextStyle.mediumNormalText.copyWith(
                          color: controller.getStatusColor(status),
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ),
                if (showEditDeleteButtons && status.toLowerCase().contains('pending') && 
                    (status.toLowerCase().contains('approval') || status.toLowerCase() == 'pending')) ...[
                      8.width,
                      InkWell(
                    onTap: () => _handleEdit(context, controller, checkoutRequest),
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: AppColors.parentBgColor.withOpacity(0.1),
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
                      checkoutRequest?.id
                    ),
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: AppColors.redColor.withOpacity(0.1),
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
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildInfoColumn('Unique Identifier',
                              uniqueIdentifier ?? '--'),
                          10.height,
                          _buildInfoColumn(
                              'Valid From', controller.formatDate(validFrom)),
                        ],
                      ),
                    ),
                    16.width,
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'User Name:',
                                  style: AppTextStyle.mediumNormalText.copyWith(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w400,
                                    color: AppColors.white,
                                  ),
                                ),
                                InkWell(
                                  onTap: (checkoutRequest?.id != null)
                                      ? () => controller.userName(checkoutRequest!.id)
                                      : null,
                                  child: Text(
                                    displayUserName,
                                    maxLines: isUserNameExpanded ? null : 1,
                                    overflow: isUserNameExpanded
                                        ? TextOverflow.visible
                                        : TextOverflow.ellipsis,
                                    style: AppTextStyle.mediumNormalText.copyWith(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w400,
                                      color: AppColors.textGreyColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            10.height,
                            _buildInfoColumn(
                              'Valid Till',
                              validTill != null
                                  ? controller.formatDate(validTill!)
                                  : '--',
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ));
      },
    );
  }

  Widget _buildInfoColumn(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$label:',
          style: AppTextStyle.mediumNormalText.copyWith(
            fontSize: 13,
            fontWeight: FontWeight.w400,
            color: AppColors.white,
          ),
        ),
        Text(
          value,
          style: AppTextStyle.mediumNormalText.copyWith(
            fontSize: 13,
            fontWeight: FontWeight.w400,
            color: AppColors.textGreyColor,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  void _handleEdit(BuildContext context, AssetCheckoutController controller,
      checkout_request.Datum? checkoutRequest) async {
    if (checkoutRequest != null) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => AddCheckoutScreen(
            checkoutId: checkoutRequest.id,
            isEditing: true,
            checkoutData: checkoutRequest,
          ),
        ),
      );
    }
  }

  void _showDeleteConfirmationDialog(BuildContext context, AssetCheckoutController controller, String assetName, String? requestId) {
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
            'Are you sure you want to delete the checkout request for "$assetName"?',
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
                  await controller.deleteCheckoutRequest(requestId);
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