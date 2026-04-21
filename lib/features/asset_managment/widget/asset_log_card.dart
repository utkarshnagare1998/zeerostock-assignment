import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controller/asset_checkout_controller.dart';
import '../model/get_asset_in_out_logs_model.dart'
    as AssetLogs;
import '../../../utils/constants/app_colors.dart';
import '../../../utils/date_conversion.dart';
import '../../../utils/extension/sized_box_extension.dart';
import '../../../utils/themes/app_text_style.dart';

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
        final bool isInByExpanded = controller.expandedInByCardId == cardId;
        final bool isOutByExpanded = controller.expandedOutByCardId == cardId;
        final String userNameValue = [item.user?.firstName, item.user?.middleName?.toString(), item.user?.lastName].where((e) => e != null && e.isNotEmpty).cast<String>().join(' ');

        return Container(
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
                        color: _getActionColor(item.action).withValues(alpha:0.2),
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
                  Expanded(
                    child: _buildInfoRow(
                      "User",
                      userNameValue,
                      expandable: true,
                      isExpanded: isUserNameExpanded,
                      onToggle: () => controller.userName(cardId),
                    ),
                  ),
                  const Spacer(),
                  Expanded(
                    child: _buildInfoRow(
                      "Unique ID",
                      item.asset?.uniqueIdentifier ?? "N/A",
                      expandable: true,
                      isExpanded: isUniqueIdExpanded,
                      onToggle: () => controller.uniqueIdFun(cardId),
                    ),
                  ),
                ],
              ),
              12.height,
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildInfoRow(
                          "Check In",
                          DateTimeConversion.formatBackendDateTimeWithIST(
                                  item.checkInTime?.toIso8601String()) 
                              ,
                          expandable: true,
                          isExpanded: isCheckInExpanded,
                          onToggle: () => controller.checkInFun(cardId),
                        ),
                        if (item.inBy.isNotEmpty) ...[
                          6.height,
                          _buildInfoRow(
                            "In By",
                            item.inBy,
                            expandable: true,
                            isExpanded: isInByExpanded,
                            onToggle: () => controller.inByFun(cardId),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const Spacer(),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildInfoRow(
                          "Check Out",
                          DateTimeConversion.formatBackendDateTimeWithIST(
                                  item.checkOutTime?.toIso8601String()) 
                              ,
                          expandable: true,
                          isExpanded: isCheckOutExpanded,
                          onToggle: () => controller.checkOutFun(cardId),
                        ),
                        if (item.outBy.isNotEmpty) ...[
                          6.height,
                          _buildInfoRow(
                            "Out By",
                            item.outBy,
                            expandable: true,
                            isExpanded: isOutByExpanded,
                            onToggle: () => controller.outByFun(cardId),
                          ),
                        ],
                      ],
                    ),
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "$label: ",
          style: AppTextStyle.smallNormalText.copyWith(
              color: AppColors.white,
              fontWeight: FontWeight.w500,
              fontSize: 14),
        ),
        GestureDetector(
          onTap: expandable ? onToggle : null,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  value,
                  maxLines: expandable && isExpanded ? null : 1,
                  overflow: expandable && isExpanded
                      ? TextOverflow.visible
                      : TextOverflow.ellipsis,
                  style: AppTextStyle.smallNormalText.copyWith(
                      color: AppColors.textGreyColor, fontSize: 13),
                ),
              ),
              if (expandable && value.length > 20)
                Padding(
                  padding: const EdgeInsets.only(left: 4.0),
                  child: Text(
                    isExpanded ? "..." : "...",
                    style: AppTextStyle.smallNormalText.copyWith(
                        color: AppColors.white, fontWeight: FontWeight.bold),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
