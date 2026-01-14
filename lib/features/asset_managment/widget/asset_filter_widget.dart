import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/features/asset_managment/controller/asset_filter_controller.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';
import 'package:office_book_app/utils/widgets/title_dropdown_widget/title_dropdown.dart';
import '../controller/assets_requiest_controller.dart';

class AssetFilterWidget extends StatefulWidget {
  final Function(Map<String, dynamic> filters) onApplyFilters;

  final Map<String, dynamic>? initialFilters;

  const AssetFilterWidget({
    Key? key,
    required this.onApplyFilters,
    this.initialFilters,
  }) : super(key: key);

  @override
  State<AssetFilterWidget> createState() => _AdvancedFilterWidgetState();
}

class _AdvancedFilterWidgetState extends State<AssetFilterWidget> {
  final AssetFilterController _filterController =
      Get.find<AssetFilterController>();

  @override
  void initState() {
    super.initState();
    if (widget.initialFilters != null) {
      _filterController.selectedUser = widget.initialFilters!['user'];
      _filterController.selectedPriority =
          widget.initialFilters!['priority'] ?? 'all';
      _filterController.selectedRequestType =
          widget.initialFilters!['requestType'] ?? 'all';
      _filterController.selectedStatus =
          widget.initialFilters!['status'] ?? 'all';
    } else {
      _filterController.selectedPriority = 'all';
      _filterController.selectedRequestType = 'all';
      _filterController.selectedStatus = 'all';
    }

    // Load users on init
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final controller = Get.find<AssetsController>();
      controller.getAssetUsers();
    });
  }

  @override
  void dispose() {
    _filterController.debounce?.cancel();
    _filterController.searchController.dispose();
    super.dispose();
  }

  void _onUserSearchChanged(String query) {
    if (_filterController.debounce?.isActive ?? false)
      _filterController.debounce!.cancel();
    _filterController.debounce = Timer(const Duration(milliseconds: 500), () {
      final controller = Get.find<AssetsController>();
      controller.getAssetUsers(query);
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AssetsController>();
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

              // User Dropdown with GetBuilder
              GetBuilder<AssetsController>(
                id: controller.assetsKey,
                builder: (ctrl) {
                  return ctrl.isUserLoading
                      ? const Center(
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 20.0),
                            child: CircularProgressIndicator(),
                          ),
                        )
                      : TitleDropdown(
                          title: "User",
                          hintText: ctrl.users.isEmpty
                              ? "No users found"
                              : "Select user",
                          hintTextColor: ctrl.users.isEmpty
                              ? AppColors.redColor
                              : AppColors.textGreyColor,
                          textStyle: AppTextStyle.mediumNormalText.copyWith(
                            color: AppColors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                          items: ctrl.users.isEmpty
                              ? []
                              : ctrl.users
                                  .map(
                                      (e) => {'id': e['id'], 'name': e['name']})
                                  .toList(),
                          selectedValue: _filterController.selectedUser,
                          onChanged: (value) {
                           
                              _filterController.selectedUser = value;
                           
                          },
                          isSearchable: true,
                        );
                },
              ),
              16.height,

              // Priority Dropdown
              TitleDropdown(
                title: "Priority",
                hintText: "Select priority",
                hintTextColor: AppColors.textGreyColor,
                textStyle: AppTextStyle.mediumNormalText.copyWith(
                  color: AppColors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
                items: _filterController.priorities
                    .map((e) => {'id': e, 'name': e.toUpperCase()})
                    .toList(),
                selectedValue: _filterController.selectedPriority,
                onChanged: (value) {
                    _filterController.selectedPriority = value.toString();
                },
              ),
              16.height,

              // Request Type Dropdown
              TitleDropdown(
                title: "Request Type",
                hintText: "Select request type",
                hintTextColor: AppColors.textGreyColor,
                textStyle: AppTextStyle.mediumNormalText.copyWith(
                  color: AppColors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
                items: _filterController.requestTypes
                    .map((e) => {'id': e, 'name': e.toUpperCase()})
                    .toList(),
                selectedValue: _filterController.selectedRequestType,
                onChanged: (value) {
                    _filterController.selectedRequestType = value.toString();
                },
              ),
              16.height,

              // Status Dropdown
              TitleDropdown(
                title: "Status",
                hintText: "Select status",
                hintTextColor: AppColors.textGreyColor,
                textStyle: AppTextStyle.mediumNormalText.copyWith(
                  color: AppColors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
                items: _filterController.statuses
                    .map((e) =>
                        {'id': e, 'name': e.replaceAll('_', ' ').toUpperCase()})
                    .toList(),
                selectedValue: _filterController.selectedStatus,
                onChanged: (value) {
                    _filterController.selectedStatus = value.toString();
                },
              ),
              20.height,

              // Action Buttons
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
                       
                          _filterController.selectedUser = null;
                          _filterController.selectedPriority = 'all priority';
                          _filterController.selectedRequestType =
                              'all request type';
                          _filterController.selectedStatus = 'all status';
                          _filterController.searchController.clear();
                       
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
                          Map<String, dynamic> filters = {
                            if (_filterController.selectedUserId != null)
                              'user': _filterController.selectedUserId,
                            if (_filterController.selectedPriority != null)
                              'priority': _filterController.selectedPriority,
                            if (_filterController.selectedRequestType != null)
                              'requestType':
                                  _filterController.selectedRequestType,
                            if (_filterController.selectedStatus != null)
                              'status': _filterController.selectedStatus,
                          };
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
  }
}
