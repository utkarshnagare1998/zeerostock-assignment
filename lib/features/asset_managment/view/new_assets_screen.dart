// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:office_book_app/features/asset_managment/controller/asset_checkout_controller.dart';
import 'package:office_book_app/features/asset_managment/widget/checkout_details_screen.dart';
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
    with TickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final NewAssetsController controller = Get.find<NewAssetsController>();
      if (!controller.initialLoaded) {
        controller.getAllAssetCategories();
      }
    });

    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        return;
      }

      LoggerService.log("Tab changed to index: ${_tabController.index}");

      if (_tabController.index == 1) {
        final AssetCheckoutController checkoutController =
            Get.find<AssetCheckoutController>();
        if (!checkoutController.initialLoaded) {
          checkoutController.getAllAssetCheckoutRequest();
        }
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
    final AssetCheckoutController checkoutController =
        Get.find<AssetCheckoutController>();

    final BottomNavBarController bottomNavController =
        Get.find<BottomNavBarController>();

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
                      _buildCheckoutRequestTab(checkoutController, controller),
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

  Widget _buildAssetRequestTab(NewAssetsController controller) {
    return Padding(
      padding: const EdgeInsets.only(left: 20.0, right: 20.0, top: 5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          12.width,
          PrimaryElevatedButton(
            label: "Raise Request",
            onPressed: () async {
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
          ),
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
                  if (controller.isLoading && !controller.initialLoaded) {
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
  final assetRequest = controller.assetRequestList[index];
  
  return Container(
    key: ValueKey('asset_${assetRequest.assetRequestId}_$index'),
    margin: const EdgeInsets.only(bottom: 10),
    child: InkWell(
      onTap: () async {
        showLoadingDialog();
        
        final details = await controller.getAssetRequestDetails(
          assetRequest.assetRequestId ?? '',
        );
        
        hideLoadingDialog();
        
        if (details != null && context.mounted) {
          context.push(
            AppRoutes.assetRequestDetailsScreen,
            extra: {
              'assetName': details.items.isNotEmpty 
                  ? (details.items.first.assetCategory.name ?? 'Unknown')
                  : 'Unknown', 
              'priority': details.priority ?? 'low',
              'requestType': details.requestType ?? 'new',
              'status': details.status ?? 'pending',
              'description': details.description ?? '--',
              'createdAt': details.createdAt ?? DateTime.now(),
              'updatedAt': details.updatedAt ?? DateTime.now(),
              'assignedAt': details.allocations.isNotEmpty
                  ? details.allocations.first.assignedDate
                  : null,
              'requestedBy': details.user != null 
                  ? '${details.user.firstName ?? ''} ${details.user.lastName ?? ''}'.trim()
                  : '--',
              'firstName': details.user?.firstName ?? '--',
              'lastName': details.user?.lastName ?? '--',
              'email': details.user?.email ?? '--',
              'phone': details.user?.phone ?? '--',
              'resolutionNotes': details.resolutionNotes ?? '--',
              'quantity': details.items.isNotEmpty 
                  ? (details.items.first.quantity ?? 0)
                  : 0,
              'categorySubType': details.items.isNotEmpty 
                  ? details.items.first.assetCategory.subType 
                  : null,
              'allocatedItems': details.allocations.isNotEmpty
                  ? details.allocations.map((allocation) => {
                        'allocationId': allocation.id ?? '',
                        'assetId': allocation.assetId ?? '',
                        'assetCategory': allocation.asset?.assetCategory?.name ?? 'Unknown',
                        'serialNumber': allocation.asset?.serialNumber ?? '--',
                        'uniqueIdentifier': allocation.asset?.uniqueIdentifier ?? '--',
                        'assignedDate': allocation.assignedDate ?? DateTime.now(),
                        'assignedDateFormatted': DateFormat('dd/MM/yyyy')
                            .format(allocation.assignedDate ?? DateTime.now()),
                        'returnDate': allocation.returnDate,
                        'returnDateFormatted': allocation.returnDate != null 
                            ? DateFormat('dd/MM/yyyy').format(allocation.returnDate!)
                            : null,
                        'allocationStatus': allocation.status ?? 'unknown',
                        'assetStatus': allocation.asset?.status ?? 'unknown',
                        'assetCode': allocation.asset?.assetCategory?.code ?? '--',
                        'assetSubType': allocation.asset?.assetCategory?.subType,
                      }).toList()
                  : [],
            },
          );
        } else {
          if (context.mounted) {
            ToastServices.error('Error', 'Failed to load asset details');
          }
        }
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
        description: assetRequest.description ?? '--',
        priority: assetRequest.priority ?? 'Low',
        requestType: assetRequest.requestType.name ?? 'new',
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
      NewAssetsController controller) {
    return Padding(
      padding: const EdgeInsets.only(left: 20.0, right: 20.0, top: 5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          PrimaryElevatedButton(
            label: "Checkout Request",
            onPressed: () async {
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
          10.height,
          Expanded(
            child: RefreshIndicator.adaptive(
              color: AppColors.parentBgColor,
              backgroundColor: AppColors.cardBackgroundColor,
              onRefresh: () async {
                await checkoutController.getAllAssetCheckoutRequest();
              },
              child: GetBuilder<AssetCheckoutController>(
                id: checkoutController.assetCheckoutKey,
                builder: (_) {
                  if (checkoutController.isLoading && !checkoutController.initialLoaded) {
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
                        margin: const EdgeInsets.only(bottom: 10),
                        child: InkWell(
                          onTap: () {
                            context.push(
                              AppRoutes.checkoutDetailsScreen,
                              extra: {
                                'assetName': checkout
                                                .asset.assetCategory.subType !=
                                            null &&
                                        checkout.asset.assetCategory.subType!
                                            .isNotEmpty
                                    ? '${checkout.asset.assetCategory.name} - ${checkout.asset.assetCategory.subType}'
                                    : checkout.asset.assetCategory.name,
                                'assetCategory':
                                    checkout.asset.assetCategory.name,
                                'status': checkout.status ?? 'Unknown',
                                'employeeName':
                                    '${checkout.user?.firstName ?? ''} ${checkout.user?.lastName ?? ''}'
                                        .trim(),  
                                'email': checkout.user?.email ?? '--',
                                'phone': checkout.user?.phone ?? '--',
                                'serialNumber':
                                    checkout.asset.serialNumber ?? '--',
                                'uniqueIdentifier':
                                    checkout.asset.uniqueIdentifier,
                                'assetCode':
                                    checkout.asset.assetCategory.code ?? '--',
                                'createdDate':
                                    checkout.createdAt ?? DateTime.now(),
                                'validFrom': checkout.validFrom,
                                'validTill': checkout.validTill,
                                'description': checkout.description,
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