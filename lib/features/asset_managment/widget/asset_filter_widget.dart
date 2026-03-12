import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/features/asset_managment/controller/asset_filter_controller.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';
import 'package:office_book_app/utils/widgets/title_dropdown_widget/title_dropdown.dart';

import 'user_filter_dropdwoun_widget.dart';
class AssetFilterWidget extends StatelessWidget {
  final Function(Map<String, dynamic> filters) onApplyFilters;
  final Function() onClose;
  final Function() onClearAll;
  final Map<String, dynamic>? initialFilters;
 
   AssetFilterWidget({
    Key? key,
    required this.onApplyFilters,
    required this.onClose,
    required this.onClearAll,
    this.initialFilters,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AssetFilterController>(
      init: AssetFilterController(initialFilters: initialFilters),
      builder: (controller) {
        return Container(
          decoration: BoxDecoration(
            color: AppColors.cardBackgroundColor,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(28),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha:0.3),
                blurRadius: 20,
                offset: const Offset(0, -5),
              ),
            ],
          ),
          child: SafeArea(
            child: Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 8,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Drag handle
                    Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 20),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha:0.3),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                   
                    // Header
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.parentBgColor.withValues(alpha:0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child:const Icon(
                            Icons.filter_alt_rounded,
                            color: AppColors.parentBgColor,
                            size: 24,
                          ),
                        ),
                        12.width,
                        Text(
                          'Advanced Filters',
                          style: AppTextStyle.mediumHeader.copyWith(
                            color: AppColors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          onPressed: () {
                            onClose();
                            Navigator.of(context).pop();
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
                    20.height,
                   
                    // User filter
                    UserFilterDropdownWidget(controller: controller),
                    16.height,
                   
                    // Priority filter
                    TitleDropdown(
                      title: "Priority",
                      hintText: "Select priority",
                      hintTextColor: AppColors.textGreyColor,
                      textStyle: AppTextStyle.mediumNormalText.copyWith(
                        color: AppColors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                      items: controller.priorities
                          .map((e) => {
                                'id': e,
                                'name': e.toUpperCase(),
                              })
                          .toList(),
                      selectedValue: controller.selectedPriority,
                      onChanged: controller.updateSelectedPriority,
                    ),
                    16.height,
                   
                    // Request type filter
                    TitleDropdown(
                      title: "Request Type",
                      hintText: "Select request type",
                      hintTextColor: AppColors.textGreyColor,
                      textStyle: AppTextStyle.mediumNormalText.copyWith(
                        color: AppColors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                      items: controller.requestTypes
                          .map((e) => {
                                'id': e,
                                'name': e.toUpperCase(),
                              })
                          .toList(),
                      selectedValue: controller.selectedRequestType,
                      onChanged: controller.updateSelectedRequestType,
                    ),
                    16.height,
                   
                    // Status filter
                    TitleDropdown(
                      title: "Status",
                      hintText: "Select status",
                      hintTextColor: AppColors.textGreyColor,
                      textStyle: AppTextStyle.mediumNormalText.copyWith(
                        color: AppColors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                      items: controller.statuses
                          .map((e) => {
                                'id': e,
                                'name': e
                                    .replaceAll('_', ' ')
                                    .toUpperCase(),
                              })
                          .toList(),
                      selectedValue: controller.selectedStatus,
                      onChanged: controller.updateSelectedStatus,
                    ),
                    20.height,
                   
                    // Action buttons
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              side: const BorderSide(color: AppColors.redColor),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              padding: const EdgeInsets.symmetric(
                                vertical: 16,
                              ),
                            ),
                            onPressed: () {
                              controller.onClearAll();
                              onClearAll();
                            },
                            child: Text(
                              'Clear All',
                              style: AppTextStyle.mediumNormalText.copyWith(
                                color: AppColors.redColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ),
                        12.width,
                        Expanded(
                          flex: 2,
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  AppColors.parentBgColor,
                                  AppColors.parentBgColor.withValues(alpha:0.8),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.parentBgColor
                                      .withValues(alpha:0.4),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                              ),
                              onPressed: () {
                                final filters = controller.getAppliedFilters();
                                onApplyFilters(filters);
                                Navigator.of(context).pop();
                              },
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.check_circle_rounded,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                  8.width,
                                  Text(
                                    'Apply Filters',
                                    style: AppTextStyle.mediumNormalText
                                        .copyWith(
                                      color: AppColors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}


