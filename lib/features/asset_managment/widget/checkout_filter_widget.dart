import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:office_book_app/features/asset_managment/widget/user_filter_dropdwoun_widget.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/extension/sized_box_extension.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/title_dropdown_widget/title_dropdown.dart';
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
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 20),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha:0.3),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  
                  _buildHeader(context),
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
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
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
          onPressed: () => LocalStorageKeyStrings.appNavKey.currentState?.pop(),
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
        if (ctrl.isLoadingFilters && ctrl.filterAssetTypes.isEmpty) {
          return _buildFilterSection(
            title: 'Asset Types',
            child: _buildLoadingState('Loading types...'),
          );
        }

        final assetTypes = ctrl.filterAssetTypes;
        String? validSelectedValue = controller.tempSelectAssetCategoryId;
        
        return _buildFilterSection(
          title: 'Asset Types',
          child: assetTypes.isEmpty && !ctrl.isLoadingFilters
              ? Container(
                  decoration: BoxDecoration(
                    color: AppColors.backgroundColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.textGreyColor.withValues(alpha:0.3),
                      width: 1,
                    ),
                  ),
                  child: _buildEmptyState(),
                )
              : TitleDropdown(
                  title: "Select Asset Type",
                  isDence: true,
                  textStyle: AppTextStyle.largeNormalText
                      .copyWith(color: AppColors.white),
                  items: assetTypes,
                  selectedValue: validSelectedValue,
                  onChanged: (value) {
                    controller.setAssetType(value);
                  },
                  isTitleRequired: true,
                  hintTextColor: AppColors.white,
                  isSearchable: true,
                  hintText: "Search and select asset type",
                ),
        );
      },
    );
  }



  Widget _buildStatusFilter(AssetCheckoutController controller) {
    return GetBuilder<AssetCheckoutController>(
      id: 'checkout_filter_update',
      builder: (ctrl) {
        if (ctrl.isLoadingFilters && ctrl.filterStatuses.isEmpty) {
          return _buildFilterSection(
            title: 'Status',
            child: _buildLoadingState('Loading statuses...'),
          );
        }

        final statuses = ctrl.filterStatuses;
        String? validSelectedValue = controller.tempSelectedStatus;
        
        return _buildFilterSection(
          title: 'Status',
          child: statuses.isEmpty && !ctrl.isLoadingFilters
              ? Container(
                  decoration: BoxDecoration(
                    color: AppColors.backgroundColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.textGreyColor.withValues(alpha:0.3),
                      width: 1,
                    ),
                  ),
                  child: _buildEmptyState(),
                )
              : TitleDropdown(
                  title: "Select Status",
                  isDence: true,
                  textStyle: AppTextStyle.largeNormalText
                      .copyWith(color: AppColors.white),
                  items: statuses,
                  selectedValue: validSelectedValue,
                  onChanged: (value) {
                    controller.setStatus(value);
                  },
                  isTitleRequired: true,
                  hintTextColor: AppColors.white,
                  isSearchable: true,
                  hintText: "Search and select status",
                ),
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
              color: AppColors.backgroundColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.textGreyColor.withValues(alpha:0.3),
                width: 1,
              ),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              title: Text(
                ctrl.tempSelectedValidFrom != null
                    ? DateFormat('MMM dd, yyyy').format(ctrl.tempSelectedValidFrom!)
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
                final DateTime? picked = await showDatePicker(
                  context: context,
                  initialDate: ctrl.tempSelectedValidFrom ?? DateTime.now(),
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2101),
                  builder: (BuildContext datePickerContext, Widget? child) {
                    return Theme(
                      data: ThemeData.light().copyWith(
                        colorScheme: const ColorScheme.light(
                          primary: AppColors.parentBgColor,
                          onPrimary: Colors.white,
                          surface: Colors.white,
                          onSurface: Colors.black,
                        ),
                      ),
                      child: child!,
                    );
                  },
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

  Widget _buildValidTillFilter(AssetCheckoutController controller, BuildContext context) {
    return GetBuilder<AssetCheckoutController>(
      id: 'date_filter_update',
      builder: (ctrl) {
        return _buildFilterSection(
          title: 'Valid Till',
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.backgroundColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.textGreyColor.withValues(alpha:0.3),
                width: 1,
              ),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              title: Text(
                ctrl.tempSelectedValidTill != null
                    ? DateFormat('MMM dd, yyyy').format(ctrl.tempSelectedValidTill!)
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
                final DateTime? picked = await showDatePicker(
                  context: context,
                  initialDate: ctrl.tempSelectedValidTill ?? DateTime.now(),
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2101),
                  builder: (BuildContext datePickerContext, Widget? child) {
                    return Theme(
                      data: ThemeData.light().copyWith(
                        colorScheme: const ColorScheme.light(
                          primary: AppColors.parentBgColor,
                          onPrimary: Colors.white,
                          surface: Colors.white,
                          onSurface: Colors.black,
                        ),
                      ),
                      child: child!,
                    );
                  },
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

  Widget _buildLoadingState(String message) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: [
          const SizedBox(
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
            message,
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
        'No data found',
        style: AppTextStyle.mediumNormalText.copyWith(
          color: AppColors.textGreyColor,
        ),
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
    AssetCheckoutController controller,
  ) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              backgroundColor: Colors.transparent,
              side: const BorderSide(color: AppColors.redColor),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            onPressed: () {
              controller.clearAllCheckoutFilters();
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
                  color: AppColors.parentBgColor.withValues(alpha:0.4),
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
                final filters = controller.getCheckoutFilters();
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