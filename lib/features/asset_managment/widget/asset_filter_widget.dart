import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/features/asset_managment/controller/asset_filter_controller.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/extension/sized_box_extension.dart';
import '../../../utils/themes/app_text_style.dart';

class AssetFilterWidget extends StatelessWidget {
  final Function(Map<String, dynamic> filters) onApplyFilters;
  
  const AssetFilterWidget({
    Key? key,
    required this.onApplyFilters,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AssetFilterController>(
      init: AssetFilterController(),
      builder: (controller) {
        return Container(
          decoration: BoxDecoration(
            color: AppColors.cardBackgroundColor,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(28),
            ),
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
                  Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 20),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  
                  _buildHeader(context, controller),
                  20.height,
                  
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          _buildUserFilter(controller),
                          16.height,
                          _buildPriorityFilter(controller),
                          16.height,
                          _buildRequestTypeFilter(controller),
                          16.height,
                          _buildStatusFilter(controller),
                        ],
                      ),
                    ),
                  ),
                  
                  20.height,
                  
                  _buildActionButtons(context, controller),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, AssetFilterController controller) {
    return Row(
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
          'Filter Requests',
          style: AppTextStyle.mediumHeader.copyWith(
            color: AppColors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const Spacer(),
        IconButton(
          onPressed: () => LocalStorageKeyStrings.appNavKey.currentState?.pop(),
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
    );
  }

  Widget _buildUserFilter(AssetFilterController controller) {
    return GetBuilder<AssetFilterController>(
      id: controller.filterKey,
      builder: (ctrl) {
        return _buildFilterSection(
          title: 'Select User',
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.backgroundColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.textGreyColor.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: ctrl.isLoadingUsers
                ? _buildLoadingState()
                : ctrl.users.isEmpty
                    ? _buildEmptyState()
                    : _buildUserDropdown(ctrl),
          ),
        );
      },
    );
  }
  
  Widget _buildLoadingState() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: [
          SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(
                AppColors.parentBgColor,
              ),
            ),
          ),
          16.width,
          Text(
            'Loading users...',
            style: AppTextStyle.mediumNormalText.copyWith(
              color: AppColors.textGreyColor,
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Text(
        'No users found',
        style: AppTextStyle.mediumNormalText.copyWith(
          color: AppColors.textGreyColor,
        ),
      ),
    );
  }

  Widget _buildUserDropdown(AssetFilterController controller) {
    return DropdownButtonFormField<String>(
      decoration: InputDecoration(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: InputBorder.none,
        hintText: 'Select user',
        hintStyle: AppTextStyle.mediumNormalText.copyWith(
          color: AppColors.textGreyColor,
        ),
      ),
      dropdownColor: AppColors.cardBackgroundColor,
      value: controller.selectedUserId,
      isExpanded: true,
      icon: Icon(
        Icons.keyboard_arrow_down_rounded,
        color: AppColors.white,
      ),
      items: controller.users.map((user) {
        return DropdownMenuItem<String>(
          value: user['id'],
          child: Text(
            user['name'] ?? 'Unknown',
            style: AppTextStyle.mediumNormalText.copyWith(
              color: AppColors.white,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        );
      }).toList(),
      onChanged: (value) => controller.setUserId(value),
      selectedItemBuilder: (context) {
        return controller.users.map((user) {
          return Align(
            alignment: Alignment.centerLeft,
            child: Text(
              user['name'] ?? 'Unknown',
              style: AppTextStyle.mediumNormalText.copyWith(
                color: AppColors.white,
                fontWeight: FontWeight.w500,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          );
        }).toList();
      },
    );
  }

  Widget _buildPriorityFilter(AssetFilterController controller) {
    return GetBuilder<AssetFilterController>(
      id: controller.filterKey,
      builder: (ctrl) {
        return _buildFilterSection(
          title: 'Priority',
          child: _buildDropdown(
            value: ctrl.selectedPriority,
            hint: 'Select priority',
            items: ctrl.priorities,
            onChanged: (value) => ctrl.setPriority(value),
            displayText: (item) => item.toUpperCase(),
          ),
        );
      },
    );
  }

  Widget _buildRequestTypeFilter(AssetFilterController controller) {
    return GetBuilder<AssetFilterController>(
      id: controller.filterKey,
      builder: (ctrl) {
        return _buildFilterSection(
          title: 'Request Type',
          child: _buildDropdown(
            value: ctrl.selectedRequestType,
            hint: 'Select request type',
            items: ctrl.requestTypes,
            onChanged: (value) => ctrl.setRequestType(value),
            displayText: (item) => item.toUpperCase(),
          ),
        );
      },
    );
  }

  Widget _buildStatusFilter(AssetFilterController controller) {
    return GetBuilder<AssetFilterController>(
      id: controller.filterKey,
      builder: (ctrl) {
        return _buildFilterSection(
          title: 'Status',
          child: _buildDropdown(
            value: ctrl.selectedStatus,
            hint: 'Select status',
            items: ctrl.statuses,
            onChanged: (value) => ctrl.setStatus(value),
            displayText: (item) => item.replaceAll('_', ' ').toUpperCase(),
          ),
        );
      },
    );
  }
  
  Widget _buildDropdown({
    required String? value,
    required String hint,
    required List<String> items,
    required Function(String?) onChanged,
    required String Function(String) displayText,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.backgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.textGreyColor.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: DropdownButtonFormField<String>(
        decoration: InputDecoration(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
          border: InputBorder.none,
          hintText: hint,
          hintStyle: AppTextStyle.mediumNormalText.copyWith(
            color: AppColors.textGreyColor,
          ),
        ),
        dropdownColor: AppColors.cardBackgroundColor,
        value: value,
        isExpanded: true,
        icon: Icon(
          Icons.keyboard_arrow_down_rounded,
          color: AppColors.white,
        ),
        items: items.map((item) {
          return DropdownMenuItem<String>(
            value: item,
            child: Text(
              displayText(item),
              style: AppTextStyle.mediumNormalText.copyWith(
                color: AppColors.white,
              ),
            ),
          );
        }).toList(),
        onChanged: onChanged,
        selectedItemBuilder: (context) {
          return items.map((item) {
            return Align(
              alignment: Alignment.centerLeft,
              child: Text(
                displayText(item),
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: AppColors.white,
                  fontWeight: FontWeight.w500,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            );
          }).toList();
        },
      ),
    );
  }
  
  Widget _buildFilterSection({
    required String title,
    required Widget child,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTextStyle.mediumNormalText.copyWith(
            color: AppColors.white,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
        8.height,
        child,
      ],
    );
  }
  
  Widget _buildActionButtons(
    BuildContext context,
    AssetFilterController controller,
  ) {
    return Row(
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
              controller.clearAllFilters();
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
                final filters = controller.getFilters();
                onApplyFilters(filters);
                Navigator.pop(context);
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
    );
  }
}
