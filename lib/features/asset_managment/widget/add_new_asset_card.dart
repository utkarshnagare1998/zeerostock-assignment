import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import '../../../utils/themes/app_text_style.dart';
import '../controller/new_assets_controller.dart';

class AddNewAssetCard extends StatelessWidget {
  final String assetName;
  final String priority;
  final String status;
  final String? description;
  final String? requestType;

  const AddNewAssetCard({
    super.key,
    required this.assetName,
    required this.status,
    this.description,
    required this.priority, this.requestType,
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
                    softWrap: true,
                    maxLines: 3, 
                    overflow: TextOverflow.visible,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: controller
                        .getCheckoutStatusColor(status)
                        .withOpacity(0.1),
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
              ],
            ),
            10.height,
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: 'Priority : ',
                        style: AppTextStyle.mediumNormalText.copyWith(
                          fontSize: 13,
                          fontWeight: FontWeight.w400,
                          color: AppColors.white,
                        ),
                      ),
                      TextSpan(
                        text: controller.getPriorityText(priority),
                        style: AppTextStyle.mediumNormalText.copyWith(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: controller.getCheckPriority(priority), 
                        ),
                      ),
                    ],
                  ),
                ),
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: 'Request Type : ',
                        style: AppTextStyle.mediumNormalText.copyWith(
                          fontSize: 13,
                          fontWeight: FontWeight.w400,
                          color: AppColors.white,
                        ),
                      ),
                      TextSpan(
                        text: requestType ?? 'New',
                        style: AppTextStyle.mediumNormalText.copyWith(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textGreyColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            5.height,
            if (description != null &&
                description!.trim().isNotEmpty &&
                description!.toLowerCase() != 'null' && description != '--') ...[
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
            ]
          ],
        ),
      ),
    );
  }
}
