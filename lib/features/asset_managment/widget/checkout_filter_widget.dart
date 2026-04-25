import 'package:flutter/material.dart';
import 'package:get/get.dart';
import './user_filter_dropdwoun_widget.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/date_conversion.dart';
import '../../../utils/extension/sized_box_extension.dart';
import '../../../utils/mic/calenadar_helper.dart';
import '../../../utils/themes/app_text_style.dart';
import '../controller/asset_checkout_controller.dart';
import '../controller/asset_filter_controller.dart';

class CheckoutFilterWidget extends StatelessWidget {
  final Function(Map<String, dynamic> filters) onApplyFilters;

  const CheckoutFilterWidget({
    Key? key,
    required this.onApplyFilters,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AssetCheckoutController>(
      builder: (controller) {
        return WillPopScope(
          onWillPop: () async {
            if (MediaQuery.of(context).viewInsets.bottom > 0) {
              FocusScope.of(context).unfocus();
              return false;
            }
            return true;
          },
          child: Container(
            height: MediaQuery.of(context).size.height * 0.72,
            decoration: BoxDecoration(
              color: AppColors.cardBackgroundColor,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(28),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.3),
                  blurRadius: 20,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: SafeArea(
              child: Padding(
                padding:  EdgeInsets.only(
                  left: 20,
                  right: 20,
                  top: 8,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.max,
                  children: [
                    Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 20),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.3),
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
                            _buildAssetTypeFilter(controller),
                            16.height,
                            _buildStatusFilter(controller),
                            16.height,
                            _buildValidFromFilter(controller, context),
                            16.height,
                            _buildValidTillFilter(controller, context),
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
          ),
        );
      },
    );
  }

  Widget _buildHeader(
    BuildContext context,
    AssetCheckoutController controller,
  ) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.parentBgColor.withValues(alpha:0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.filter_alt_rounded,
            color: AppColors.parentBgColor,
            size: 24,
          ),
        ),
        12.width,
        Text(
          'Filter Checkout Requests',
          style: AppTextStyle.mediumHeader.copyWith(
            color: AppColors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const Spacer(),
        IconButton(
          onPressed: () {
            controller.closeCheckoutFilterDropdowns();
            LocalStorageKeyStrings.appNavKey.currentState?.pop();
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
    );
  }

  Widget _buildUserFilter(AssetCheckoutController controller) {
    return GetBuilder<AssetFilterController>(
      id: 'filter_key',
      builder: (filterCtrl) {
        if (!filterCtrl.hasAttemptedLoading && !filterCtrl.isLoadingUsers) {
          filterCtrl.loadUsers();
        }
        return UserFilterDropdownWidget(
          controller: filterCtrl,
          title: 'Select User',
          onOpened: controller.closeCheckoutFilterDropdowns,
          onChanged: (value) {
            // value is the user ID on selection, or empty string on clear
            controller.setUserId(value.isEmpty ? null : value);
          },
        );
        // return _buildFilterSection(
        //   title: 'Select User',
        //   child: filterCtrl.isLoadingUsers
        //       ? Container(
        //           decoration: BoxDecoration(
        //             color: AppColors.backgroundColor,
        //             borderRadius: BorderRadius.circular(12),
        //             border: Border.all(
        //               color: AppColors.textGreyColor.withOpacity(0.3),
        //               width: 1,
        //             ),
        //           ),
        //           child: _buildLoadingState(),
        //         )
        //       : filterCtrl.users.isEmpty
        //           ? Container(
        //               decoration: BoxDecoration(
        //                 color: AppColors.backgroundColor,
        //                 borderRadius: BorderRadius.circular(12),
        //                 border: Border.all(
        //                   color: AppColors.textGreyColor.withOpacity(0.3),
        //                   width: 1,
        //                 ),
        //               ),
        //               child: Column(
        //                 children: [
        //                   _buildEmptyState(),
        //                   10.height,
        //                   OutlinedButton(
        //                     onPressed: () {
        //                       filterCtrl.loadUsers();
        //                     },
        //                     style: OutlinedButton.styleFrom(
        //                       side: BorderSide(color: AppColors.parentBgColor),
        //                       shape: RoundedRectangleBorder(
        //                         borderRadius: BorderRadius.circular(8),
        //                       ),
        //                     ),
        //                     child: Text(
        //                       'Refresh Users',
        //                       style: AppTextStyle.mediumNormalText.copyWith(
        //                         color: AppColors.parentBgColor,
        //                       ),
        //                     ),
        //                   ),
        //                 ],
        //               ),
        //             )
        //           : TitleDropdown(
        //               title: "Select User",
        //               isDence: true,
        //               textStyle: AppTextStyle.largeNormalText
        //                   .copyWith(color: AppColors.white),
        //               items: filterCtrl.users,
        //               selectedValue: controller.selectedUserId,
        //               onChanged: (value) {
        //                 controller.setUserId(value);
        //               },
        //               isTitleRequired: true,
        //               hintTextColor: AppColors.white,
        //               isSearchable: true,
        //               hintText: "Search and select user",
        //             ),
        // );
      },
    );
  }

  Widget _buildAssetTypeFilter(AssetCheckoutController controller) {
    return GetBuilder<AssetCheckoutController>(
      id: 'checkout_filter_update',
      builder: (ctrl) {
        final assetTypes = ctrl.filterAssetTypes;
        final searchText =
            ctrl.assetTypeSearchController.text.trim().toLowerCase();
        final filteredAssetTypes = searchText.isEmpty
            ? assetTypes
            : assetTypes
                .where((item) =>
                    (item['name'] ?? '').toLowerCase().contains(searchText))
                .toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Select Asset Type',
              style: AppTextStyle.mediumNormalText.copyWith(
                color: AppColors.white,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            8.height,
            TextFormField(
              controller: ctrl.assetTypeSearchController,
              onTap: () {
                ctrl.isAssetTypeListVisible = true;
                ctrl.update(['checkout_filter_update']);
              },
              onChanged: (value) {
                ctrl.onAssetTypeFilterSearchChanged(value);
              },
              style: AppTextStyle.mediumNormalText.copyWith(
                color: AppColors.white,
              ),
              decoration: InputDecoration(
                hintText: controller.tempSelectAssetCategoryId == null
                    ? 'select asset type'
                    : controller.getCheckoutAssetTypeNameById(
                          controller.tempSelectAssetCategoryId,
                        ) ??
                        ' select asset type',
                hintStyle: AppTextStyle.mediumNormalText.copyWith(
                  color: AppColors.textGreyColor,
                ),
                fillColor: AppColors.cardBackgroundColor,
                filled: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: AppColors.textGreyColor.withValues(alpha: 0.3),
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: AppColors.textGreyColor.withValues(alpha: 0.3),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: AppColors.parentBgColor,
                  ),
                ),
                suffixIcon: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (ctrl.tempSelectAssetCategoryId != null)
                      IconButton(
                        icon: const Icon(
                          Icons.clear,
                          color: AppColors.white,
                          size: 20,
                        ),
                        onPressed: () {
                          ctrl.setAssetType(null);
                        },
                      ),
                    IconButton(
                      icon: Icon(
                        ctrl.isAssetTypeListVisible
                            ? Icons.keyboard_arrow_up_rounded
                            : Icons.keyboard_arrow_down_rounded,
                        color: AppColors.white,
                      ),
                      onPressed: () {
                        ctrl.isAssetTypeListVisible =
                            !ctrl.isAssetTypeListVisible;
                        ctrl.update(['checkout_filter_update']);
                      },
                    ),
                  ],
                ),
              ),
            ),
            if (ctrl.isAssetTypeListVisible)
              Container(
                constraints: const BoxConstraints(maxHeight: 200),
                margin: const EdgeInsets.only(top: 8),
                decoration: BoxDecoration(
                  color: AppColors.cardBackgroundColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.1),
                  ),
                 
                ),
                child: filteredAssetTypes.isEmpty
                    ? Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          'Data Not Found',
                          style: AppTextStyle.mediumNormalText.copyWith(
                            color: AppColors.textGreyColor,
                          ),
                        ),
                      )
                    : ListView.builder(
                        shrinkWrap: true,
                        padding: EdgeInsets.zero,
                        itemCount: filteredAssetTypes.length,
                        itemBuilder: (context, index) {
                          final item = filteredAssetTypes[index];
                          final isSelected =
                              item['id'] == ctrl.tempSelectAssetCategoryId;
                          return InkWell(
                            onTap: () {
                              ctrl.setAssetType(item['id']);
                              ctrl.isAssetTypeListVisible = false;
                              ctrl.update(['checkout_filter_update']);
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              color: isSelected
                                  ? AppColors.parentBgColor
                                      .withValues(alpha: 0.1)
                                  : AppColors.transparent,
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      item['name'] ?? '',
                                      style: AppTextStyle.mediumNormalText
                                          .copyWith(
                                        color: isSelected
                                            ? AppColors.parentBgColor
                                            : AppColors.white,
                                        fontWeight: isSelected
                                            ? FontWeight.w600
                                            : FontWeight.normal,
                                      ),
                                    ),
                                  ),
                                  if (isSelected)
                                    const Icon(
                                      Icons.check_circle,
                                      color: AppColors.parentBgColor,
                                      size: 20,
                                    ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
          ],
        );
      },
    );
  }



  Widget _buildValidFromFilter(AssetCheckoutController controller, BuildContext context) {
    return GetBuilder<AssetCheckoutController>(
      id: 'date_filter_update',
      builder: (ctrl) {
        return _buildFilterSection(
          title: 'Valid From',
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.cardBackgroundColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.textGreyColor.withValues(alpha:0.3),
                width: 1,
              ),
            ),
            child: ListTile(
              dense: true,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              title: Text(
                ctrl.tempSelectedValidFrom != null
                    ? DateTimeConversion.formatBackendDateWithIST(
                        ctrl.tempSelectedValidFrom!.toString(),
                      )
                    : 'Select Date',
                style: AppTextStyle.largeNormalText.copyWith(
                  color: ctrl.tempSelectedValidFrom != null
                      ? AppColors.white
                      : AppColors.textGreyColor,
                ),
              ),
              trailing: const Icon(
                Icons.calendar_today,
                color: AppColors.textGreyColor,
                size: 20,
              ),
              onTap: () async {
                final DateTime? picked = await CalendarHelper.showCustomCalendar(
                  context: context,
                  initialDate: ctrl.tempSelectedValidFrom ?? DateTime.now(),
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2101),
                  title: 'Select Start Date',
                );
                if (picked != null) {
                  ctrl.setValidFrom(picked);
                }
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatusFilter(AssetCheckoutController controller) {
    return GetBuilder<AssetCheckoutController>(
      id: 'checkout_filter_update',
      builder: (ctrl) {
        final visibleStatuses = ctrl.filterStatuses.where((item) {
          final id = (item['id'] ?? '').trim().toLowerCase();
          final name = (item['name'] ?? '').trim().toLowerCase();
          return id.isNotEmpty &&
              name.isNotEmpty &&
              id != 'select status' &&
              name != 'select status';
        }).toList();

        final selectedStatusName = ctrl.filterStatuses
            .firstWhereOrNull((item) => item['id'] == ctrl.tempSelectedStatus)?['name'];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Status',
              style: AppTextStyle.mediumNormalText.copyWith(
                color: AppColors.white,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            8.height,
            TextFormField(
              readOnly: true,
              onTap: () {
                ctrl.isStatusListVisible = !ctrl.isStatusListVisible;
                ctrl.isAssetTypeListVisible = false;
                ctrl.update(['checkout_filter_update']);
              },
              style: AppTextStyle.mediumNormalText.copyWith(
                color: AppColors.white,
              ),
              decoration: InputDecoration(
                hintText: selectedStatusName ?? 'Select status',
                hintStyle: AppTextStyle.mediumNormalText.copyWith(
                  color: selectedStatusName != null
                      ? AppColors.white
                      : AppColors.textGreyColor,
                ),
                fillColor: AppColors.cardBackgroundColor,
                filled: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: AppColors.textGreyColor.withValues(alpha: 0.3),
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: AppColors.textGreyColor.withValues(alpha: 0.3),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: AppColors.parentBgColor,
                  ),
                ),
                suffixIcon: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (ctrl.tempSelectedStatus != null)
                      IconButton(
                        icon: const Icon(
                          Icons.clear,
                          color: AppColors.white,
                          size: 20,
                        ),
                        onPressed: () {
                          ctrl.setStatus(null);
                        },
                      ),
                    IconButton(
                      icon: Icon(
                        ctrl.isStatusListVisible
                            ? Icons.keyboard_arrow_up_rounded
                            : Icons.keyboard_arrow_down_rounded,
                        color: AppColors.white,
                      ),
                      onPressed: () {
                        ctrl.isStatusListVisible = !ctrl.isStatusListVisible;
                        ctrl.isAssetTypeListVisible = false;
                        ctrl.update(['checkout_filter_update']);
                      },
                    ),
                  ],
                ),
              ),
            ),
            if (ctrl.isStatusListVisible)
              Container(
                constraints: const BoxConstraints(maxHeight: 200),
                margin: const EdgeInsets.only(top: 8),
                decoration: BoxDecoration(
                  color: AppColors.cardBackgroundColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.1),
                  ),
                 
                ),
                child: visibleStatuses.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          'Data Not Found',
                          style: AppTextStyle.mediumNormalText.copyWith(
                            color: AppColors.textGreyColor,
                          ),
                        ),
                      )
                    : ListView.builder(
                        shrinkWrap: true,
                        padding: EdgeInsets.zero,
                        itemCount: visibleStatuses.length,
                        itemBuilder: (context, index) {
                          final item = visibleStatuses[index];
                          final isSelected =
                              item['id'] == ctrl.tempSelectedStatus;
                          return InkWell(
                            onTap: () => ctrl.setStatus(
                              (item['id'] ?? '').isEmpty ? null : item['id'],
                            ),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              color: isSelected
                                  ? AppColors.parentBgColor.withValues(alpha: 0.1)
                                  : AppColors.transparent,
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      item['name'] ?? '',
                                      style: AppTextStyle.mediumNormalText
                                          .copyWith(
                                        color: isSelected
                                            ? AppColors.parentBgColor
                                            : AppColors.white,
                                        fontWeight: isSelected
                                            ? FontWeight.w600
                                            : FontWeight.normal,
                                      ),
                                    ),
                                  ),
                                  if (isSelected)
                                    const Icon(
                                      Icons.check_circle,
                                      color: AppColors.parentBgColor,
                                      size: 20,
                                    ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildValidTillFilter(
    AssetCheckoutController controller,
    BuildContext context,
  ) {
    return GetBuilder<AssetCheckoutController>(
      id: 'date_filter_update',
      builder: (ctrl) {
        return _buildFilterSection(
          title: 'Valid Till',
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.cardBackgroundColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.textGreyColor.withValues(alpha: 0.3),
                width: 1,
              ),
            ),
            child: ListTile(
              dense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 4,
              ),
              title: Text(
                ctrl.tempSelectedValidTill != null
                    ? DateTimeConversion.formatBackendDateWithIST(
                        ctrl.tempSelectedValidTill!.toString(),
                      )
                    : 'Select Date',
                style: AppTextStyle.largeNormalText.copyWith(
                  color: ctrl.tempSelectedValidTill != null
                      ? AppColors.white
                      : AppColors.textGreyColor,
                ),
              ),
              trailing: const Icon(
                Icons.calendar_today,
                color: AppColors.textGreyColor,
                size: 20,
              ),
              onTap: () async {
                final DateTime? picked =
                    await CalendarHelper.showCustomCalendar(
                  context: context,
                  initialDate: ctrl.tempSelectedValidTill ??
                      ctrl.tempSelectedValidFrom ??
                      DateTime.now(),
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2101),
                  title: 'Select End Date',
                );
                if (picked != null) {
                  ctrl.setValidTill(picked);
                }
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildFilterSection({
    required String title,
    required Widget child,
  }) {
    if (title.trim().isEmpty) {
      return child;
    }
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
    AssetCheckoutController controller,
  ) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () async {
              controller.markCheckoutFilterSheetApplied();
              final filters = controller.getCheckoutFilters();
              await Future.sync(() => onApplyFilters(filters));
              LocalStorageKeyStrings.appNavKey.currentState?.pop();
            },
            icon: const Icon(Icons.save, color: AppColors.white),
            label: const Text('Apply', style: TextStyle(color: AppColors.white)),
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
              controller.markCheckoutFilterSheetCleared();
              controller.clearAllCheckoutFilters();
            },
            icon: const Icon(Icons.close, color: AppColors.white),
            label: const Text(
              'Clear All',
              style: TextStyle(color: AppColors.white),
            ),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: AppColors.textGreyColor),
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
