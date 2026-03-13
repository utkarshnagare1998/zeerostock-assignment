import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/extension/sized_box_extension.dart';
import '../../../utils/themes/app_text_style.dart';
import '../controller/asset_checkout_controller.dart';

class AssetCheckInOutFilterWidget extends StatelessWidget {
  const AssetCheckInOutFilterWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AssetCheckoutController>(
      id: AssetCheckoutController.checkInOutFilterUpdateKey,
      builder: (controller) {
        return Padding(
      padding:  EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom),
          child: Container(
            height: MediaQuery.of(context).size.height * 0.72,
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 20,
              bottom: MediaQuery.of(context).viewInsets.bottom + 20,
            ),
            decoration:const BoxDecoration(
              color: AppColors.cardBackgroundColor,
              borderRadius:  BorderRadius.vertical(
                top: Radius.circular(28),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.max,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(context, controller),
                const Divider(color: Colors.white24, height: 30),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildAssetCategoryFilter(controller),
                        20.height,
                      ],
                    ),
                  ),
                ),
                _buildActionButtons(context, controller),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, AssetCheckoutController controller) {
    return Column(
      children: [
        Container(
          width: 40,
          height: 4,
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha:0.3),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.parentBgColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.filter_list_rounded,
                color: AppColors.parentBgColor,
                size: 24,
              ),
            ),
            12.width,
            Text(
              'Filter Requests',
              style: AppTextStyle.mediumHeader.copyWith(
                color: AppColors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            Builder(
              builder: (context) {
                int count = 0;
                count += controller.tempCheckInOutAssetCategoryIds.length;
                if (count == 0) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(left: 12),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      color: AppColors.parentBgColor,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      count.toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                );
              },
            ),
            const Spacer(),
            IconButton(
              onPressed: () {
                controller.clearCheckInOutFilters();
                controller.getApprovedCheckoutsDetails();
                LocalStorageKeyStrings.appNavKey.currentContext!.pop();
              },
              icon: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha:0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.close_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAssetCategoryFilter(AssetCheckoutController controller) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        "Asset Category",
        style: AppTextStyle.mediumNormalText.copyWith(
          color: AppColors.white.withValues(alpha: 0.7),
          fontSize: 14,
        ),
      ),
      8.height,

      SizedBox(
        width: double.infinity,
        child: TextFormField(
          onTap: () {
            if (!controller.isCheckInOutAssetCategoryListVisible) {
              controller.toggleCheckInOutAssetCategoryList();
            }
          },
          onChanged: controller.onCheckInOutAssetCategorySearchChanged,
          controller: controller.checkInOutAssetCategorySearchController,
          style: AppTextStyle.smallNormalText.copyWith(color: Colors.white),
          decoration: InputDecoration(
            hintText: "Search asset category",
            hintStyle: AppTextStyle.smallNormalText.copyWith(
              color: AppColors.textGreyColor,
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide:
                  const BorderSide(color: AppColors.divideColor, width: 1.2),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide:
                  const BorderSide(color: AppColors.divideColor, width: 1.5),
            ),
            suffixIcon: controller.tempCheckInOutAssetCategoryIds.isNotEmpty
                ? GestureDetector(
                    onTap: controller.clearCheckInOutAssetCategorySelection,
                    child: const Icon(Icons.close,
                        color: AppColors.white, size: 18),
                  )
                : GestureDetector(
                    onTap: controller.toggleCheckInOutAssetCategoryList,
                    child: Icon(
                      controller.isCheckInOutAssetCategoryListVisible
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_down,
                      color: AppColors.white,
                    ),
                  ),
          ),
        ),
      ),

      if (controller.isCheckInOutAssetCategoryListVisible)
        Container(
          width: double.infinity,
          margin: const EdgeInsets.only(top: 4),
          padding: const EdgeInsets.symmetric(vertical: 8),
          constraints: const BoxConstraints(maxHeight: 200),
          decoration: BoxDecoration(
            color: AppColors.cardBackgroundColor,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.divideColor),
          ),
          child: controller.filteredCheckInOutAssetTypes.isEmpty
              ? 
              SizedBox(
                  width: double.infinity,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    child: Text(
                      "No asset category",
                      style: AppTextStyle.smallNormalText
                          .copyWith(color: AppColors.textGreyColor),
                    ),
                  ),
                )
              : Builder(
                  builder: (context) {
                    final uniqueItems = <String, dynamic>{};
                    for (var item
                        in controller.filteredCheckInOutAssetTypes) {
                      final name = item['name'] ?? '';
                      if (name.toString().trim().isNotEmpty) {
                        uniqueItems[name] = item;
                      }
                    }
                    final itemsToDisplay = uniqueItems.values.toList();

                    return ListView(
                      shrinkWrap: true,
                      padding: EdgeInsets.zero,
                      children: itemsToDisplay.map((item) {
                        return InkWell(
                          onTap: () => controller
                              .setCheckInOutAssetCategory(item['id']),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 12),
                            child: Text(
                              item['name'] ?? '',
                              style: AppTextStyle.smallNormalText
                                  .copyWith(color: Colors.white),
                            ),
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
        ),

      if (controller.tempCheckInOutAssetCategoryIds.isNotEmpty) ...[
        12.height,
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: controller.tempCheckInOutAssetCategoryIds.map((id) {
            final name =
                controller.getCheckInOutAssetCategoryNameById(id) ?? '';
            return Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white24),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(name,
                      style: const TextStyle(
                          color: Colors.white, fontSize: 12)),
                  6.width,
                  GestureDetector(
                    onTap: () =>
                        controller.removeCheckInOutAssetCategory(id),
                    child: const Icon(Icons.close,
                        color: Colors.white, size: 14),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ],
    ],
  );
}

  Widget _buildActionButtons(BuildContext context, AssetCheckoutController controller) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () {
              controller.applyCheckInOutFilters();
             LocalStorageKeyStrings.appNavKey.currentContext!.pop();
            },
            icon: const Icon(Icons.save, color: Colors.white),
            label: const Text("Apply", style: TextStyle(color: Colors.white)),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.parentBgColor,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
        ),
        12.width,
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () {
              controller.clearCheckInOutFilters();
            },
            icon: const Icon(Icons.close, color: AppColors.white),
            label: const Text("Clear All", style: TextStyle(color: AppColors.white)),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: AppColors.textGreyColor),
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
        ),
      ],
    );
  }
}
