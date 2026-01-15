import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/features/asset_managment/controller/asset_filter_controller.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';
import 'package:office_book_app/utils/widgets/title_dropdown_widget/title_dropdown.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../controller/assets_requiest_controller.dart';

class AssetFilterWidget extends StatefulWidget {
  final Function(Map<String, dynamic> filters) onApplyFilters;
  final Function() onClose;
  final Function() onClearAll;
  final Map<String, dynamic>? initialFilters;

  const AssetFilterWidget({
    Key? key,
    required this.onApplyFilters,
    required this.onClose,
    required this.onClearAll,
    this.initialFilters,
  }) : super(key: key);

  @override
  State<AssetFilterWidget> createState() => _AssetFilterWidgetState();
}

class _AssetFilterWidgetState extends State<AssetFilterWidget> {
  final AssetFilterController filterController = Get.find<AssetFilterController>();

  @override
  void initState() {
    super.initState();
    if (widget.initialFilters != null) {
      filterController.selectedUserId = widget.initialFilters!['user'] == 'all'
          ? null
          : widget.initialFilters!['user'];
      filterController.selectedPriority = widget.initialFilters!['priority'] ?? 'all priority';
      if (!filterController.priorities.contains(filterController.selectedPriority)) {
        filterController.selectedPriority = 'all priority';
      }

      filterController.selectedRequestType = widget.initialFilters!['requestType'] ?? 'all request type';
      if (!filterController.requestTypes.contains(filterController.selectedRequestType)) {
        filterController.selectedRequestType = 'all request type';
      }

      filterController.selectedStatus = widget.initialFilters!['status'] ?? 'all status';
      if (!filterController.statuses.contains(filterController.selectedStatus)) {
        filterController.selectedStatus = 'all status';
      }
    } else {
      filterController.selectedRequestType = 'all request type';
      filterController.selectedStatus = 'all status';
      filterController.selectedPriority = 'all priority';
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final assetsController = Get.find<AssetsController>();
      assetsController.getAssetUsers();
    });
  }

  @override
  void dispose() {
    filterController.debounce?.cancel();
    super.dispose();
  }

  void _onUserSearchChanged(String query) {
    if (filterController.debounce?.isActive ?? false) filterController.debounce!.cancel();
    filterController.debounce = Timer(const Duration(milliseconds: 500), () {
      final assetsController = Get.find<AssetsController>();
      assetsController.getAssetUsers(query);
    });
  }

  @override
  Widget build(BuildContext context) {
    final assetsController = Get.find<AssetsController>();
    return GetBuilder<AssetsController>(
      id: assetsController.assetsKey,
      builder: (controller) {
        return Container(
          decoration: BoxDecoration(
            color: AppColors.cardBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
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
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
              // Drag Handle
                  Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 20),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),

              // Header
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.parentBgColor.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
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
                          widget.onClose();
                      LocalStorageKeyStrings.appNavKey.currentState?.pop();
                        },
                        icon: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.1),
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
                  if (controller.isUserLoading)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 20.0),
                        child: CircularProgressIndicator(),
                      ),
                    )
                  else
                    GetBuilder<AssetFilterController>(
                      id: 'filter_update',
                      builder: (filterCtrl) {
                        return TitleDropdown(
                          title: "User",
                          hintText: controller.users.isEmpty
                              ? "No users found"
                              : "Select user",
                          hintTextColor: controller.users.isEmpty
                              ? AppColors.redColor
                              : AppColors.textGreyColor,
                          textStyle: AppTextStyle.mediumNormalText.copyWith(
                            color: AppColors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                          items: controller.users.isEmpty
                              ? []
                              : controller.users
                                  .map((e) => {'id': e['id'], 'name': e['name']})
                                  .toList(),
                          selectedValue: filterCtrl.selectedUserId,
                          onChanged: (value) {
                            filterCtrl.selectUser(value!);
                          },
                          isSearchable: true,
                        );
                      },
                    ),
                  16.height,
                  GetBuilder<AssetFilterController>(
                    builder: (filterCtrl) {
                      return TitleDropdown(
                        title: "Priority",
                        hintText: "Select priority",
                        hintTextColor: AppColors.textGreyColor,
                        textStyle: AppTextStyle.mediumNormalText.copyWith(
                          color: AppColors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                        items: filterCtrl.priorities
                            .map((e) => {'id': e, 'name': e.toUpperCase()})
                            .toList(),
                        selectedValue: filterCtrl.selectedPriority,
                        onChanged: (value) {
                          filterCtrl.setPriority(value);
                        },
                      );
                    },
                  ),
                  16.height,
                  GetBuilder<AssetFilterController>(
                    builder: (filterCtrl) {
                      return TitleDropdown(
                        title: "Request Type",
                        hintText: "Select request type",
                        hintTextColor: AppColors.textGreyColor,
                        textStyle: AppTextStyle.mediumNormalText.copyWith(
                          color: AppColors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                        items: filterCtrl.requestTypes
                            .map((e) => {'id': e, 'name': e.toUpperCase()})
                            .toList(),
                        selectedValue: filterCtrl.selectedRequestType,
                        onChanged: (value) {
                          filterCtrl.setRequestType(value);
                        },
                      );
                    },
                  ),
                  16.height,
                  GetBuilder<AssetFilterController>(
                    builder: (filterCtrl) {
                      return TitleDropdown(
                        title: "Status",
                        hintText: "Select status",
                        hintTextColor: AppColors.textGreyColor,
                        textStyle: AppTextStyle.mediumNormalText.copyWith(
                          color: AppColors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                        items: filterCtrl.statuses
                            .map((e) => {
                                  'id': e,
                                  'name': e.replaceAll('_', ' ').toUpperCase()
                                })
                            .toList(),
                        selectedValue: filterCtrl.selectedStatus,
                        onChanged: (value) {
                          filterCtrl.setStatus(value);
                        },
                      );
                    },
                  ),
                  20.height,
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            side: BorderSide(color: AppColors.redColor),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          onPressed: () {
                            filterController.clearAllFilters();
                            widget.onClearAll();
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
                                AppColors.parentBgColor.withOpacity(0.8),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.parentBgColor.withOpacity(0.4),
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
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                            onPressed: () {
                              final filters = filterController.getFilters();
                              widget.onApplyFilters(filters);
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
                                  style: AppTextStyle.mediumNormalText.copyWith(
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
        );
      },
    );
  }
}
