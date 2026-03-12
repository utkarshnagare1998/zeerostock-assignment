import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:office_book_app/utils/date_conversion.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/extension/sized_box_extension.dart';
import '../../../utils/themes/app_text_style.dart';
import '../controller/asset_checkout_controller.dart';
import '../../../utils/mic/calenadar_helper.dart';

class AssetCheckInOutFilterWidget extends StatelessWidget {
  const AssetCheckInOutFilterWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AssetCheckoutController>(
      id: AssetCheckoutController.checkInOutFilterUpdateKey,
      builder: (controller) {
        return Container(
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
                      16.height,
                      _buildDateField(
                        context: context,
                        label: "Start Date",
                        value: controller.tempCheckInOutStartDate,
                        onTap: () async {
                          final DateTime? picked = await CalendarHelper.showCustomCalendar(
                            context: context,
                            initialDate: controller.tempCheckInOutStartDate ?? DateTime.now(),
                            firstDate: DateTime(2000),
                            lastDate: DateTime(2101),
                            title: "Select Start Date",
                          );
                          if (picked != null) {
                            controller.setCheckInOutStartDate(picked);
                          }
                        },
                      ),
                      16.height,
                      _buildDateField(
                        context: context,
                        label: "End Date",
                        value: controller.tempCheckInOutEndDate,
                        onTap: () async {
                          final DateTime? picked = await CalendarHelper.showCustomCalendar(
                            context: context,
                            initialDate: controller.tempCheckInOutEndDate ?? controller.tempCheckInOutStartDate ?? DateTime.now(),
                            firstDate: controller.tempCheckInOutStartDate ?? DateTime(2000),
                            lastDate: DateTime(2101),
                            title: "Select End Date",
                          );
                          if (picked != null) {
                            controller.setCheckInOutEndDate(picked);
                          }
                        },
                      ),
                      20.height,
                    ],
                  ),
                ),
              ),
              _buildActionButtons(context, controller),
            ],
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
        TextFormField(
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
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.divideColor, width: 1.2),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.divideColor, width: 1.5),
            ),
            suffixIcon: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (controller.tempCheckInOutAssetCategoryId != null)
                  GestureDetector(
                    onTap: controller.clearCheckInOutAssetCategorySelection,
                    child: const Icon(Icons.close, color: AppColors.white, size: 18),
                  )
                else
                  GestureDetector(
                    onTap: controller.toggleCheckInOutAssetCategoryList,
                    child: Icon(
                      controller.isCheckInOutAssetCategoryListVisible
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_down,
                      color: AppColors.white,
                    ),
                  ),
                6.width,
              ],
            ),
          ),
        ),
        if (controller.isCheckInOutAssetCategoryListVisible)
          Container(
            margin: const EdgeInsets.only(top: 4),
            padding: const EdgeInsets.symmetric(vertical: 8),
            constraints: const BoxConstraints(maxHeight: 200),
            decoration: BoxDecoration(
              color: AppColors.cardBackgroundColor,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.divideColor),
            ),
            child: controller.filteredCheckInOutAssetTypes.isEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Text(
                      "No asset category",
                      style: AppTextStyle.smallNormalText.copyWith(color: AppColors.textGreyColor),
                    ),
                  )
                : ListView(
                    shrinkWrap: true,
                    padding: EdgeInsets.zero,
                    children: controller.filteredCheckInOutAssetTypes.map((item) {
                      return InkWell(
                        onTap: () => controller.setCheckInOutAssetCategory(item['id']),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          child: Text(
                            item['name'] ?? '',
                            style: AppTextStyle.smallNormalText.copyWith(color: Colors.white),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
          ),
      ],
    );
  }

  Widget _buildDateField({
    required BuildContext context,
    required String label,
    required DateTime? value,
    required VoidCallback onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyle.mediumNormalText.copyWith(
            color: AppColors.white.withValues(alpha: 0.7),
            fontSize: 14,
          ),
        ),
        8.height,
        InkWell(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white24),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  value != null ? DateTimeConversion.formatBackendDateWithIST(value.toString()) : "Select date",
                  style: AppTextStyle.mediumNormalText.copyWith(
                    color: value != null ? Colors.white : Colors.white54,
                  ),
                ),
                const Icon(Icons.calendar_month, color:AppColors.textGreyColor),
              ],
            ),
          ),
        ),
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
