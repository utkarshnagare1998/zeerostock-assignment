import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:go_router/go_router.dart';
import 'package:office_book_app/features/asset_managment/controller/add_allocation_controller.dart';
import 'package:office_book_app/features/asset_managment/controller/assets_requiest_controller.dart';
import 'package:office_book_app/features/asset_managment/widget/all_requiest_card.dart';
import 'package:office_book_app/features/asset_managment/widget/allocated_asset_card.dart';
import 'package:office_book_app/features/asset_managment/widget/assets_alloketed.dart';
import 'package:office_book_app/features/asset_managment/widget/assets_requiest_pending_widget.dart';
import 'package:office_book_app/features/library/widget/library_shimmer_loader.dart';
import 'package:office_book_app/utils/pagination/pagination_widget.dart';
import 'package:office_book_app/utils/widgets/data_not_found/data_not_found_button_widget.dart';
import 'package:office_book_app/utils/widgets/hc_normal_appbar_widget.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/navigation/app_routes.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../bottom_nav_bar/bottom_navigation_handler.dart';

class AssetRequestScreen extends StatefulWidget with BackNavigationHandler {
  const AssetRequestScreen({super.key});

  @override
  State<AssetRequestScreen> createState() => _AssetRequestScreenState();
}

class _AssetRequestScreenState extends State<AssetRequestScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  final AssetsController controller = Get.put(AssetsController());
  final AddAllocationController addAllocationController =
      Get.find<AddAllocationController>();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      if (_tabController.indexIsChanging) return;
      switch (_tabController.index) {
        case 0:
          controller.getPendingAssets();
          break;
        case 1:
          controller.getApprovedRequiest();
          break;
        case 2:
          controller.getAllRequiest();
          break;
      }
    });
    controller.getPendingAssets();
  }

  @override
  Widget build(BuildContext context) {
    final List<Tab> tabs = [
      Tab(
        child: Text('Pending',
            style: AppTextStyle.mediumNormalText.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.white,
            )),
      ),
      Tab(
        child: Text('Approved',
            style: AppTextStyle.mediumNormalText.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.white,
            )),
      ),
      Tab(
        child: Text('All',
            style: AppTextStyle.mediumNormalText.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.white,
            )),
      ),
    ];

    return GetBuilder<AssetsController>(
      id:controller.assetsKey,
      builder: (controller) {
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

                          // Tab Views
                          Expanded(
                            child: TabBarView(
                              controller: _tabController,
                              children: [
                                // Pending Requests
                                controller.isLoaddingCount
                                    ? const LibraryShimmerLoader()
                                    : controller.pendingRequests.isEmpty
                                        ? const SingleChildScrollView(
                                            child: DataNotFoundButtonWidget(
                                              title: "No Pending Requests",
                                              buttonActive: false,
                                            ),
                                          )
                                        : RefreshIndicator.adaptive(
                                            color: AppColors.parentBgColor,
                                            backgroundColor:
                                                AppColors.cardBackgroundColor,
                                            onRefresh: () {
                                              return controller
                                                  .getPendingAssets();
                                            },
                                            child: PaginationWidget(
                                              totalRecords: controller
                                                  .totalPendingRecords,
                                              fetchData: controller
                                                  .fetchPendingRequests,
                                              itemBuilder: (context, index) {
                                                final reqList = controller.assetsPendingRequiersResponseModel?.requests;
                                                final fullReq = (reqList != null && index < reqList.length)
                                                    ? reqList[index]
                                                    : null;
                                                return AssetRequestCard(
                                                  onApprove: () async {
                                                    // Map logged-in user to approver entry ID from full request
                                                    String? approverEntryId;
                                                    try {
                                                      final storage = GetStorage();
                                                      final String? currentUserId = storage.read(LocalStorageKeyStrings.loggedInUserId);
                                                      if (currentUserId != null && fullReq?.approvers != null) {
                                                        final match = fullReq!.approvers!.firstWhere(
                                                          (a) => (a.approverId ?? '') == currentUserId,
                                                        );
                                                        approverEntryId = match.id;
                                                      }
                                                    } catch (_) {}

                                                    await controller.approvedRequiest(
                                                      requiestId: controller.pendingRequests[index].id.toString(),
                                                      approvedId: approverEntryId ?? controller.pendingRequests[index].approverId?.toString(),
                                                      status: "approved",
                                                    );
                                                  },
                                                  onReject: (value) async {
                                                    String? approverEntryId;
                                                    try {
                                                      final storage = GetStorage();
                                                      final String? currentUserId = storage.read(LocalStorageKeyStrings.loggedInUserId);
                                                      if (currentUserId != null && fullReq?.approvers != null) {
                                                        final match = fullReq!.approvers!.firstWhere(
                                                          (a) => (a.approverId ?? '') == currentUserId,
                                                        );
                                                        approverEntryId = match.id;
                                                      }
                                                    } catch (_) {}

                                                    await controller.approvedRequiest(
                                                      requiestId: controller.pendingRequests[index].id.toString(),
                                                      approvedId: approverEntryId ?? controller.pendingRequests[index].approverId?.toString(),
                                                      status: "rejected",
                                                      remarks: value,
                                                    );
                                                  },
                                                  request: controller
                                                      .pendingRequests[index],
                                                  fullRequest: fullReq,
                                                );
                                              },
                                              itemCount: (controller.assetsPendingRequiersResponseModel?.requests ?? []).length,
                                              noResultFound:
                                                  const DataNotFoundButtonWidget(),
                                              shimmer: const Center(
                                                child:
                                                    CircularProgressIndicator(
                                                  color:
                                                      AppColors.parentBgColor,
                                                ),
                                              ),
                                            ),
                                          ),

                                // Approved (Allocated Assets)

                                controller.isLoaddingCount
                                    ? const Center(
                                        child: CircularProgressIndicator(
                                          color: AppColors.parentBgColor,
                                        ),
                                      )
                                    : controller.allocatedAssets.isEmpty
                                        ? const SingleChildScrollView(
                                            child: DataNotFoundButtonWidget(
                                              title: "No Allocated Assets",
                                              buttonActive: false,
                                            ),
                                          )
                                        : RefreshIndicator.adaptive(
                                            color: AppColors.parentBgColor,
                                            backgroundColor:
                                                AppColors.cardBackgroundColor,
                                            onRefresh: () {
                                              return controller
                                                  .getApprovedRequiest();
                                            },
                                            child: PaginationWidget(
                                              totalRecords: controller
                                                  .totalApprovedRecords,
                                              fetchData: controller
                                                  .fetchApprovedRequests,
                                              itemBuilder: (context, index) {
                                                final reqList = controller.assetsApprovedRequiersResponseModel?.requests;
                                                final req = (reqList != null && index < reqList.length)
                                                    ? reqList[index]
                                                    : null;
                                                return AllocatedAssetCard(
                                                  asset: controller
                                                      .allocatedAssets[index],
                                                  fullRequest: req,
                                                  onAllocate: () async {
                                                    LocalStorageKeyStrings
                                                        .appNavKey
                                                        .currentContext!
                                                        .push(
                                                            AppRoutes
                                                                .addAllocationScreen,
                                                            extra: {
                                                          'memberName': controller
                                                              .allocatedAssets[
                                                                  index]
                                                              .memberName,
                                                          "assetType": controller
                                                              .allocatedAssets[
                                                                  index]
                                                              .assetType,
                                                          "assetRequestId":
                                                              controller
                                                                  .allocatedAssets[
                                                                      index]
                                                                  .assetRequestId
                                                        });
                                                    await addAllocationController
                                                        .allocateAssetSerialNo(
                                                      assetCategoryId:
                                                          controller
                                                              .allocatedAssets[
                                                                  index]
                                                              .id,
                                                    );
                                                  },
                                                );
                                              },
                                              itemCount: (controller.assetsApprovedRequiersResponseModel?.requests ?? []).length,
                                              noResultFound:
                                                  const DataNotFoundButtonWidget(),
                                              shimmer: const Center(
                                                child:
                                                    CircularProgressIndicator(
                                                  color:
                                                      AppColors.parentBgColor,
                                                ),
                                              ),
                                            ),
                                          ),

                                // All Requests

                                controller.isLoaddingCount
                                    ? const Center(
                                        child: CircularProgressIndicator(
                                          color: AppColors.parentBgColor,
                                        ),
                                      )
                                    : controller.allRequests.isEmpty
                                        ? const SingleChildScrollView(
                                            child: DataNotFoundButtonWidget(
                                              title: "No Requests Found",
                                              buttonActive: false,
                                            ),
                                          )
                                        : RefreshIndicator.adaptive(
                                            color: AppColors.parentBgColor,
                                            backgroundColor:
                                                AppColors.cardBackgroundColor,
                                            onRefresh: () {
                                              return controller
                                                  .getAllRequiest();
                                            },
                                            child: ListView.builder(
                                              itemCount: (controller.getAllRequiersResponseModel?.requests ?? []).length,
                                              itemBuilder: (context, index) {
                                                final reqList = controller.getAllRequiersResponseModel?.requests ?? [];
                                                if (index >= reqList.length) {
                                                  return const SizedBox.shrink();
                                                }
                                                final req = reqList[index];
                                                final minimal = GetAllocatedAsset(
                                                  memberName: [req.user?.firstName ?? '', req.user?.lastName ?? '']
                                                      .where((e) => e.isNotEmpty)
                                                      .join(' '),
                                                  assetType: req.assetCategory?.name ?? '-',
                                                  status: req.status ?? '-',
                                                  priority: req.priority ?? '-',
                                                );
                                                return GetAllAssetCard(
                                                  asset: minimal,
                                                  fullRequest: req,
                                                );
                                              },
                                            ),
                                          ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    )
                  ],
                ),

                // AppBar Title
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      HcNormalAppbarWidget(title: 'Assets Request'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
