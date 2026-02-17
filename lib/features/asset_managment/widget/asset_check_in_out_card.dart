import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/features/asset_managment/controller/asset_checkout_controller.dart';
import 'package:office_book_app/features/asset_managment/model/get_approved_checkout_requests_model.dart' as ApprovedCheckout;
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';

class AssetCheckInOutCard extends StatelessWidget {
  final ApprovedCheckout.Datum item;

  const AssetCheckInOutCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AssetCheckoutController>();
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackgroundColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            offset: const Offset(0, 2),
            blurRadius: 4,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  item.asset.assetCategory.subType != null &&
                          item.asset.assetCategory.subType!.isNotEmpty
                      ? "${item.asset.assetCategory.name} - ${item.asset.assetCategory.subType}"
                      : item.asset.assetCategory.name,
                  style: AppTextStyle.mediumHeader.copyWith(
                    fontSize: 19,
                    color: AppColors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          12.height,
         Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
          _buildInfoRow("User Name", "${item.user.firstName} ${item.user.lastName}"),
          _buildInfoRow("Unique ID", item.asset.uniqueIdentifier),
          ],
         ),
         16.height,
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    controller.assetCheckInOut({
                      "asset_id": item.assetId,
                      "user_id": item.userId,
                      "status": "check_in",
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade400,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text("CHECK IN"),
                ),
              ),
              12.width,
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    controller.assetCheckInOut({
                      "asset_id": item.assetId,
                      "user_id": item.userId,
                      "status": "check_out",
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red.shade400,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text("CHECK OUT"),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "$label: ",
            style: AppTextStyle.smallNormalText.copyWith(
              color: AppColors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            value,
            style: AppTextStyle.smallNormalText.copyWith(
              color: AppColors.textGreyColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
