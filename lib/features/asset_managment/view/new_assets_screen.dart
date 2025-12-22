// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:office_book_app/features/asset_managment/controller/asset_checkout_controller.dart';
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
import '../../../utils/themes/app_text_style.dart';
import '../../bottom_nav_bar/bottom_navigation_handler.dart';
import '../controller/new_assets_controller.dart';
import '../widget/add_new_asset_card.dart';
import '../widget/asset_request_details_dialog.dart';

class NewAssetsScreen extends StatefulWidget with BackNavigationHandler {
  const NewAssetsScreen({super.key});

  @override
  State<NewAssetsScreen> createState() => _NewAssetsScreenState();
}

class _NewAssetsScreenState extends State<NewAssetsScreen> with TickerProviderStateMixin {
  late TabController _tabController;
  
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    
    _tabController.addListener(() {
      if (_tabController.indexIsChanging) {
        return;
      }
      
      LoggerService.log("Tab changed to index: ${_tabController.index}");
      
      if (_tabController.index == 1) {
        final AssetCheckoutController checkoutController = Get.find<AssetCheckoutController>();
        checkoutController.getAllAssetCheckoutRequest();
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
    final NewAssetsController controller = Get.find<NewAssetsController>();
    final AssetCheckoutController checkoutController = Get.find<AssetCheckoutController>();

    final BottomNavBarController bottomNavController =
        Get.find<BottomNavBarController>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.getAllAssetCategories();
    });

    final List<Tab> tabs = [
      Tab(
        child: Text(
          'Asset Request',
          style: AppTextStyle.mediumNormalText.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.white,
          ),
        ),
      ),
      Tab(
        child: Text(
          'Checkout Request',
          style: AppTextStyle.mediumNormalText.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.white,
          ),
        ),
      ),
    ];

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
                // TabBar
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
                ),
                
                // TabBarView
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildAssetRequestTab(controller),
                      
                      _buildCheckoutRequestTab(checkoutController),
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      12.width,
                      GetBuilder<NewAssetsController>(
                        id: controller.createButtonKey,
                        builder: (_) {
                        
                          return PrimaryElevatedButton(
                            label: "Raise Request",
                            onPressed: () => {
                              LocalStorageKeyStrings.appNavKey.currentContext
                                  ?.push(AppRoutes.assignAssetScreen),
                             controller.getAssetsNames(controller.currentPage,controller.pageAssetSize,isRefresh: true),
                            },
                            buttonColor: AppColors.backgroundColor,
                            fontSize: 14,
                            borderRadius: 20,
                          );
                        },
                      ),
                      GetBuilder<AssetCheckoutController>(
                        id: controller.createButtonKey,
                        builder: (_) {
                          return PrimaryElevatedButton(
                            label: "Checkout Request",
                            onPressed: () => {
                              LocalStorageKeyStrings.appNavKey.currentContext
                                  ?.push(AppRoutes.addCheckoutScreen),
                             checkoutController.getCheckoutNames(controller.currentPage,controller.pageAssetSize,isRefresh: true),
                            },
                            buttonColor: AppColors.backgroundColor,
                            fontSize: 14,
                            borderRadius: 20,
                          );
                        },
                      ),
                    ],
                  ),
                  12.height,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAssetRequestTab(NewAssetsController controller) {
    return Padding(
      padding: const EdgeInsets.only(left: 20.0, right: 20.0, top: 5),
      child: RefreshIndicator.adaptive(
        color: AppColors.parentBgColor,
        backgroundColor: AppColors.cardBackgroundColor,
        onRefresh: () async {
          await controller.refreshData();
        },
        child: GetBuilder<NewAssetsController>(
          id: controller.assetRequestKey,
          builder: (_) {
            if (controller.isLoading) {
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
              noResultFound: const SingleChildScrollView(
                child: DataNotFoundButtonWidget(
                  title: "No asset requests found",
                  buttonActive: false,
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
                final assetMapping = controller.assetRequestList[index];

                return Container(
                  key: ValueKey('asset_${assetMapping.assetRequestId}_$index'),
                  child: InkWell(
                    onTap: () {
                      // Show dialog with asset details
                      AssetRequestDetailsDialog.showFromRaw(
                        context,
                        assetName: assetMapping.assetCategory?.name ?? 'Unknown',
                        priority: assetMapping.priority ?? 'Low',
                        requestType: assetMapping.requestType ?? 'new',
                        status: assetMapping.status?.name ?? 'Unknown',
                        description: assetMapping.description?.toString() ?? '--',
                        requestId: assetMapping.assetRequestId,
                        createdAt: assetMapping.createdAt,
                        assignedAt: assetMapping.assignedDate,
                      );
                    },
                    child: AddNewAssetCard(
                      assetName: assetMapping.assetCategory?.name ?? 'Unknown',
                      status: assetMapping.status?.name ?? 'Unknown',
                      description: assetMapping.description.toString() ?? '--',
                      priority: assetMapping.priority ?? 'Low',
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildCheckoutRequestTab(AssetCheckoutController checkoutController) {
    return Padding(
      padding: const EdgeInsets.only(left: 20.0, right: 20.0, top: 5),
      child: RefreshIndicator.adaptive(
        color: AppColors.parentBgColor,
        backgroundColor: AppColors.cardBackgroundColor,
        onRefresh: () async {
          await checkoutController.getAllAssetCheckoutRequest();
        },
        child: GetBuilder<AssetCheckoutController>(
          id: checkoutController.assetCheckoutKey,
          builder: (_) {
            if (checkoutController.isLoading) {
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
              fetchData: (page, pageSize) async {
                await checkoutController.getAllAssetCheckoutRequest();
              },
              noResultFound: const SingleChildScrollView(
                child: DataNotFoundButtonWidget(
                  title: "No checkout requests found",
                  buttonActive: false,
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
                  child: InkWell(
                    onTap: () {
                   
                    },
                    child: AddNewAssetCard(
                       assetName: checkout.asset.assetCategory.subType != null && 
               checkout.asset.assetCategory.subType!.isNotEmpty
        ? '${checkout.asset.assetCategory.name} - ${checkout.asset.assetCategory.subType}'
        : checkout.asset.assetCategory.name,
                      status: checkout.status ?? 'Unknown',
                      description: checkout.description ?? '--',
                      priority: 'Normal', 
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}