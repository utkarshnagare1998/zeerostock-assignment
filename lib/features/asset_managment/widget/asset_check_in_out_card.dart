import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/features/asset_managment/controller/asset_checkout_controller.dart';
import 'package:office_book_app/features/bottom_nav_bar/bottom_nav_bar_controller.dart';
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
    final userNameValue = [item.user.firstName, item.user.middleName?.toString(), item.user.lastName].where((e) => e != null && e.isNotEmpty).join(' ');
    final String cardId = item.id.toString();
    
    return GetBuilder<AssetCheckoutController>(
      id: controller.assetCheckoutKey,
      builder: (controller) {
        final bool isExpanded = controller.expandedUserNameCardId == cardId;

        return Container(
          margin: const EdgeInsets.fromLTRB(8, 0, 8, 12),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.cardBackgroundColor,
            borderRadius: BorderRadius.circular(12),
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
                  Row(
                    children: [
                      GetBuilder<BottomNavBarController>(
                        builder: (navLogic) {
                          if (!navLogic.hasPermissionAction('ASCH', 'check_in_out')) {
                            return const SizedBox.shrink();
                          }
                          return Row(
                            children: [
                              IconButton(
                                onPressed: item.assetInFlag
                                    ? () {
                                        controller.assetCheckInOut({
                                          "asset_id": item.assetId,
                                          "user_id": item.userId,
                                          "action": "check_in",
                                        });
                                      }
                                    : null,
                                icon: Icon(
                                  Icons.login_rounded,
                                  color: item.assetInFlag ? Colors.green : Colors.grey,
                                ),
                              ),
                              IconButton(
                                onPressed: item.assetOutFlag
                                    ? () {
                                        controller.assetCheckInOut({
                                          "asset_id": item.assetId,
                                          "user_id": item.userId,
                                          "action": "check_out",
                                        });
                                      }
                                    : null,
                                icon: Icon(
                                  Icons.logout_rounded,
                                  color: item.assetOutFlag ? Colors.red : Colors.grey,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
              10.height,
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   Expanded(
                    child: _buildInfoRow(
                      "User Name",
                      userNameValue,
                      isExpandable: true,
                      isExpanded: isExpanded,
                      onTap: () => controller.userName(cardId),
                    ),
                  ),
                  16.width,
                  _buildInfoRow(
                    "Unique ID",
                    item.asset.uniqueIdentifier,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildInfoRow(String label, String value,
      {bool isExpandable = false,
      bool isExpanded = false,
      VoidCallback? onTap,
      CrossAxisAlignment alignment = CrossAxisAlignment.start}) {
    return Column(
      crossAxisAlignment: alignment,
      children: [
        Text(
          "$label: ",
          style: AppTextStyle.smallNormalText.copyWith(
            color: AppColors.white,
            fontWeight: FontWeight.w500,
            fontSize: 16,
          ),
        ),
        InkWell(
          onTap: isExpandable ? onTap : null,
          child: Text(
            value,
            maxLines: isExpanded ? null : 1,
            overflow: isExpanded ? TextOverflow.visible : TextOverflow.ellipsis,
            style: AppTextStyle.smallNormalText.copyWith(
              color: AppColors.textGreyColor,
              fontWeight: FontWeight.w600,
              fontSize: 15,
            ),
          ),
        ),
      ],
    );
  }
}
