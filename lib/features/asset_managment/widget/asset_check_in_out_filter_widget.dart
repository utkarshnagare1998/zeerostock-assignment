import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:office_book_app/utils/date_conversion.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/extension/sized_box_extension.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/title_dropdown_widget/title_dropdown.dart';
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
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          decoration:const BoxDecoration(
            color: AppColors.cardBackgroundColor,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(28),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context, controller),
              const Divider(color: Colors.white24, height: 30),
              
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
              30.height,
              
              _buildActionButtons(context, controller),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, AssetCheckoutController controller) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Asset Check In Out Filter',
          style: AppTextStyle.mediumHeader.copyWith(
            color: AppColors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        IconButton(
          onPressed: () => LocalStorageKeyStrings.appNavKey.currentContext!.pop(),
          icon: const Icon(Icons.cancel, color: AppColors.white, size: 28),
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
            color: AppColors.white.withOpacity(0.7),
            fontSize: 14,
          ),
        ),
        8.height,
        TitleDropdown(
          title: "Asset Category",
          isDence: true,
          textStyle: AppTextStyle.largeNormalText.copyWith(color: AppColors.white),
          items: controller.filterAssetTypes,
          selectedValue: controller.tempCheckInOutAssetCategoryId,
          onChanged: (value) {
            controller.setCheckInOutAssetCategory(value);
          },
          isTitleRequired: false,
          hintTextColor: AppColors.white.withOpacity(0.5),
          isSearchable: true,
          hintText: "Search",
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
            color: AppColors.white.withOpacity(0.7),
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
            icon: const Icon(Icons.notes, color: AppColors.white),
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
