import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controller/asset_checkout_controller.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/hc_normal_appbar_widget.dart';
import '../../../utils/widgets/data_not_found/data_not_found_button_widget.dart';
import '../../notice_board/widget/search_widget.dart';
import '../../../utils/extension/sized_box_extension.dart';
import 'package:go_router/go_router.dart';
import '../../../utils/navigation/app_routes.dart';
import '../../../utils/pagination/pagination_widget.dart';
import '../../bottom_nav_bar/bottom_nav_bar_controller.dart';
import '../widget/asset_check_in_out_card.dart';
import '../widget/asset_log_card.dart';
import '../widget/asset_check_in_out_filter_widget.dart';
import '../widget/asset_draggable_filter_fad.dart';
import '../controller/asset_draaggable_fab_controller.dart';
import '../../leave/widget/table_calender_range_widget.dart';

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
              // BackgroundImageWidget(
              //   mobileHeightFactor: 0.25,
              //   webHeight: 0.2,
              //   imagePath: AppImages.dashboardScreenBgImage,
              // ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(top: 0, right: 10, left: 10),
            child: Column(
              children: [
                HcNormalAppbarWidget(
                  title: "Daily Asset Check In/Out",
                  textColor: AppColors.white,
                ),
                20.height,
                if (tabCount > 1)
                  Builder(
                    builder: (context) {
                      final tabController =
                          DefaultTabController.of(context);

                      return                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: AppColors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: TabBar(
                        onTap: (index) => controller.changeCheckInOutTab(index),
                        padding: EdgeInsets.zero,
                        labelPadding: const EdgeInsets.symmetric(horizontal: 5),
                        isScrollable: false,
                        indicatorSize: TabBarIndicatorSize.tab,
                        indicator: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        labelColor: AppColors.parentBgColor,
                        unselectedLabelColor: AppColors.white,
                        labelStyle: AppTextStyle.mediumHeader.copyWith(fontSize: 13, fontWeight: FontWeight.bold),
                        unselectedLabelStyle: AppTextStyle.mediumHeader.copyWith(fontSize: 13),
                        dividerColor: Colors.transparent,
                        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
                        tabs: [
                          if (hasCheckInOutPermission)
                            Tab(
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                margin: const EdgeInsets.symmetric(horizontal: 3),
                                child: const Center(child: Text("Check In/Out")),
                              ),
                            ),
                          if (hasActivityLogPermission)
                            Tab(
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                margin: const EdgeInsets.symmetric(horizontal: 3),
                                child: const Center(child: Text("Logs")),
                              ),
                            ),
                        ],
                    ),
                  );
                },
              ),
                if (tabCount > 1) 10.height,
                GetBuilder<AssetCheckoutController>(
                  id: controller.assetCheckoutKey,
                  builder: (ctrl) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 0),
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
   
      ),
    
   );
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
              padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 5),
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
