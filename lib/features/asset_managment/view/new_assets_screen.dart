// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:office_book_app/features/asset_managment/controller/asset_checkout_controller.dart';
import 'package:office_book_app/features/asset_managment/widget/checkout_details_screen.dart';
import 'package:office_book_app/features/notice_board/widget/search_widget.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/constants/app_images.dart';
import '../../../../utils/logger_service.dart';
import '../../../../utils/pagination/pagination_widget.dart';
import '../../../../utils/widgets/backgourn_image_widget.dart';
import '../../../../utils/widgets/buttons/primary_elevated_button.dart';
import '../../../../utils/widgets/custom_drawer_widget.dart';
import '../../../../utils/widgets/data_not_found/data_not_found_button_widget.dart';
import '../../../../utils/widgets/footer_widget.dart';
import '../../../../features/bottom_nav_bar/bottom_nav_bar_controller.dart';
import '../../../../utils/widgets/user_header_widget.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/navigation/app_routes.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/loader/show_loading_dialog.dart';
import '../../bottom_nav_bar/bottom_navigation_handler.dart';
import '../controller/new_assets_controller.dart';
import '../widget/add_asset_checkout_card.dart';
import '../widget/add_new_asset_card.dart';
import '../widget/asset_request_details_dialog.dart';
import 'asset_request_details_screen.dart';

class NewAssetsScreen extends StatefulWidget with BackNavigationHandler {
  const NewAssetsScreen({super.key});

  @override
  State<NewAssetsScreen> createState() => _NewAssetsScreenState();
}

class _NewAssetsScreenState extends State<NewAssetsScreen>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
  bool assetPermissions = false;
  bool checkoutPermissions = false;
  late TabController _tabController;
  int? _previousTabIndex;

  @override
  void initState() {
    super.initState();
    final BottomNavBarController bottomNavController =
        Get.find<BottomNavBarController>();
    assetPermissions = bottomNavController.hasPermissionAction('MAR', 'read');
    checkoutPermissions =
        bottomNavController.hasPermissionAction('ASCH', 'read');

    int tabCount = 0;
    if (assetPermissions) tabCount++;
    if (checkoutPermissions) tabCount++;

    _tabController =
        TabController(length: tabCount > 0 ? tabCount : 1, vsync: this);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final NewAssetsController controller = Get.find<NewAssetsController>();
      final AssetCheckoutController checkoutController =
          Get.find<AssetCheckoutController>();

      // Clear controllers on first entry
      controller.searchController.clear();
      checkoutController.searchController.clear();

      if (!controller.initialLoaded) {
        if (assetPermissions) {
          controller.getAllAssetCategories();
        } else if (checkoutPermissions) {
          checkoutController.refreshData();
        }
      }
    });

    _tabController.addListener(() {
      if (_previousTabIndex != _tabController.index) {
        // Clear both tab controllers' search queries when switching
        final NewAssetsController controller = Get.find<NewAssetsController>();
        final AssetCheckoutController checkoutController =
            Get.find<AssetCheckoutController>();

        controller.searchController.clear();
        checkoutController.searchController.clear();

        int currentIndex = _tabController.index;
        if (assetPermissions && checkoutPermissions) {
          if (currentIndex == 0) {
            controller.getAllAssetCategories();
          } else {
            checkoutController.refreshData();
          }
        } else if (assetPermissions) {
          controller.getAllAssetCategories();
        } else if (checkoutPermissions) {
          checkoutController.refreshData();
        }
      }
      _previousTabIndex = _tabController.index;
      setState(() {});
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final NewAssetsController controller = Get.find<NewAssetsController>();
    final AssetCheckoutController checkoutController =
        Get.find<AssetCheckoutController>();

    final BottomNavBarController bottomNavController =
        Get.find<BottomNavBarController>();

    final List<Tab> tabs = [];

    if (assetPermissions) {
      tabs.add(
        Tab(
          child: Text(
            'Asset Requests',
            style: AppTextStyle.mediumNormalText.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.white,
            ),
          ),
        ),
      );
    }

    if (checkoutPermissions) {
      tabs.add(
        Tab(
          child: Text(
            'Checkout Requests',
            style: AppTextStyle.mediumNormalText.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.white,
            ),
          ),
        ),
      );
    }

    bool isAssetActive = false;
    if (assetPermissions && checkoutPermissions) {
      isAssetActive = _tabController.index == 0;
    } else if (assetPermissions) {
      isAssetActive = true;
    } else {
      isAssetActive = false;
    }


    return PopScope(
      canPop: false,
      onPopInvoked: (bool didPop) async {
        LoggerService.log(
            "=== ASSET MANAGEMENT SCREEN: PopScope onPopInvoked triggered, didPop: $didPop ===");

        if (didPop) {
          return;
        }

        bool shouldExit = await widget.handleBackPress(context);
        LoggerService.log(
            "=== ASSET MANAGEMENT SCREEN: handleBackPress returned: $shouldExit ===");

        if (shouldExit && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        key: scaffoldKey,
        drawer: const CustomDrawer(),
        backgroundColor: AppColors.backgroundColor,
        body: Stack(
          children: [
            Column(
              children: [
                const BackgroundImageWidget(
                  mobileHeightFactor: 0.25,
                  webHeight: 0.2,
                  imagePath: AppImages.dashboardScreenBgImage,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: SearchTextField(
                    controller: isAssetActive
                        ? controller.searchController
                        : checkoutController.searchController,
                    hintText: isAssetActive
                        ? 'Search Asset Requests...'
                        : 'Search Checkout Requests...',
                    onChanged: isAssetActive
                        ? controller.onSearchChanged
                        : checkoutController.onSearchChanged,
                  ),
                ),
                10.height,
                if (tabs.length > 1)
                  Container(
                    margin: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(
                      color: AppColors.backgroundColor,
                      borderRadius: BorderRadius.circular(25),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.3),
                          spreadRadius: 1,
                          blurRadius: 5,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: TabBar(
                      controller: _tabController,
                      indicator: BoxDecoration(
                        borderRadius: BorderRadius.circular(25),
                        color: AppColors.parentBgColor,
                      ),
                      labelColor: AppColors.white,
                      unselectedLabelColor: AppColors.parentBgColor,
                      indicatorSize: TabBarIndicatorSize.tab,
                      dividerColor: Colors.transparent,
                      tabs: tabs,
                    ),
                  )
                else if (tabs.length == 1)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 15),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        assetPermissions ? "Asset Requests" : "Checkout Requests",
                        style: AppTextStyle.mediumHeader.copyWith(
                          fontSize: 18,
                          color: AppColors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                // TabBarView
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      if (assetPermissions)
                        _buildAssetRequestTab(controller, bottomNavController),
                      if (checkoutPermissions)
                        _buildCheckoutRequestTab(
                            checkoutController, controller, bottomNavController),
                    ],
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.only(left: 20.0, bottom: 20),
                  child: FooterWidget(
                    getStart: false,
                    isLast: true,
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  UserHeaderWidget(
                    scaffoldKey: scaffoldKey,
                  ),
                  20.height,
                  12.height,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAssetRequestTab(NewAssetsController controller , BottomNavBarController bottomNavController) {
     final bool canManageAssets = bottomNavController
                              .hasPermissionAction('MAR', 'create');
    return Padding(
      padding: const EdgeInsets.only(left: 20.0, right: 20.0, top: 5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          12.width,
          canManageAssets
              ? PrimaryElevatedButton(
                  label: "Raise Request",
            onPressed: 
            () async {
                    LocalStorageKeyStrings.appNavKey.currentContext
                        ?.push(AppRoutes.assignAssetScreen);
                    controller.getAssetsNames(
                        controller.currentPage, controller.pageAssetSize,
                        isRefresh: true);
                  },
            
                  buttonColor: AppColors.parentBgColor,
                  fontSize: 14,
                  borderRadius: 12,
                  iconPath: AppImages.coreArrowRight,
                  showIcon: true,
                )
              : const SizedBox.shrink(),
          10.height,
          Expanded(
            child: RefreshIndicator.adaptive(
              color: AppColors.parentBgColor,
              backgroundColor: AppColors.cardBackgroundColor,
              onRefresh: () async {
                await controller.refreshData();
              },
              child: GetBuilder<NewAssetsController>(
                id: controller.assetRequestKey,
                builder: (_) {
                  if (controller.isLoading && (controller.assetRequestList.isEmpty || !controller.initialLoaded)) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.parentBgColor,
                      ),
                    );
                  }

                  return PaginationWidget(
                    totalRecords: controller.totalRecords,
                    itemCount: controller.assetRequestList.length,
                    pageSize: controller.pageSize,
                    fetchData: controller.fetchAssetRequests,
                    noResultFound: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: Container(
                        height: MediaQuery.of(context).size.height * 0.6,
                        alignment: Alignment.topCenter,
                        padding: EdgeInsets.zero,
                        child: const DataNotFoundButtonWidget(
                          title: "No asset requests found",
                          buttonActive: false,
                        ),
                      ),
                    ),
                    shimmer: Center(
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        child: const CircularProgressIndicator(
                          color: AppColors.parentBgColor,
                        ),
                      ),
                    ),
                    itemBuilder: (context, index) {
                      final assetRequest = controller.assetRequestList[index];

                      return Container(
    key: ValueKey('asset_${assetRequest.assetRequestId}_$index'),
                        margin: const EdgeInsets.only(bottom: 10),
                        child: InkWell(
                          onTap: () async {
        final clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
                            context.push(
                              AppRoutes.assetRequestDetailWithTabsScreen,
                              extra: {
                                'requestId': assetRequest.assetRequestId ?? '',
                                'request': clientId,
                              },
                            );
                          },
                          child: AddNewAssetCard(
                            assetName: assetRequest.items.isNotEmpty
            ? assetRequest.items.first.assetCategory.subType != null &&
                    assetRequest.items.first.assetCategory.subType!.isNotEmpty
                                    ? "${assetRequest.items.first.assetCategory.name} - "
                                        "${assetRequest.items.first.assetCategory.subType}"
                : assetRequest.items.first.assetCategory.name ?? 'Unknown'
                                : 'Unknown',
                            status: assetRequest.status ?? 'Unknown',
                            priority: assetRequest.priority ?? 'Low',
                            requestType: assetRequest.requestType.name ?? 'new',
                            assetRequest: assetRequest,
                            showEditDeleteButtons: true,
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCheckoutRequestTab(AssetCheckoutController checkoutController,
      NewAssetsController controller , BottomNavBarController bottomNavController) {
         final bool canManageAssets = bottomNavController
                              .hasPermissionAction('ASCH', 'create');
    return Padding(
      padding: const EdgeInsets.only(left: 20.0, right: 20.0, top: 5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          canManageAssets
              ? Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    PrimaryElevatedButton(
                      label: "Check In/Out",
                      onPressed: () async {
                        context.push(AppRoutes.assetCheckoutInOutScreen);
                        await checkoutController.getApprovedCheckoutsDetails();
                      },
                      buttonColor: AppColors.parentBgColor,
                      fontSize: 14,
                      borderRadius: 12,
                      iconPath: AppImages.coreArrowRight,
                      showIcon: false,
                    ),
                    PrimaryElevatedButton(
                      label: "Add Checkout",
                      onPressed: () async {
                        checkoutController.clearData();
                        await LocalStorageKeyStrings.appNavKey.currentContext
                            ?.push(AppRoutes.addCheckoutScreen);
                        checkoutController.getAllAssetCheckoutRequest();
                      },
                      buttonColor: AppColors.parentBgColor,
                      fontSize: 14,
                      borderRadius: 12,
                      iconPath: AppImages.coreArrowRight,
                      showIcon: true,
                    ),
                  ],
                )
              : const SizedBox.shrink(),
          10.height,
          Expanded(
            child: RefreshIndicator.adaptive(
              color: AppColors.parentBgColor,
              backgroundColor: AppColors.cardBackgroundColor,
              onRefresh: () async {
                await checkoutController.refreshData();
              },
              child: GetBuilder<AssetCheckoutController>(
                id: checkoutController.assetCheckoutKey,
                builder: (_) {
                  if (checkoutController.isLoading && (checkoutController.checkoutList.isEmpty || !checkoutController.initialLoaded)) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.parentBgColor,
                      ),
                    );
                  }

                  return PaginationWidget(
                    totalRecords: checkoutController.totalRecords,
                    itemCount: checkoutController.checkoutList.length,
                    pageSize: checkoutController.pageSize,
                    fetchData: checkoutController.fetchCheckoutRequests,
                    noResultFound: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: Container(
                        height: MediaQuery.of(context).size.height * 0.6,
                        alignment: Alignment.topCenter,
                        padding: EdgeInsets.zero,
                        child: const DataNotFoundButtonWidget(
                          title: "No checkout requests found",
                          buttonActive: false,
                        ),
                      ),
                    ),
                    shimmer: Center(
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        child: const CircularProgressIndicator(
                          color: AppColors.parentBgColor,
                        ),
                      ),
                    ),
                    itemBuilder: (context, index) {
                      final checkout = checkoutController.checkoutList[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: InkWell(
                          onTap: () {
                            final clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
                            context.push(
                              AppRoutes.assetRequestDetailWithTabsScreen,
                              extra: {
                                'requestId': checkout.id,
                                'request': clientId,
                                'isCheckout': true,
                              },
                            );
                          },
                          child: AddAssetCheckoutCard(
                            assetName: checkout.asset.assetCategory.subType !=
                                        null &&
                                    checkout
                                        .asset.assetCategory.subType!.isNotEmpty
                                ? '${checkout.asset.assetCategory.name} - ${checkout.asset.assetCategory.subType}'
                                : checkout.asset.assetCategory.name,
                            status: checkout.status ?? 'Unknown',
                            uniqueIdentifier: checkout.asset.uniqueIdentifier,
                            validFrom: checkout.validFrom,
                            validTill: checkout.validTill,
                            userName: checkout.user.firstName != null
                          ? "${checkout.user.firstName} ${checkout.user.lastName ?? ''}".trim()
                                : '-',
                            checkoutRequest: checkout,
                          
                            showEditDeleteButtons: true,
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}