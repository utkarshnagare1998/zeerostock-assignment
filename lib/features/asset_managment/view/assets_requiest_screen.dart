import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:go_router/go_router.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/navigation/app_routes.dart';
import '../../../utils/pagination/pagination_widget.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/data_not_found/data_not_found_button_widget.dart';
import '../../../utils/widgets/hc_normal_appbar_widget.dart';
import '../../bottom_nav_bar/bottom_nav_bar_controller.dart';
import '../../bottom_nav_bar/bottom_navigation_handler.dart';
import '../../notice_board/widget/search_widget.dart';
import '../controller/add_allocation_controller.dart';
import '../controller/asset_filter_controller.dart';
import '../controller/assets_requiest_controller.dart';
import '../controller/new_assets_controller.dart';
import '../model/asset_request_details_model.dart';
import '../widget/all_requiest_card.dart';
import '../widget/allocated_asset_card.dart';
import '../widget/asset_draggable_filter_fad.dart';
import '../widget/assets_alloketed.dart';
import '../widget/assets_requiest_pending_widget.dart';
import '../widget/assets_pending.dart';
import '../controller/asset_checkout_controller.dart';
import '../widget/add_asset_checkout_card.dart';
import '../widget/asset_filter_widget.dart';
import '../widget/checkout_filter_widget.dart';

class AssetRequestScreen extends StatefulWidget with BackNavigationHandler {
  const AssetRequestScreen({super.key});

  @override
  State<AssetRequestScreen> createState() => _AssetRequestScreenState();
}

class _AssetRequestScreenState extends State<AssetRequestScreen> with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  final AssetsController controller = Get.put(AssetsController());
  final AddAllocationController addAllocationController =
      Get.find<AddAllocationController>();
  final AssetCheckoutController checkoutController =
      Get.put(AssetCheckoutController());
  late TabController _tabController;
  int? _previousTabIndex;
  bool assetPermissions = false;
  bool checkoutPermissions = false;
  final AssetFilterController filterController =
      Get.put(AssetFilterController());

  @override
  void initState() {
    super.initState();
    controller.searchController.clear();
    
    final BottomNavBarController bottomNavController = Get.find<BottomNavBarController>();
        assetPermissions = 
        bottomNavController.hasPermissionAction('ASRT', 'my_team') ||
        bottomNavController.hasPermissionAction('ASRT', 'all');
    
    checkoutPermissions = 
        bottomNavController.hasPermissionAction('ASCH', 'my_team') ||
        bottomNavController.hasPermissionAction('ASCH', 'all');

    int tabCount = 0;
    if (assetPermissions) tabCount++;
    if (checkoutPermissions) tabCount++;
        _tabController = TabController(length: tabCount > 0 ? tabCount : 1, vsync: this);
    
    _tabController.addListener(() {
      if (_previousTabIndex != _tabController.index) {
        controller.searchController.clear();
        controller.searchQuery = '';
        checkoutController.searchController.clear();
      }
      _previousTabIndex = _tabController.index;
      setState(() {});
    });
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.searchController.clear(); // Clear UI
      controller.searchQuery = ''; // Clear state
      controller.clearAllFilters(); // Clear advanced filters on entry
      checkoutController.resetAllFilters(); // Fully reset checkout filters on entry
      if (assetPermissions) controller.getSelectedStatus();
      if (checkoutPermissions) checkoutController.getAllAssetCheckoutRequest();
      filterController.loadUsers();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.paused) {
      controller.clearSearch();
      checkoutController.clearSearch();
    } else if (state == AppLifecycleState.resumed && mounted) {
      if (assetPermissions) controller.getFilteredAssetRequests();
    }
  }


  @override
  Widget build(BuildContext context) {
    if (!assetPermissions && !checkoutPermissions) {
      return Scaffold(
        backgroundColor: AppColors.backgroundColor,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.lock_outline, color: Colors.white, size: 50),
              10.height,
              Text(
                "Access Denied",
                style: AppTextStyle.largeHeader.copyWith(color: Colors.white),
              ),
              5.height,
              Text(
                "You do not have permission to view requests.",
                style: AppTextStyle.smallNormalText.copyWith(color: Colors.white70),
              ),
              20.height,
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                 style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.parentBgColor,
                ),
                child: const Text("Go Back", style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ),
      );
    }

    final bottomPadding = MediaQuery.of(context).viewPadding.bottom;

    final AssetsController assetsController = controller;
    final AssetCheckoutController checkoutController = this.checkoutController;

    final List<Widget> tabs = [];
    if (assetPermissions) {
      tabs.add(
        Tab(
          child: AnimatedBuilder(
            animation: _tabController.animation!,
            builder: (context, child) {
              int currentIndex = _tabController.index;
              final isSelected = currentIndex == 0;
              return Container(
                padding: const EdgeInsets.symmetric(vertical: 2),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    width: 1.5,
                    color: isSelected ? AppColors.parentBgColor : AppColors.textGreyColor,
                  ),
                ),
                child: const Center(child: Text('Asset Requests')),
              );
            },
          ),
        ),
      );
    }
    if (checkoutPermissions) {
      tabs.add(
        Tab(
          child: AnimatedBuilder(
            animation: _tabController.animation!,
            builder: (context, child) {
              int currentIndex = _tabController.index;
              final isSelected = (assetPermissions && currentIndex == 1) || (!assetPermissions && currentIndex == 0);
              return Container(
                padding: const EdgeInsets.symmetric(vertical: 2),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    width: 1.5,
                    color: isSelected ? AppColors.parentBgColor : AppColors.textGreyColor,
                  ),
                ),
                child: const Center(child: Text('Checkout Requests')),
              );
            },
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
        if (didPop) return;
        bool shouldExit = await widget.handleBackPress(context);
        if (shouldExit && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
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
                
                Expanded(
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: SearchTextField(
                          controller: isAssetActive
                              ? assetsController.searchController
                              : checkoutController.searchController,
                          hintText: isAssetActive
                              ? 'Search Asset Requests...'
                              : 'Search Checkout Requests...',
                          onChanged: isAssetActive
                              ? assetsController.onSearchChanged
                              : checkoutController.onSearchChanged,
                        ),
                      ),
                      10.height,
                      Padding(
                        padding: const EdgeInsets.only(top: 10, left: 20, right: 20, bottom: 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            
                             if (tabs.length > 1)
                              TabBar(
                                controller: _tabController,
                                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
                                labelPadding: const EdgeInsets.symmetric(horizontal: 1),
                                isScrollable: false,
                                indicatorSize: TabBarIndicatorSize.tab,
                                indicator: BoxDecoration(
                                  color: AppColors.parentBgColor,
                                  borderRadius: BorderRadius.circular(22),
                                ),
                                indicatorPadding: const EdgeInsets.symmetric(horizontal: 5),
                                labelColor: AppColors.white,
                                unselectedLabelColor: AppColors.white.withOpacity(0.75),
                                labelStyle: AppTextStyle.mediumHeader.copyWith(fontSize: 13),
                                unselectedLabelStyle: AppTextStyle.mediumHeader.copyWith(fontSize: 13),
                                dividerColor: Colors.transparent,
                                overlayColor: const MaterialStatePropertyAll(Colors.transparent),
                                tabs: tabs,
                              ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: TabBarView(
                          controller: _tabController,
                          children: [
                            if (assetPermissions)
                              _buildAssetRequestsTab(controller, bottomPadding),
                            if (checkoutPermissions)
                              _buildCheckoutRequestsTab(checkoutController, bottomPadding),
                          ],
                        ),
                      ),

                    ],
                  ),
                ),
              ],
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Padding(
                padding: const EdgeInsets.only(top: 20, left: 20, right: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    HcNormalAppbarWidget(
                        title: (assetPermissions && !checkoutPermissions)
                            ? 'Asset Requests'
                            : (!assetPermissions && checkoutPermissions)
                                ? 'Checkout Requests'
                                : 'Assets Request'),
                    20.height,
                    Text(
                      "REQUESTS",
                      style: AppTextStyle.mediumHeader.copyWith(
                        fontSize: 15,
                        color: AppColors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            AssetDraggableFilterFab(
              onTap: () => _openAdvancedFilterBottomSheet(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAssetRequestsTab(AssetsController controller, double bottomPadding) {
    return GetBuilder<AssetsController>(
      id: controller.assetsKey,
      builder: (controller) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            bottom: bottomPadding > 0 ? bottomPadding : 16,
          ),
          child: RefreshIndicator.adaptive(
            backgroundColor: AppColors.cardBackgroundColor,
            color: AppColors.parentBgColor,
            onRefresh: () async {
              await controller.getFilteredAssetRequests();
            },
            child: _buildUnifiedContent(controller),
          ),
        );
      },
    );
  }
  Widget _buildCheckoutRequestsTab(AssetCheckoutController controller, double bottomPadding) {
    return GetBuilder<AssetCheckoutController>(
      id: controller.assetCheckoutKey,
      builder: (controller) {
        if (controller.isLoading) {
          return const Center(
            child: CircularProgressIndicator(
              color: AppColors.parentBgColor,
            ),
          );
        }

        if (controller.checkoutList.isEmpty && !controller.isLoading) {
          return RefreshIndicator.adaptive(
            backgroundColor: AppColors.cardBackgroundColor,
            color: AppColors.parentBgColor,
            onRefresh: () async {
              await controller.getAllAssetCheckoutRequest();
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: const DataNotFoundButtonWidget(
                title: "No Checkout Requests Found",
                buttonActive: false,
              ),
            ),
          );
        }

        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            bottom: bottomPadding > 0 ? bottomPadding : 16,
          ),
          child: RefreshIndicator.adaptive(
            backgroundColor: AppColors.cardBackgroundColor,
            color: AppColors.parentBgColor,
            onRefresh: () async {
              await controller.getAllAssetCheckoutRequest();
            },
            child: PaginationWidget(
              totalRecords: controller.totalRecords,
              itemCount: controller.checkoutList.length,
              pageSize: controller.pageSize,
              fetchData: (page, pageSize) => controller.fetchCheckoutRequests(page, pageSize),
              shimmer: const Center(
                child: CircularProgressIndicator(
                  color: AppColors.parentBgColor,
                ),
              ),
              noResultFound: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: const DataNotFoundButtonWidget(
                  title: "No Checkout Requests Found",
                  buttonActive: false,
                ),
              ),
              itemBuilder: (context, index) {
                final request = controller.checkoutList[index];
                
                String assetName = '';
                try {
                   final categoryName = request.asset?.assetCategory?.name ?? 'Unknown';
                   final subType = request.asset?.assetCategory?.subType;
                   assetName = (subType != null && subType.toString().isNotEmpty)
                      ? '$categoryName - $subType'
                      : categoryName;
                } catch (e) {
                   assetName = 'Unknown Asset';
                }
  
                return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: InkWell(
                      onTap: () async {
                        final clientId =
                            GetStorage().read(LocalStorageKeyStrings.clientId);
                        await context.push(
                          AppRoutes.assetRequestDetailWithTabsScreen,
                          extra: {
                            'requestId': request.id,
                            'request': clientId,
                            'isCheckout': true,
                          },
                        );
                        if (context.mounted) {
                           controller.getAllAssetCheckoutRequest();
                        }
                        controller.clearSearch();
                      },
                      child: AddAssetCheckoutCard(
                        assetName: assetName,
                        uniqueIdentifier: request.asset?.uniqueIdentifier ?? '-',
                        status: request.status ?? 'Unknown',
                        description: request.description ?? '',
                        validTill: request.validTill,
                        validFrom: request.validFrom,
                        userName: (request.user?.firstName != null)
                            ? "${request.user!.firstName} ${request.user!.lastName ?? ''}".trim()
                            : '-',
                        showEditDeleteButtons: false,
                      ),
                    ));
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildUnifiedContent(AssetsController controller) {
    if (controller.isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: AppColors.parentBgColor,
        ),
      );
    }

    int itemCount = 0;
    int totalRecords = 0;
    Future<void> Function(int, int) fetchData;

    if (controller.selectedStatus == 'pending' ||
        controller.selectedStatus == 'pending_approval') {
      itemCount = controller.pendingRequests.length;
      totalRecords = controller.totalPendingRecords;
      fetchData = (page, pageSize) => controller.fetchPendingRequests(page, pageSize);
    } else if (controller.selectedStatus == 'approved') {
      itemCount = controller.allocatedAssets.length;
      totalRecords = controller.totalApprovedRecords;
      fetchData = (page, pageSize) => controller.fetchApprovedRequests(page, pageSize);
    } else {
      itemCount = controller.allRequests.length;
      totalRecords = controller.totalAllRecords ?? 0;
      fetchData = (page, pageSize) => controller.fetchAllRequests(page, pageSize);
    }

    if (itemCount == 0 && !controller.isLoading) {
      return SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: DataNotFoundButtonWidget(
          title: "No ${_getStatusLabel(controller.selectedStatus)} Found",
          buttonActive: false,
        ),
      );
    }

    return PaginationWidget(
      totalRecords: totalRecords,
      itemCount: itemCount,
      pageSize: controller.pageSize,
      fetchData: fetchData,
      shimmer: const Center(
        child: CircularProgressIndicator(
          color: AppColors.parentBgColor,
        ),
      ),
      noResultFound: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: DataNotFoundButtonWidget(
          title: "No ${_getStatusLabel(controller.selectedStatus)} Found",
          buttonActive: false,
        ),
      ),
      itemBuilder: (context, index) {
        dynamic request;
        String status;

        if (controller.selectedStatus == 'pending' ||
            controller.selectedStatus == 'pending_approval') {
          final assetRequest = controller.pendingRequests[index];
          try {
            request = controller.assetsPendingRequiersResponseModel?.requests?.firstWhere(
              (r) => r.assetRequestId == assetRequest.id,
            );
          } catch (e) {
            request = null;
          }
          status = assetRequest.status.toLowerCase();
        } else if (controller.selectedStatus == 'approved') {
          final allocatedAsset = controller.allocatedAssets[index];
          try {
            request = controller.assetsApprovedRequiersResponseModel?.requests?.firstWhere(
              (r) => r.assetRequestId == (allocatedAsset.assetRequestId ?? ''),
              orElse: () => null as dynamic,
            );
          } catch (e) {
            request = null;
          }
          if (request == null) {
              // Fallback if not found in models
              request = allocatedAsset;
          }
          status = allocatedAsset.status.toLowerCase();
        } else {
          request = controller.getAllRequiersResponseModel?.requests?[index];
          status = _getStatusAsString(request?.status).toLowerCase();
        }

        if (request == null) {
          return const SizedBox.shrink();
        }
        return _buildRequestCard(controller, request, index, status);
      },
    );
  }

  Widget _buildRequestCard(
    AssetsController controller,
    dynamic request,
    int index,
    String status,
  ) {
    final bool isFromPendingModel = controller.selectedStatus == 'pending' ||
        controller.selectedStatus == 'pending_approval';

    switch (status) {
      case 'pending':
      case 'pending_approval':
        if (isFromPendingModel) {
          return _buildPendingCard(controller, request, index);
        } else {
          return _buildGenericCard(request);
        }

      case 'approved':
        return _buildApprovedCard(controller, request, index);

      default:
        return _buildGenericCard(request);
    }
  }

  Widget _buildPendingCard(
    AssetsController controller,
    dynamic request,
    int index,
  ) {
    int? quantity;
    try {
      if (request.items != null && request.items.isNotEmpty) {
        quantity = request.items.fold<int>(0, (sum, item) => sum + (item.quantity ?? 0));
      }
    } catch (e) {
      quantity = null;
    }

    String assetType = '';
    try {
      if (request.items != null && (request.items as List).isNotEmpty) {
        final item = (request.items as List).first;
        if (item.assetCategory != null) {
          assetType = _getStatusAsString(item.assetCategory.name);
          if (item.assetCategory.subType != null && item.assetCategory.subType.toString().isNotEmpty) {
            assetType = '$assetType - ${item.assetCategory.subType.toString().toUpperCase()}';
          }
        }
      }
    } catch (e) {}

    if (assetType.isEmpty) {
      assetType = _getStatusAsString(request.assetCategory?.name) ?? '';
      try {
        if (request.assetCategory?.subType != null && request.assetCategory!.subType.toString().isNotEmpty) {
          assetType = '$assetType - ${request.assetCategory!.subType.toString().toUpperCase()}';
        }
      } catch (e) {}
    }

    String? approverId;
    try {
      if (request.approvers != null && (request.approvers as List).isNotEmpty) {
        approverId = (request.approvers as List).first.id?.toString() ?? '';
      }
    } catch (e) {
      approverId = null;
    }

    final AssetRequest assetRequest = AssetRequest(
      id: request.assetRequestId ?? '',
      approverId: approverId,
      memberName: "${_getFirstNameAsString(request.user?.firstName ?? '')} ${_getLastNameAsString(request.user?.lastName ?? '')}".trim(),
      assetType: assetType.isEmpty ? 'N/A' : assetType,
      status: _getStatusAsString(request.status),
      priority: _getPriorityAsString(request.priority),
      quantity: quantity,
      requestType: _getRequestTypeAsString(request.requestType),
    );

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () async {
        await context.push(
          AppRoutes.assetRequestDetailWithTabsScreen,
          extra: {
            'requestId': request.assetRequestId ?? '',
            'request': request.clientId ?? '',
          },
        );
        if (context.mounted) {
           controller.getFilteredAssetRequests();
        }
        controller.clearSearch();
      },
      child: AssetRequestCard(
        onApprove: () async {
          String? approverEntryId = _getApproverEntryId(request);

          String? fallbackApproverId;
          try {
            if (request.approvers != null && (request.approvers as List).isNotEmpty) {
              fallbackApproverId = (request.approvers as List).first.id?.toString();
            }
          } catch (e) {
            fallbackApproverId = null;
          }

          await controller.approvedRequiest(
            requiestId: request.assetRequestId ?? '',
            approvedId: approverEntryId ?? fallbackApproverId,
            status: "approved",
          );
        },
        onReject: (value) async {
          String? approverEntryId = _getApproverEntryId(request);

          String? fallbackApproverId;
          try {
            if (request.approvers != null && (request.approvers as List).isNotEmpty) {
              fallbackApproverId = (request.approvers as List).first.id?.toString();
            }
          } catch (e) {
            fallbackApproverId = null;
          }

          await controller.approvedRequiest(
            requiestId: request.assetRequestId ?? '',
            approvedId: approverEntryId ?? fallbackApproverId,
            status: "rejected",
            remarks: value,
          );
        },
        request: assetRequest,
        fullRequest: request,
      ),
    );
  }

  Widget _buildApprovedCard(
    AssetsController controller,
    dynamic request,
    int index,
  ) {
    int? quantity;
    try {
      if (request.items != null && request.items.isNotEmpty) {
        quantity = request.items.fold<int>(0, (sum, item) => sum + (item.quantity ?? 0));
      }
    } catch (e) {
      quantity = null;
    }

    String getAssetTypeName() {
      try {
        // Try items first (for GetAllRequiersResponseModel)
        if (request.items != null && (request.items as List).isNotEmpty) {
          final item = (request.items as List).first;
          if (item.assetCategory != null) {
            String assetName = _getStatusAsString(item.assetCategory.name);
            if (item.assetCategory.subType != null && item.assetCategory.subType.toString().isNotEmpty) {
              assetName = '$assetName - ${item.assetCategory.subType.toString().toUpperCase()}';
            }
            return assetName;
          }
        }
      } catch (e) {}
      
      try {
        // Try direct assetCategory (for AssetsApprovedRequiersResponseModel)
        if (request.assetCategory?.name != null) {
          String name = _getStatusAsString(request.assetCategory.name);
          return name;
        }
      } catch (e) {}

      try {
        // Try direct assetType (for AllocatedAsset or GetAllocatedAsset)
        if (request.assetType != null) {
          return _getStatusAsString(request.assetType);
        }
      } catch (e) {}

      return '-';
    }

    AllocatedAsset allocatedAsset;

    if (request is AllocatedAsset) {
      allocatedAsset = request;
    } else {
      int? quantityVal;
      try {
        if (request.asset != null && request.asset is Map) {
          quantityVal = request.asset['quantity'];
        }
      } catch (e) {}

      String assetId = '';
      try {
        assetId = request.assetCategoryId ?? (request.assetCategory?.assetCategoryId ?? '');
      } catch (e) {
        try {
          if (request.items != null && (request.items as List).isNotEmpty) {
             assetId = (request.items as List).first.assetCategory?.assetCategoryId ?? '';
          }
        } catch (e2) {}
      }

      allocatedAsset = AllocatedAsset(
        memberName: [
          _getFirstNameAsString(request.user?.firstName),
          _getLastNameAsString(request.user?.lastName)
        ].where((e) => e.isNotEmpty).join(' '),
        assetType: getAssetTypeName(),
        status: _getStatusAsString(request.status),
        priority: _getPriorityAsString(request.priority),
        assetRequestId: request.assetRequestId ?? '',
        id: assetId,
        quantity: quantityVal,
        requestType: _getRequestTypeAsString(request.requestType),
      );
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () async {
        await context.push(
          AppRoutes.assetRequestDetailWithTabsScreen,
          extra: {
            'requestId': request.assetRequestId ?? '',
            'request': request.clientId ?? '',
          },
        );
        controller.clearSearch();
      },
      child: AllocatedAssetCard(
        asset: allocatedAsset,
        onTap: null,
        onAllocate: () async {
          await LocalStorageKeyStrings.appNavKey.currentContext!
              .push(AppRoutes.addAllocationScreen, extra: {
            'memberName': allocatedAsset?.memberName ?? '',
            'assetType': allocatedAsset?.assetType ?? '',
            'assetRequestId': allocatedAsset?.assetRequestId ?? '',
          });
          controller.clearSearch();
        },
      ),
    );
  }

  Widget _buildGenericCard(dynamic request) {
    String getAssetTypeName() {
      try {
        if (request.items != null && request.items.isNotEmpty && request.items.first.assetCategory != null) {
          final category = request.items.first.assetCategory;
          final nameObj = category.name;
          String assetName = '';

          if (nameObj == null) {
            assetName = '-';
          } else if (nameObj is String) {
            assetName = nameObj;
          } else {
            switch (nameObj.toString()) {
              case 'Name.LAPTOP':
                assetName = 'Laptop';
                break;
              case 'Name.CHAIR':
                assetName = 'Chair';
                break;
              case 'Name.CHARGER':
                assetName = 'Charger';
                break;
              case 'Name.REMOTE':
                assetName = 'Remote';
                break;
              default:
                assetName = nameObj.toString();
            }
          }

          if (category.subType != null && category.subType!.isNotEmpty) {
            assetName = '$assetName - ${category.subType!.toUpperCase()}';
          }

          return assetName;
        }
      } catch (e) {
        print('Error getting asset type: $e');
      }
      return '-';
    }

    int? quantity;
    try {
      if (request.items != null && request.items.isNotEmpty) {
        quantity = request.items.fold<int>(0, (sum, item) => sum + (item.quantity ?? 0));
      }
    } catch (e) {
      quantity = null;
    }

    final asset = GetAllocatedAsset(
      memberName: "${_getFirstNameAsString(request.user?.firstName)} ${_getLastNameAsString(request.user?.lastName)}".trim(),
      assetType: getAssetTypeName(),
      status: _getStatusAsString(request.status),
      priority: _getPriorityAsString(request.priority),
      quantity: quantity,
      requestType: _getRequestTypeAsString(request.requestType),
    );

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () async {
        await context.push(
          AppRoutes.assetRequestDetailWithTabsScreen,
          extra: {
            'requestId': request.assetRequestId ?? '',
            'request': request.clientId ?? '',
          },
        );
        controller.clearSearch();
      },
      child: GetAllAssetCard(
        asset: asset,
        fullRequest: request,
      ),
    );
  }
  String _formatStatusForDisplay(String status) {
  if (status.isEmpty) return '';
  
  String formatted = status.replaceAll('_', ' ');
  
  return formatted.split(' ').map((word) {
    if (word.isEmpty) return word;
    return word[0].toUpperCase() + word.substring(1).toLowerCase();
  }).join(' ');
}

  String _getStatusAsString(dynamic status) {
  if (status == null) return '';
  
  String statusStr;
  if (status is String) {
    statusStr = status;
  } else {
    statusStr = status.toString();
  }
  
  if (statusStr.contains('.')) {
    statusStr = statusStr.split('.').last;
  }
  
  return _formatStatusForDisplay(statusStr);
}

  String _getPriorityAsString(dynamic priority) {
    if (priority == null) return '';
    if (priority is String) {
      if (priority.contains('.')) {
        return priority.split('.').last;
      }
      return priority;
    }
    String priorityStr = priority.toString();
    if (priorityStr.contains('.')) {
      return priorityStr.split('.').last;
    }
    return priorityStr;
  }

  String _getRequestTypeAsString(dynamic requestType) {
    if (requestType == null) return 'new';
    if (requestType is String) {
      if (requestType.contains('.')) {
        return requestType.split('.').last;
      }
      return requestType;
    }
    
    // For enums or other objects, convert and cleanup
    String typeStr = requestType.toString();
    if (typeStr.contains('.')) {
       return typeStr.split('.').last;
    }
    return typeStr;
  }

  String _getFirstNameAsString(dynamic firstName) {
    if (firstName == null) return '';
    if (firstName is String) {
      if (firstName.contains('.')) {
        return firstName.split('.').last;
      }
      return firstName;
    }
    String firstNameStr = firstName.toString();
    if (firstNameStr.contains('.')) {
      return firstNameStr.split('.').last;
    }
    return firstNameStr;
  }

  String _getLastNameAsString(dynamic lastName) {
    if (lastName == null) return '';
    if (lastName is String) {
      if (lastName.contains('.')) {
        return lastName.split('.').last;
      }
      return lastName;
    }
    String lastNameStr = lastName.toString();
    if (lastNameStr.contains('.')) {
      return lastNameStr.split('.').last;
    }
    return lastNameStr;
  }

  String? _getApproverEntryId(dynamic request) {
    try {
      final storage = GetStorage();
      final String? currentUserId =
          storage.read(LocalStorageKeyStrings.loggedInUserId);

      if (currentUserId != null) {
        try {
          final approvers = request.approvers;
          if (approvers != null && (approvers is List) && approvers.isNotEmpty) {
            final match = approvers.firstWhere(
              (a) => (a.approverId ?? '') == currentUserId,
              orElse: () => null,
            );
            if (match != null) {
              return match.id?.toString();
            }
          }
        } catch (e) {
          return null;
        }
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  void _openFilterBottomSheet(BuildContext context) {
    final List<Map<String, dynamic>> statuses = [
      {
        'value': 'all',
        'label': 'All Requests',
        'icon': Icons.list_alt_rounded,
        'color': Colors.blue,
      },
      {
        'value': 'pending_approval',
        'label': 'Pending Approval',
        'icon': Icons.schedule_rounded,
        'color': Colors.orange,
      },
      {
        'value': 'replaced',
        'label': 'Replaced',
        'icon': Icons.autorenew_rounded,
        'color': Colors.purple,
      },
      {
        'value': 'approved',
        'label': 'Approved',
        'icon': Icons.check_circle_rounded,
        'color': Colors.green,
      },
      {
        'value': 'rejected',
        'label': 'Rejected',
        'icon': Icons.cancel_rounded,
        'color': Colors.red,
      },
      {
        'value': 'in_progress',
        'label': 'In Progress',
        'icon': Icons.hourglass_empty_rounded,
        'color': Colors.amber,
      },
      {
        'value': 'resolved',
        'label': 'Resolved',
        'icon': Icons.task_alt_rounded,
        'color': Colors.teal,
      },
      {
        'value': 'repaired',
        'label': 'Repaired',
        'icon': Icons.build_rounded,
        'color': Colors.cyan,
      },
      {
        'value': 'allocated',
        'label': 'Allocated',
        'icon': Icons.assignment_turned_in_rounded,
        'color': Colors.indigo,
      },
      {
        'value': 'disallocated',
        'label': 'Disallocated',
        'icon': Icons.assignment_return_rounded,
        'color': Colors.brown,
      },
      {
        'value': 'returned',
        'label': 'Returned',
        'icon': Icons.keyboard_return_rounded,
        'color': Colors.blueGrey,
      },
    ];

    String currentStatus = controller.selectedStatus;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) {
        String tempSelection = currentStatus;
        return StatefulBuilder(
          builder: (context, setState) {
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
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.parentBgColor.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.filter_list_rounded,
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
                            onPressed: () => Navigator.of(context).pop(),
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
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxHeight: MediaQuery.of(context).size.height * 0.5,
                        ),
                        child: ListView.builder(
                          shrinkWrap: true,
                          itemCount: statuses.length,
                          itemBuilder: (context, i) {
                            final statusData = statuses[i];
                            final statusValue = statusData['value'] as String;
                            final selected = tempSelection == statusValue;

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: () async {
                                    controller.setSelectedStatus(statusValue);
                                    if (context.mounted) Navigator.pop(context);
                                    await controller.getFilteredAssetRequests();
                                  },
                                  borderRadius: BorderRadius.circular(16),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 16,
                                    ),
                                    decoration: BoxDecoration(
                                      color: selected
                                          ? AppColors.parentBgColor
                                              .withOpacity(0.15)
                                          : Colors.white.withOpacity(0.05),
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: selected
                                            ? AppColors.parentBgColor
                                            : Colors.white.withOpacity(0.1),
                                        width: selected ? 2 : 1,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(10),
                                          decoration: BoxDecoration(
                                            color: (statusData['color'] as Color)
                                                    .withOpacity(0.15),
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: Icon(
                                            statusData['icon'] as IconData,
                                            color: statusData['color'] as Color,
                                            size: 22,
                                          ),
                                        ),
                                        16.width,
                                        Expanded(
                                          child: Text(
                                            statusData['label'] as String,
                                            style: AppTextStyle.mediumNormalText
                                                .copyWith(
                                              color: AppColors.white,
                                              fontSize: 15,
                                              fontWeight: selected
                                                  ? FontWeight.w600
                                                  : FontWeight.normal,
                                            ),
                                          ),
                                        ),
                                        AnimatedContainer(
                                          duration:
                                              const Duration(milliseconds: 200),
                                          width: 24,
                                          height: 24,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: selected
                                                ? AppColors.parentBgColor
                                                : Colors.transparent,
                                            border: Border.all(
                                              color: selected
                                                  ? AppColors.parentBgColor
                                                  : Colors.white
                                                      .withOpacity(0.4),
                                              width: 2,
                                            ),
                                          ),
                                          child: selected
                                              ? const Icon(
                                                  Icons.check,
                                                  color: Colors.white,
                                                  size: 16,
                                                )
                                              : null,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      20.height,
                      SizedBox(
                        width: double.infinity,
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
                            onPressed: () async {
                              controller.setSelectedStatus(tempSelection);
                              await controller.getFilteredAssetRequests();
                              if (context.mounted) Navigator.of(context).pop();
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
                                  'Apply Filter',
                                  style:
                                      AppTextStyle.mediumNormalText.copyWith(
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
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _openAdvancedFilterBottomSheet(BuildContext context) {
    filterController.loadUsers(); // Call user API on filter icon click
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) {
        // Show different filter widget based on the current tab
  //       if (_tabController.index == 0) { // Asset Requests tab
  //         filterController.syncFiltersFromAssetsController(controller);
  //         return AssetFilterWidget(
  //           onApplyFilters: (filters) async {
  //             controller.setAdvancedFilters(
  //               user: filters['user'],
  //               userName: filters['userName'],
  //               priority: filters['priority'],
  //               requestType: filters['requestType'],
  //               status: filters['status'],
  //             );
  //             await controller.getAssetFilteredRequests();
  //           }, onClose: () {
  //             filterController.userSearchController.clear();
  //             filterController.isUserListVisible = false;
  //             filterController.update(['user_dropdown_update']);
  //            }, onClearAll: () {
  //              // Logic handled by Apply Filters
  //            },

  //         );
  //       } else { // Checkout Requests tab
  //         checkoutController.initTempFilters(); // Initialize staging variables
  //         checkoutController.fetchFilterDropdownData(); // Fetch categories and statuses on open
  //         return GetBuilder<AssetFilterController>(
  //           builder: (filterCtrl) {
  //             // Ensure users are loaded when checkout filter is opened
  //             if (filterCtrl.users.isEmpty && !filterCtrl.isLoadingUsers) {
  //               filterCtrl.loadUsers();
  //             }
  //             return GetBuilder<AssetCheckoutController>(
  //               id: 'checkout_filter_update',
  //               builder: (checkoutCtrl) {
  //                 return CheckoutFilterWidget(
  //                   onApplyFilters: (filters) async {
  //                     await checkoutCtrl.applyCheckoutFilters(filters: filters);
  //                   },
  //                 );
  //               },
  //             );
  //           },
  //         );
  //       }
  //     },
  //   ).then((_) {
  //     // Clear user search when bottom sheet is dismissed (clicks outside, etc.)
  //     filterController.userSearchController.clear();
  //     filterController.isUserListVisible = false;
  //     filterController.update(['user_dropdown_update']);
  //   });
  // }


  // Always Asset Requests filter
filterController.syncFiltersFromAssetsController(controller);
return AssetFilterWidget(
  onApplyFilters: (filters) async {
    controller.setAdvancedFilters(
      user: filters['user'],
      userName: filters['userName'],
      priority: filters['priority'],
      requestType: filters['requestType'],
      status: filters['status'],
    );
    await controller.getAssetFilteredRequests();
  },
  onClose: () {
    filterController.userSearchController.clear();
    filterController.isUserListVisible = false;
    filterController.update(['user_dropdown_update']);
  },
  onClearAll: () {},
);
      },
    ).then((_) {
      // Clear user search when bottom sheet is dismissed (clicks outside, etc.)
      filterController.userSearchController.clear();
      filterController.isUserListVisible = false;
      filterController.update(['user_dropdown_update']);
    });
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'pending':
      case 'pending_approval':
        return 'Pending Requests';
      case 'approved':
        return 'Approved Requests';
      case 'rejected':
        return 'Rejected Requests';
      case 'in_progress':
      case 'in progress':
        return 'In Progress Requests';
      case 'resolved':
        return 'Resolved Requests';
      case 'allocated':
        return 'Allocated Requests';
      case 'all':
      default:
        return 'Requests';
    }
  }
}