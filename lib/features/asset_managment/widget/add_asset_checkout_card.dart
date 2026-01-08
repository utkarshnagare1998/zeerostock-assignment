import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/features/asset_managment/controller/asset_checkout_controller.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import '../../../utils/themes/app_text_style.dart';
import '../controller/new_assets_controller.dart';

class AddAssetCheckoutCard extends StatelessWidget {
  final String assetName;
  final String? uniqueIdentifier;
  final String status;
  final String? description;
  final DateTime? validTill;
  final DateTime validFrom;
  final String? userName;

  const AddAssetCheckoutCard({
    super.key,
    required this.assetName,
    required this.status,
    this.description,
    this.uniqueIdentifier,
    this.validTill,
    required this.validFrom,
    this.userName,
  });

  @override
  Widget build(BuildContext context) {
    final AssetCheckoutController controller =
        Get.find<AssetCheckoutController>();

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
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    assetName,
                    style: AppTextStyle.mediumNormalText.copyWith(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: AppColors.white,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  10.height,
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: 'Unique Identifier:\n',
                          style: AppTextStyle.mediumNormalText.copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w400,
                            color: AppColors.white,
                          ),
                        ),
                        TextSpan(
                          text: uniqueIdentifier ?? '--',
                          style: AppTextStyle.mediumNormalText.copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w400,
                            color: AppColors.textGreyColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  10.height,
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: 'Valid From:\n',
                          style: AppTextStyle.mediumNormalText.copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w400,
                            color: AppColors.white,
                          ),
                        ),
                        TextSpan(
                          text: controller.formatDate(validFrom),
                          style: AppTextStyle.mediumNormalText.copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w400,
                            color: AppColors.textGreyColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          Spacer(),
            
Expanded(
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Align(
        alignment: Alignment.centerLeft,
        child: Container(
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
      ),
      10.height,
      RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: 'User Name:\n',
              style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: AppColors.white,
              ),
            ),
            TextSpan(
              text: userName ?? '--',
              style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: AppColors.textGreyColor,
              ),
            ),
          ],
        ),
      ),
      10.height,
      RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: 'Valid Till:\n',
              style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: AppColors.white,
              ),
            ),
            TextSpan(
              text: validTill != null
                  ? controller.formatDate(validTill!)
                  : '--',
              style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: AppColors.textGreyColor,
              ),
            ),
          ],
        ),
      ),
    ],
  ),
),
          ],
        ),
      ),
    );
  }
}