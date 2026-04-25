import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import '../controller/asset_filter_controller.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/extension/sized_box_extension.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/title_dropdown_widget/title_dropdown.dart';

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

  String _formatDropdownLabel(String value) {
    final formatted = value.replaceAll('_', ' ').trim().toLowerCase();
    if (formatted.isEmpty) return formatted;
    return formatted[0].toUpperCase() + formatted.substring(1);
  }

  Widget _buildExclusiveDropdown({
    required AssetFilterController controller,
    required Widget child,
  }) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) {
        if (controller.isUserListVisible) {
          controller.isUserListVisible = false;
          controller.update(['user_dropdown_update']);
        }
      },
      child: child,
    );
  }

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
                              color: AppColors.white,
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
                    _buildExclusiveDropdown(
                      controller: controller,
                      child: TitleDropdown(
                        title: "Priority",
                        hintText: "All priority",
                        hintTextColor: AppColors.textGreyColor,
                        textStyle: AppTextStyle.mediumNormalText.copyWith(
                          color: AppColors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                        items: controller.priorities
                            .map((e) => {
                                  'id': e,
                                  'name': _formatDropdownLabel(e),
                                })
                            .toList(),
                        selectedValue:
                            controller.selectedPriority == 'all priority'
                                ? null
                                : controller.selectedPriority,
                        onChanged: controller.updateSelectedPriority,
                      ),
                    ),
                    16.height,
                   
                    // Request type filter
                    _buildExclusiveDropdown(
                      controller: controller,
                      child: TitleDropdown(
                        title: "Request Type",
                        hintText: "All request type",
                        hintTextColor: AppColors.textGreyColor,
                        textStyle: AppTextStyle.mediumNormalText.copyWith(
                          color: AppColors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                        items: controller.requestTypes
                            .map((e) => {
                                  'id': e,
                                  'name': _formatDropdownLabel(e),
                                })
                            .toList(),
                        selectedValue:
                            controller.selectedRequestType == 'all request type'
                                ? null
                                : controller.selectedRequestType,
                        onChanged: controller.updateSelectedRequestType,
                      ),
                    ),
                    16.height,

                    // Status filter
                    _buildExclusiveDropdown(
                      controller: controller,
                      child: TitleDropdown(
                        title: "Status",
                        hintText: "All status",
                        hintTextColor: AppColors.textGreyColor,
                        textStyle: AppTextStyle.mediumNormalText.copyWith(
                          color: AppColors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                        items: controller.statuses
                            .map((e) => {
                                  'id': e,
                                  'name': _formatDropdownLabel(e),
                                })
                            .toList(),
                        selectedValue: controller.selectedStatus == 'all status'
                            ? null
                            : controller.selectedStatus,
                        onChanged: controller.updateSelectedStatus,
                      ),
                    ),
                    20.height,

                    // Action buttons
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              final filters = controller.getAppliedFilters();
                              onApplyFilters(filters);
                              LocalStorageKeyStrings.appNavKey.currentState?.pop();
                            },
                            icon: const Icon(Icons.save, color: AppColors.white),
                            label: const Text(
                              'Apply',
                              style: TextStyle(color: AppColors.white),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.parentBgColor,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ),
                        12.width,
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              controller.onClearAll();
                              onClearAll();
                            },
                            icon: const Icon(
                              Icons.close,
                              color: AppColors.white,
                            ),
                            label:  Text(
                              'Clear All',
                            style: AppTextStyle.mediumNormalText.copyWith(
                          color: AppColors.white,
                            )
                            ),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(
                                color: AppColors.textGreyColor,
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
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


