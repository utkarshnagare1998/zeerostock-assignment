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
import '../../bottom_nav_bar/bottom_navigation_handler.dart';
import '../controller/add_allocation_controller.dart';
import '../controller/assets_requiest_controller.dart';
import '../widget/all_requiest_card.dart';
import '../widget/allocated_asset_card.dart';
import '../widget/assets_alloketed.dart';
import '../widget/assets_requiest_pending_widget.dart';

class AssetRequestScreen extends StatefulWidget with BackNavigationHandler {
  const AssetRequestScreen({super.key});

  @override
  State<AssetRequestScreen> createState() => _AssetRequestScreenState();
}

class _AssetRequestScreenState extends State<AssetRequestScreen> {
  final AssetsController controller = Get.put(AssetsController());
  final AddAllocationController addAllocationController =
      Get.find<AddAllocationController>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.getSelectedStatus();
    });
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).viewPadding.bottom;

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
                      child: Padding(
                        padding: EdgeInsets.only(
                          top: 20,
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
                          child: _buildFilteredContent(controller),
                        ),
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
                        HcNormalAppbarWidget(title: 'Assets Request'),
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
                _buildFilterFab(context),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildFilteredContent(AssetsController controller) {
    if (controller.isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: AppColors.parentBgColor,
        ),
      );
    }

    if (controller.allAssetRequests.isEmpty) {
      return SingleChildScrollView(
        child: DataNotFoundButtonWidget(
          title: "No ${_getStatusLabel(controller.selectedStatus)} Found",
          buttonActive: false,
        ),
      );
    }

    return _buildRequestsList(controller);
  }

  Widget _buildRequestsList(AssetsController controller) {
    switch (controller.selectedStatus) {
      case 'pending':
        return _buildPendingList(controller);
      case 'approved':
        return _buildApprovedList(controller);
      case 'all':
      default:
        return _buildAllList(controller);
    }
  }

  Widget _buildPendingList(AssetsController controller) {
    return PaginationWidget(
      totalRecords: controller.totalPendingRecords,
      fetchData: controller.fetchPendingRequests,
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
        child: CircularProgressIndicator(
          color: AppColors.parentBgColor,
        ),
      ),
    );
  }

  Widget _buildApprovedList(AssetsController controller) {
    return PaginationWidget(
      totalRecords: controller.totalApprovedRecords,
      fetchData: controller.fetchApprovedRequests,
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
        child: CircularProgressIndicator(
          color: AppColors.parentBgColor,
        ),
      ),
    );
  }

  Widget _buildAllList(AssetsController controller) {
    return ListView.builder(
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
          assetType: req.items.first.assetCategory.name.name ?? '-',
          status: req.status ?? '-',
          priority: req.priority ?? '-',
        );
        return GetAllAssetCard(
          asset: minimal,
          fullRequest: req,
        );
      },
    );
  }

  Widget _buildFilterFab(BuildContext context) {
    return Positioned(
      right: 16,
      bottom: MediaQuery.of(context).viewPadding.bottom + 80,
      child: GestureDetector(
        onTap: () => _openFilterBottomSheet(context),
        child: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.parentBgColor,
                AppColors.parentBgColor.withOpacity(0.8),
              ],
            ),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppColors.parentBgColor.withOpacity(0.4),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Icon(
            Icons.filter_list_rounded,
            color: Colors.white,
            size: 24,
          ),
        ),
      ),
    );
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
        'value': 'pending',
        'label': 'Pending Requests',
        'icon': Icons.schedule_rounded,
        'color': Colors.orange,
      },
      {
        'value': 'approved',
        'label': 'Approved Requests',
        'icon': Icons.check_circle_rounded,
        'color': Colors.green,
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
                                  onTap: () {
                                    setState(() => tempSelection = statusValue);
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
                                            color: (statusData['color']
                                                    as Color)
                                                .withOpacity(0.15),
                                            borderRadius:
                                                BorderRadius.circular(12),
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

  String _getStatusLabel(String status) {
    switch (status) {
      case 'pending':
        return 'Pending Requests';
      case 'approved':
        return 'Approved Requests';
      case 'all':
      default:
        return 'Requests';
    }
  }
}