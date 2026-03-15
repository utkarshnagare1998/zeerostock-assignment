import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/features/asset_managment/controller/asset_checkout_controller.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/constants/app_images.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';
import 'package:office_book_app/utils/widgets/backgourn_image_widget.dart';
import 'package:office_book_app/utils/widgets/hc_normal_appbar_widget.dart';
import 'package:office_book_app/utils/widgets/data_not_found/data_not_found_button_widget.dart';
import 'package:office_book_app/features/notice_board/widget/search_widget.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:go_router/go_router.dart';
import 'package:office_book_app/utils/navigation/app_routes.dart';
import 'package:office_book_app/utils/pagination/pagination_widget.dart';
import 'package:office_book_app/features/bottom_nav_bar/bottom_nav_bar_controller.dart';
import '../widget/asset_check_in_out_card.dart';
import '../widget/asset_log_card.dart';
import '../widget/asset_check_in_out_filter_widget.dart';
import '../widget/asset_draggable_filter_fad.dart';
import '../controller/asset_draaggable_fab_controller.dart';
import 'package:office_book_app/features/leave/widget/table_calender_range_widget.dart';

class AssetCheckoutInOutScreen extends StatelessWidget {
  const AssetCheckoutInOutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AssetCheckoutController>();
    final bottomNavBarController = Get.find<BottomNavBarController>();
    final bool hasCheckInOutPermission = bottomNavBarController.hasPermissionAction('ASCH', 'check_in_out') || 
        bottomNavBarController.hasPermissionAction('ASCH', 'daily_checkout');
    final bool hasActivityLogPermission = bottomNavBarController.hasPermissionAction('ASCH', 'activity_logs');

    final int tabCount = (hasCheckInOutPermission ? 1 : 0) + (hasActivityLogPermission ? 1 : 0);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (hasCheckInOutPermission && controller.approvedCheckoutList.isEmpty) {
        controller.getApprovedCheckoutsDetails();
      } else if (!hasCheckInOutPermission && hasActivityLogPermission) {
        controller.checkInOutTabIndex = 1;
        if (controller.assetLogsList.isEmpty) {
          controller.getAssetInOutLogs();
        }
      }
    });

    final double screenHeight = MediaQuery.of(context).size.height;
    final double headerHeight = screenHeight * 0.17;

    return DefaultTabController(
        length: tabCount,
        child: PopScope(
          canPop: true,
          onPopInvoked: (didPop) {
            if (!didPop) return;
            controller.clearExpansionStates();
            controller.clearCheckInOutFilters();
            controller.getApprovedCheckoutsDetails();
          },
          child: Scaffold(
            backgroundColor: AppColors.backgroundColor,
            body: Stack(
              children: [
                const Column(
                  children: [
                    BackgroundImageWidget(
                      mobileHeightFactor: 0.25,
                      webHeight: 0.2,
                      imagePath: AppImages.dashboardScreenBgImage,
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 45, right: 10, left: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      HcNormalAppbarWidget(
                        title: "Daily Asset Check In/Out",
                        textColor: AppColors.white,
                      ),
                      SizedBox(height: headerHeight - 20),
                      GetBuilder<AssetCheckoutController>(
                        id: controller.assetCheckoutKey,
                        builder: (ctrl) {
                          return Padding(
                        
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: SearchTextField(
                          controller: (hasCheckInOutPermission && ctrl.checkInOutTabIndex == 0) 
                                  ? ctrl.checkInOutSearchController
                                  : ctrl.logSearchController,
                          hintText: (hasCheckInOutPermission && ctrl.checkInOutTabIndex == 0) 
                                  ? 'Search Check In/Out...'
                                  : 'Search Logs...',
                          onChanged: (hasCheckInOutPermission && ctrl.checkInOutTabIndex == 0) 
                                  ? ctrl.onCheckInOutSearchChanged
                                  : ctrl.onLogSearchChanged,
                            ),
                          );
                        },
                      ),
                      10.height,
                      if (tabCount > 1)
                        Builder(
                          builder: (context) {
                            final tabController =
                                DefaultTabController.of(context);

                            return TabBar(
                              onTap: (index) => controller.changeCheckInOutTab(index),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 5, vertical: 3),
                              labelPadding:
                                  const EdgeInsets.symmetric(horizontal: 5),
                              isScrollable: false,
                              indicatorSize: TabBarIndicatorSize.tab,
                              indicator: BoxDecoration(
                                color: AppColors.parentBgColor,
                                borderRadius: BorderRadius.circular(22),
                              ),
                          indicatorPadding: const EdgeInsets.symmetric(horizontal: 5),
                              labelColor: AppColors.white,
                          unselectedLabelColor: AppColors.white.withValues(alpha:0.75),
                          labelStyle: AppTextStyle.mediumHeader.copyWith(fontSize: 13),
                          unselectedLabelStyle: AppTextStyle.mediumHeader.copyWith(fontSize: 13),
                              dividerColor: Colors.transparent,
                          overlayColor: const MaterialStatePropertyAll(Colors.transparent),
                              tabs: [
                                if (hasCheckInOutPermission)
                                  Tab(
                                    child: AnimatedBuilder(
                                      animation: tabController.animation!,
                                      builder: (context, child) {
                                    final isSelected = tabController.index == 0;
                                        return Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                      margin: const EdgeInsets.symmetric(horizontal: 3),
                                          decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(22),
                                            border: Border.all(
                                              width: 1.5,
                                          color: isSelected ? AppColors.parentBgColor : AppColors.textGreyColor,
                                            ),
                                          ),
                                      child: const Center(child: Text("Check In/Out")),
                                        );
                                      },
                                    ),
                                  ),
                                if (hasActivityLogPermission)
                                  Tab(
                                    child: AnimatedBuilder(
                                      animation: tabController.animation!,
                                      builder: (context, child) {
                                        final isSelected =
                                            (hasCheckInOutPermission &&
                                                    tabController.index == 1) ||
                                                (!hasCheckInOutPermission &&
                                                    tabController.index == 0);
                                        return Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                      margin: const EdgeInsets.symmetric(horizontal: 3),
                                          decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(22),
                                            border: Border.all(
                                              width: 1.5,
                                          color: isSelected ? AppColors.parentBgColor : AppColors.textGreyColor,
                                            ),
                                          ),
                                      child: const Center(child: Text("Activity Logs")),
                                        );
                                      },
                                    ),
                                  ),
                              ],
                            );
                          },
                        ),
                      10.height,
                      Expanded(
                        child: TabBarView(
                          children: [
                            if (hasCheckInOutPermission)
                              _buildCheckInOutTab(controller),
                            if (hasActivityLogPermission)
                              _buildAssetLogsTab(context, controller),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                GetBuilder<AssetCheckoutController>(
                  id: controller.assetCheckoutKey,
                  builder: (ctrl) {
                    if (!hasCheckInOutPermission ||
                        ctrl.checkInOutTabIndex != 0) {
                      return const SizedBox.shrink();
                    }

                    if (!Get.isRegistered<AssetDraggableFabController>()) {
                      Get.put(AssetDraggableFabController());
                    }

                    int filterCount = ctrl.selectedCheckInOutAssetCategoryIds.length;

                    return AssetDraggableFilterFab(
                      filterCount: filterCount,
                      onTap: () {
                        FocusScope.of(context).requestFocus(FocusNode());
                        ctrl.initCheckInOutTempFilters();
                        ctrl.fetchFilterDropdownData();
                        showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          backgroundColor: Colors.transparent,
                      builder: (context) => const AssetCheckInOutFilterWidget(),
                        );
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        ));
  }
  

  Widget _buildCheckInOutTab(AssetCheckoutController controller) {
    return GetBuilder<AssetCheckoutController>(
      id: controller.assetCheckoutKey,
      builder: (ctrl) {
        if (ctrl.isLoadingApprovedCheckouts && ctrl.approvedCheckoutList.isEmpty) {
          return const Center(child: CircularProgressIndicator(color: AppColors.parentBgColor));
        }

        return RefreshIndicator.adaptive(
          onRefresh: () async {
            await ctrl.getApprovedCheckoutsDetails();
          },
          child: PaginationWidget(
            totalRecords: ctrl.totalApprovedCheckouts,
            itemCount: ctrl.approvedCheckoutList.length,
            pageSize: 10,
            maxExtent: 100,
            fetchData: (page, pageSize) => ctrl.getApprovedCheckoutsDetails(
              page: page,
              limit: pageSize,
            ),
            noResultFound: const SingleChildScrollView(
              child: DataNotFoundButtonWidget(
                title: "No data found",
                buttonActive: false,
              ),
            ),
            shimmer: const Center(
              child: SizedBox(
                height: 60,
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: CircularProgressIndicator(color: AppColors.parentBgColor),
                ),
              ),
            ),
            itemBuilder: (context, index) {
              final item = ctrl.approvedCheckoutList[index];
              return InkWell(
                onTap: () async {
                  await context.push(AppRoutes.userAssetCheckInOutLogs, extra: {
                    'userId': item.userId,
                    'userName': [item.user.firstName , item.user.middleName?.toString() ?? '', item.user.lastName ].where((e) => e.isNotEmpty).join(' '),
                  });
                  ctrl.clearCheckInOutFilters();
                  await ctrl.getApprovedCheckoutsDetails();
                },
                child: AssetCheckInOutCard(item: item),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildAssetLogsTab(BuildContext context, AssetCheckoutController controller) {
    return Column(
      children: [
        GetBuilder<AssetCheckoutController>(
          id: controller.assetCheckoutKey,
          builder: (ctrl) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.bottomBarBackColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.white.withValues(alpha:0.1),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () {
                                FocusScope.of(context).requestFocus(FocusNode());
                                ShowCalenderRageSheet.showCalenderRangeBottomSheet(
                                  startDate: ctrl.selectedLogDate,
                                  endDate: ctrl.selectedLogEndDate,
                                  onDateRangeSelected: (start, end) {
                                    ctrl.onLogRangeSelected(start, end);
                                  },
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                color: Colors.transparent,
                                child: Row(
                                  children: [
                                    const Icon(Icons.calendar_today, color: AppColors.textGreyColor, size: 20),
                                    10.width,
                                    Expanded(
                                      child: Text(
                                        ctrl.logDateController.text.isNotEmpty
                                            ? ctrl.logDateController.text
                                            : "Filter by Date Range",
                                        style: AppTextStyle.mediumNormalText.copyWith(
                                          color: AppColors.textGreyColor,
                                          fontSize: 14,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          if (ctrl.logDateController.text.isNotEmpty)
                            IconButton(
                              onPressed: ctrl.clearLogDate,
                              icon: const Icon(Icons.close, color: AppColors.textGreyColor, size: 18),
                              visualDensity: VisualDensity.compact,
                              padding: EdgeInsets.zero,
                            ),
                          GestureDetector(
                            onTap: () {
                              FocusScope.of(context).requestFocus(FocusNode());
                              ShowCalenderRageSheet.showCalenderRangeBottomSheet(
                                startDate: ctrl.selectedLogDate,
                                endDate: ctrl.selectedLogEndDate,
                                onDateRangeSelected: (start, end) {
                                  ctrl.onLogRangeSelected(start, end);
                                },
                              );
                            },
                            child: const Padding(
                              padding: EdgeInsets.only(right: 12.0),
                              child: Icon(Icons.arrow_drop_down,
                                  color: AppColors.textGreyColor),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        11.height,
        Expanded(
          child: GetBuilder<AssetCheckoutController>(
            id: controller.assetCheckoutKey,
            builder: (ctrl) {
              if (ctrl.isLoadingAssetLogs && ctrl.assetLogsList.isEmpty) {
                return const Center(child: CircularProgressIndicator(color: AppColors.parentBgColor));
              }

              return RefreshIndicator.adaptive(
                onRefresh: () async {
                  await ctrl.getAssetInOutLogs();
                },
                child: PaginationWidget(
                  totalRecords: ctrl.totalAssetLogs,
                  itemCount: ctrl.assetLogsList.length,
                  pageSize: 10,
                  maxExtent: 100,
                  fetchData: (page, pageSize) => ctrl.getAssetInOutLogs(
                    page: page,
                    limit: pageSize,
                  ),
                  noResultFound: const SingleChildScrollView(
                    child: DataNotFoundButtonWidget(
                      title: "No logs found",
                      buttonActive: false,
                    ),
                  ),
                  shimmer: const Center(
                    child: SizedBox(
                      height: 60,
                      child: Padding(
                        padding: EdgeInsets.all(16.0),
                        child: CircularProgressIndicator(color: AppColors.parentBgColor),
                      ),
                    ),
                  ),
                  itemBuilder: (context, index) {
                    final item = ctrl.assetLogsList[index];
                    return AssetLogCard(item: item);
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
