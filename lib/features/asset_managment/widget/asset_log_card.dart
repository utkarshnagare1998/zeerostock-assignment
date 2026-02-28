import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/features/asset_managment/controller/asset_checkout_controller.dart';
import 'package:office_book_app/features/asset_managment/model/get_asset_in_out_logs_model.dart'
    as AssetLogs;
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/date_conversion.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';

class AssetLogCard extends StatelessWidget {
  final AssetLogs.Datum item;

  const AssetLogCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final cardController = Get.find<AssetCheckoutController>();
    final String cardId = item.id.isNotEmpty
        ? item.id
        : "${item.asset?.uniqueIdentifier ?? ''}_${item.checkInTime?.millisecondsSinceEpoch ?? 0}";

    return GetBuilder<AssetCheckoutController>(
      id: cardController.assetWidgetKey,
      builder: (controller) {
        final bool isCheckInExpanded =
            controller.isCheckInExpandedForCard(cardId);
        final bool isCheckOutExpanded =
            controller.isCheckOutExpandedForCard(cardId);
        final bool isUniqueIdExpanded =
            controller.isUniqueIdExpandedForCard(cardId);
        final bool isUserNameExpanded = controller.expandedUserNameCardId == cardId;
        final String userNameValue = [item.user?.firstName, item.user?.middleName?.toString(), item.user?.lastName].where((e) => e != null && e!.isNotEmpty).cast<String>().join(' ');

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
                      item.asset?.assetCategory?.subType != null &&
                              item.asset!.assetCategory!.subType!.isNotEmpty
                          ? "${item.asset?.assetCategory?.name} - ${item.asset?.assetCategory?.subType}"
                          : item.asset?.assetCategory?.name ?? "N/A",
                      style: AppTextStyle.mediumHeader.copyWith(
                        fontSize: 18,
                        color: AppColors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  if (item.action != null)
                    Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: _getActionColor(item.action).withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: _getActionColor(item.action)),
                      ),
                      child: Text(
                        item.action!.replaceAll('_', ' ').toUpperCase(),
                        style: AppTextStyle.smallNormalText.copyWith(
                          color: _getActionColor(item.action),
                          fontWeight: FontWeight.bold,
                          fontSize: 10,
                        ),
                      ),
                    ),
                ],
              ),
              12.height,
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                   _buildInfoRow(
                    "User",
                    userNameValue,
                    expandable: true,
                    isExpanded: isUserNameExpanded,
                    onToggle: () => controller.userName(cardId),
                  ),
                  Spacer(),
                  _buildInfoRow(
                    "Unique ID",
                    item.asset?.uniqueIdentifier ?? "N/A",
                    expandable: true,
                    isExpanded: isUniqueIdExpanded,
                    onToggle: () => controller.uniqueIdFun(cardId),
                  ),
                ],
              ),
              12.height,
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildInfoRow(
                    "Check In",
                    DateTimeConversion.formatBackendDateTimeWithIST(
                            item.checkInTime?.toIso8601String()) ??
                        "-",
                    expandable: true,
                    isExpanded: isCheckInExpanded,
                    onToggle: () => controller.checkInFun(cardId),
                  ),
                  const Spacer(),
                  _buildInfoRow(
                    "Check Out",
                    DateTimeConversion.formatBackendDateTimeWithIST(
                            item.checkOutTime?.toIso8601String()) ??
                        "-",
                    expandable: true,
                    isExpanded: isCheckOutExpanded,
                    onToggle: () => controller.checkOutFun(cardId),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Color _getActionColor(String? action) {
    if (action == null) return Colors.grey;
    switch (action.toLowerCase()) {
      case 'check_in':
      case 'check-in':
      case 'checkin':
        return Colors.green;
      case 'check_out':
      case 'check-out':
      case 'checkout':
        return Colors.red;
      default:
        return Colors.blue;
    }
  }

  Widget _buildInfoRow(
    String label,
    String value, {
    bool expandable = false,
    bool isExpanded = false,
    VoidCallback? onToggle,
  }) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "$label: ",
            style: AppTextStyle.smallNormalText.copyWith(
                color: AppColors.white,
                fontWeight: FontWeight.w500,
              fontSize: 16
            ),
          ),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: expandable ? onToggle : null,
                  child: Text(
                    value,
                    maxLines: expandable && isExpanded ? null : 1,
                    overflow: expandable && isExpanded
                        ? TextOverflow.visible
                        : TextOverflow.ellipsis,
                    style: AppTextStyle.smallNormalText.copyWith(
                        color: AppColors.textGreyColor,
                        fontWeight: FontWeight.w600,
                      fontSize: 15
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
