import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:go_router/go_router.dart';
import '../controller/asset_checkout_controller.dart';
 
import '../controller/new_assets_controller.dart';
import '../controller/repair_manager_action_controller.dart';
import '../controller/replacement_manager_action_controller.dart';
import '../controller/return_manager_action_controller.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/date_conversion.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/extension/sized_box_extension.dart';
import '../../../utils/widgets/data_not_found/data_not_found_button_widget.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../bottom_nav_bar/bottom_nav_bar_controller.dart';
import '../controller/assets_requiest_controller.dart';
import '../controller/new_asset_manager_action_controller.dart';
import '../controller/retired_manager_action_controller.dart';
import '../model/workflow_trigger_response_model.dart';
import 'new_asset_manager_action_widget.dart';

class AssetRequestDetailWithTabsScreen extends StatefulWidget {
  final String requestId;
  final String? request;
  final bool isCheckout;

  const AssetRequestDetailWithTabsScreen({
    super.key,
    required this.requestId,
    this.request,
    this.isCheckout = false,
  });

  @override
  State<AssetRequestDetailWithTabsScreen> createState() =>
      _AssetRequestDetailWithTabsScreenState();
}

class _AssetRequestDetailWithTabsScreenState
    extends State<AssetRequestDetailWithTabsScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  final NewAssetsController newAssetsController = Get.find<NewAssetsController>();
  final AssetsController assetcontroller = Get.find<AssetsController>();
  final NewAssetManagerActionController managerController =
      Get.find<NewAssetManagerActionController>();
  final AssetCheckoutController _checkoutController = Get.find<AssetCheckoutController>();
    final BottomNavBarController bottomNavBarController = Get.find<BottomNavBarController>();

  late final bool _hasManagerPermission;

  Future<void> _refreshWorkflowData() async {
    if (widget.request != null) {
      await assetcontroller.getWorkflowTriggerData(
        clientId: widget.request!,
        triggerId: widget.requestId,
      );
    }

    if (widget.isCheckout) {
      await _checkoutController.getCheckoutRequestDetails(widget.requestId);
    } else {
      newAssetsController.clearAssetDetails();
      await newAssetsController.getAssetRequestDetails(widget.requestId);

      if (managerController.areAllLevelsCompleted()) {
        managerController.initializeData(widget.requestId);
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _hasManagerPermission = bottomNavBarController.hasPermissionAction("ASRT", "allocate");
    
    final int tabLength = widget.isCheckout ? 2 : (_hasManagerPermission && managerController.areAllLevelsCompleted() ? 3 : 2);
    _tabController = TabController(length: tabLength, vsync: this);

    _tabController.addListener(_handleTabChange);

    _fetchData();
  }

  void _handleTabChange() {
    if (_tabController.indexIsChanging) {
      expandedLevels.clear();
      assetcontroller.update([assetcontroller.assetsKey]);

      if (!widget.isCheckout && _tabController.previousIndex == 2 && _hasManagerPermission) {
        try {
          final retiredController = Get.find<RetiredManagerActionController>();
          retiredController.clearData();
          final replacementController = Get.find<ReplacementManagerActionController>();
          replacementController.clearData();
          final returnController = Get.find<ReturnManagerActionController>();
          returnController.clearData();
          final repairController = Get.find<RepairManagerActionController>();
          repairController.clearData();
          final newController = Get.find<NewAssetManagerActionController>();
          newController.clearData();
        } catch (e) {
          // Silently fail if controllers are not found
        }
      }
    }
  }

  void _fetchData() async {
    if (!widget.isCheckout) {
      // Clear previous details to ensure fresh data is loaded
      newAssetsController.clearAssetDetails();
    }

    // Wait a bit to ensure the UI updates after clearing
    await Future.delayed(const Duration(milliseconds: 100));

    if (widget.isCheckout) {
      await _checkoutController.getCheckoutRequestDetails(widget.requestId);
    } else {
      await newAssetsController.getAssetRequestDetails(widget.requestId);
    }

    if (widget.request != null) {
      await assetcontroller.getWorkflowTriggerData(
        clientId: widget.request!,
        triggerId: widget.requestId,
      );
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    assetcontroller.clearWorkflowData();

    try {
      final retiredController = Get.find<RetiredManagerActionController>();
      retiredController.clearData();
     final replacementController = Get.find<ReplacementManagerActionController>();
      replacementController.clearData();
      final returnController = Get.find<ReturnManagerActionController>();
      returnController.clearData();
           final  repairController= Get.find<RepairManagerActionController>();
      repairController.clearData();
      final newController = Get.find<NewAssetManagerActionController>();
      newController.clearData();
  } catch (e) {
  }

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AssetsController>(
      id: assetcontroller.assetsKey,
      builder: (controller) {
        final bool showManagerTab =
            !widget.isCheckout &&
            _hasManagerPermission &&
            managerController.areAllLevelsCompleted();
        final bottomPadding = MediaQuery.of(context).viewPadding.bottom;

        final int expectedTabLength = widget.isCheckout ? 2 : (showManagerTab ? 3 : 2);
        if (_tabController.length != expectedTabLength) {
          final int currentIndex = _tabController.index;
          _tabController.dispose();
          _tabController = TabController(
            length: expectedTabLength,
            vsync: this,
            initialIndex: currentIndex < expectedTabLength ? currentIndex : 0,
          );
          _tabController.addListener(_handleTabChange);
        }

        return Scaffold(
          backgroundColor: AppColors.backgroundColor,
          body: Column(
            children: [
              Container(
                color: AppColors.parentBgColor,
                child: Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        20,
                        MediaQuery.of(context).viewPadding.top + 5,
                        20,
                        10,
                      ),
                      child: Row(
                        children: [
                          InkWell(
                            onTap: () {
                              LocalStorageKeyStrings
                                  .appNavKey.currentContext
                                  ?.pop();
                              newAssetsController.fetchAssetRequests;
                              newAssetsController.getAllAssetCategories();
                            },
                            child: const Icon(
                              Icons.arrow_back_outlined,
                              color: AppColors.white,
                              size: 22,
                            ),
                          ),
                          12.width,
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: dashboardTitle(),
                            ),
                          ),
                        ],
                      ),
                    ),
                    TabBar(
                      controller: _tabController,
                      indicatorColor: AppColors.white,
                      indicatorWeight: 3,
                      labelColor: AppColors.white,
                      unselectedLabelColor: AppColors.white.withValues(alpha:0.6),
                      labelStyle: AppTextStyle.mediumNormalText.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                      unselectedLabelStyle:
                          AppTextStyle.mediumNormalText.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.normal,
                      ),
                      tabs: [
                        const Tab(text: 'Request Details'),
                        const Tab(text: 'Workflow'),
                        if (showManagerTab)
                          const Tab(text: 'Manager Action'),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(bottom: bottomPadding),
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildRequestDetailsTab(),
                      _buildWorkflowTab(),
                      if (showManagerTab)
                        _buildManagerActionTab(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget dashboardTitle() {
    if (widget.isCheckout) {
      return GetBuilder<AssetCheckoutController>(
          id: _checkoutController.assetCheckoutKey,
          builder: (controller) {
            final details = controller.selectedCheckoutDetails;
            String requestName = '';
            if (details != null && details.asset != null) {
              final category = details.asset!.assetCategory;
              if (category != null) {
                requestName = category.name ?? '';
                if (category.subType != null) {
                  requestName += ' - ${category.subType}';
                }
              }
            }
            return Text(
              'Checkout Details - $requestName',
              style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.white,
              ),
              overflow: TextOverflow.ellipsis,
            );
          });
    }

    return GetBuilder<NewAssetsController>(
      id: newAssetsController.assetDetailsKey,
      builder: (detailsController) {
        final requestDetails = detailsController.selectedAssetDetails;

        final requestName = _getRequestHeaderName(requestDetails);

        return Text(
          'Asset Request Details${requestName.isEmpty ? '' : ' - $requestName'}',
          style: AppTextStyle.mediumNormalText.copyWith(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppColors.white,
          ),
        );
      },
    );
  }

  String _formatRequestHeaderName(dynamic name, dynamic subType) {
    final cleanName = name?.toString().trim() ?? '';
    final cleanSubType = subType?.toString().trim() ?? '';

    if (cleanName.isEmpty && cleanSubType.isEmpty) {
      return '';
    }
    if (cleanName.isEmpty) {
      return cleanSubType;
    }
    if (cleanSubType.isEmpty) {
      return cleanName;
    }

    return '$cleanName - $cleanSubType';
  }

  String _getRequestHeaderName(dynamic requestDetails) {
    if (requestDetails == null) {
      return '';
    }

    final resolvers = <String Function()>[
      () {
        final category = requestDetails.items.first.assetCategory;
        return _formatRequestHeaderName(category.name, category.subType);
      },
      () {
        final category = requestDetails.details.first.asset.assetCategory;
        return _formatRequestHeaderName(category.name, category.subType);
      },
      () {
        final category = requestDetails.allocations.first.asset.assetCategory;
        return _formatRequestHeaderName(category.name, category.subType);
      },
      () => requestDetails.details.first.asset.uniqueIdentifier.toString().trim(),
      () => requestDetails
          .allocations.first.asset.uniqueIdentifier
          .toString()
          .trim(),
    ];

    for (final resolve in resolvers) {
      try {
        final value = resolve();
        if (value.isNotEmpty) {
          return value;
        }
      } catch (_) {}
    }

    return '';
  }
  Widget _buildRequestDetailsTab() {
    if (widget.isCheckout) {
      return GetBuilder<AssetCheckoutController>(
        id: _checkoutController.assetCheckoutKey,
        builder: (controller) {
          if (controller.isLoadingDetails) {
            return const Center(
              child: CircularProgressIndicator(
                color: AppColors.parentBgColor,
              ),
            );
          }

          if (controller.selectedCheckoutDetails == null) {
            return const DataNotFoundButtonWidget(
              title: 'Failed to load checkout details',
            );
          }

          final checkout = controller.selectedCheckoutDetails!;
          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 15,horizontal: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: 'Status: ',
                        style: AppTextStyle.mediumNormalText.copyWith(
                          color: AppColors.textGreyColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      TextSpan(
                        text:
                            controller.getFormattedAssetStatus(checkout.status),
                        style: AppTextStyle.mediumNormalText.copyWith(
                          color: controller.getStatusColor(checkout.status),
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
                25.height,
                _buildSectionCard(
                  title: 'Requested by',
                  children: [
                    _buildDetailRow(
                        'Name',
                        [checkout.user?.firstName ?? '', checkout.user?.middleName?.toString() ?? '', checkout.user?.lastName ?? '']
                                .where((e) => e.isNotEmpty)
                                .join(' ')
                                .trim()
                                .isEmpty
                            ? 'N/A'
                            : [checkout.user?.firstName ?? '', checkout.user?.middleName?.toString() ?? '', checkout.user?.lastName ?? '']
                                .where((e) => e.isNotEmpty)
                                .join(' ')
                                .trim()),
                    _buildDetailRow('Email', checkout.user?.email ?? 'N/A'),
                    _buildDetailRow('Phone', checkout.user?.phone ?? 'N/A'),
                  ],
                ),
                20.height,
                if(checkout.asset != null)
                  _buildSectionCard(
                    title: 'Request Information',
                    children: [
                    if(checkout.asset!.assetCategory != null)
                        _buildDetailRow('Asset Category',
                            '${checkout.asset!.assetCategory!.name ?? 'N/A'}${checkout.asset!.assetCategory!.subType != null && checkout.asset!.assetCategory!.subType!.trim().isNotEmpty ? " - ${checkout.asset!.assetCategory!.subType}" : ""}'),
                      _buildDetailRow('Unique Identifier',
                          checkout.asset!.uniqueIdentifier ?? 'N/A'),
                      if (checkout.asset!.serialNumber != null)
                      _buildDetailRow('Serial Number',
                          checkout.asset!.serialNumber!),
                        if (checkout.asset?.assetCategory?.code != null && (checkout.asset?.assetCategory?.code?.isNotEmpty ?? false))
                      _buildDetailRow('Asset Code',
                          checkout.asset!.assetCategory!.code!),

                    ],
                  ),
                20.height,
                _buildSectionCard(
                  title: 'Date Information',
                  children: [
                    if (checkout.validFrom != null)
                    _buildDetailRow(
                        'Valid From', DateTimeConversion.formatBackendDateWithIST(checkout.validFrom.toString())),
                    if (checkout.validTill != null)
                      _buildDetailRow(
                          'Valid Till', DateTimeConversion.formatBackendDateWithIST(checkout.validTill.toString())),
                    if (checkout.createdAt != null)
                    _buildDetailRow(
                        'Created Date', DateTimeConversion.formatBackendDateWithIST(checkout.createdAt.toString())),
                  ],
                ),
                20.height,
                if (checkout.description != null &&
                    checkout.description!.trim().isNotEmpty)
                  Column(
                    children: [
                      _buildSectionCard(
                        title: 'Description',
                        children: [
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: AppColors.textGreyColor.withValues(alpha:0.3),
                              ),
                            ),
                            child: Text(
                              checkout.description!,
                              style: AppTextStyle.mediumNormalText.copyWith(
                                fontSize: 14,
                                color: AppColors.white,
                                height: 1.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                      20.height,
                    ],
                  ),

              ],
            ),
          );
        },
      );
    }

    return GetBuilder<NewAssetsController>(
      id: newAssetsController.assetDetailsKey,
      builder: (newController) {
        if (newController.isLoadingDetails) {
          return const Center(
            child: CircularProgressIndicator(
              color: AppColors.parentBgColor,
            ),
          );
        }

        if (newController.selectedAssetDetails == null) {
          return const Center(
            child: DataNotFoundButtonWidget(
              title: 'Failed to load request details',
              buttonActive: false,
            ),
          );
        }

        final request = newController.selectedAssetDetails!;
        final hasSectionsAfterDate =
            (request.items.isNotEmpty &&
                (request.items.first.estimatedUnitCost != null ||
                    request.totalEstimatedCost != null)) ||
            (request.description != null &&
                request.description.toString().trim().isNotEmpty) ||
            request.allocations.isNotEmpty;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
             

              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: 'Status: ',
                      style: AppTextStyle.mediumNormalText.copyWith(
                        color: AppColors.textGreyColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    TextSpan(
                      text: getFormattedAssetStatus(request.status),
                      style: AppTextStyle.mediumNormalText.copyWith(
                  color:_getStatusColor(request.status),
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
              25.height,

              _buildSectionCard(
                title: 'Requested by',
                children: [
                  _buildDetailRow('Name',
                      '${request.requestedBy.firstName } ${request.requestedBy.middleName ?? ''} ${request.requestedBy.lastName }'
                              .trim()
                              .isEmpty
                          ? 'N/A'
                          : '${request.requestedBy.firstName } ${request.requestedBy.middleName ?? ''} ${request.requestedBy.lastName }'
                              .trim().replaceAll(RegExp(r'\s+'), ' ')),
                  _buildDetailRow('Email', request.requestedBy.email),
                  _buildDetailRow('Phone', request.requestedBy.phone ),
                ],
              ),
              20.height,

              _buildSectionCard(
                title: 'Request Information',
                children: [
                  if (request.items.isNotEmpty)
                    _buildDetailRow('Asset Category',
                        '${request.items.first.assetCategory.name }${request.items.first.assetCategory.subType != null && request.items.first.assetCategory.subType.toString().trim().isNotEmpty ? " - ${request.items.first.assetCategory.subType}" : ""}'),
                  _buildDetailRow(
                      'Priority',
                      request.priority.toString().isNotEmpty
                          ? _formatStatus(request.priority.toString())
                          : 'N/A'),
                  _buildDetailRow(
                      'Request Type',
                      request.requestType.toString().isNotEmpty
                          ? _formatStatus(request.requestType.toString())
                          : 'N/A'),
                  if (request.items.isNotEmpty)
                    _buildDetailRow(
                        'Quantity', request.items.first.quantity.toString()),
                ],
              ),
              20.height,
              _buildSectionCard(
                title: 'Date Information',
                children: [
                  _buildDetailRow(
                      'Request Date', DateTimeConversion.formatBackendDateWithIST(request.createdAt.toString())),
                  _buildDetailRow(
                      'Last Updated', DateTimeConversion.formatBackendDateWithIST(request.updatedAt.toString())),
                ],
              ),
              SizedBox(height: hasSectionsAfterDate ? 20 : 8),

              if (request.items.isNotEmpty &&
                  (request.items.first.estimatedUnitCost != null ||
                      request.totalEstimatedCost != null))
                Column(
                  children: [
                    _buildSectionCard(
                      title: 'Cost Information',
                      children: [
                        if (request.items.first.estimatedUnitCost != null)
                          _buildDetailRow('Estimated Unit Cost',
                              '₹${request.items.first.estimatedUnitCost}'),
                        if (request.items.first.estimatedTotalCost != null)
                          _buildDetailRow('Item Total Cost',
                              '₹${request.items.first.estimatedTotalCost}'),
                        if (request.totalEstimatedCost != null)
                          _buildDetailRow('Total Estimated Cost',
                              '₹${request.totalEstimatedCost}'),
                      ],
                    ),
                    20.height,
                  ],
                ),

              if (request.description != null &&
                  request.description.toString().trim().isNotEmpty)
                Column(
                  children: [
                    _buildSectionCard(
                      title: 'Description',
                      children: [
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: AppColors.textGreyColor.withValues(alpha:0.3),
                            ),
                          ),
                          child: Text(
                            request.description.toString(),
                            style: AppTextStyle.mediumNormalText.copyWith(
                              fontSize: 14,
                              color: AppColors.white,
                              height: 1.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                    20.height,
                  ],
                ),

              

             if (request.allocations.isNotEmpty) ...[
                _buildAllocatedItemsSection(request.allocations),
                20.height,
              ],
            ],
          ),
        );
      },
    );
  }

  Set<int> expandedLevels = {};

  Widget _buildWorkflowTab() {
    return GetBuilder<AssetsController>(
      id: assetcontroller.assetsKey,
      builder: (controller) {
        if (controller.isLoadingWorkflow) {
          return const Center(
            child: CircularProgressIndicator(
              color: AppColors.parentBgColor,
            ),
          );
        }

        if (controller.workflowError != null) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
              const    Icon(
                    Icons.error_outline,
                    size: 60,
                    color: AppColors.textGreyColor,
                  ),
                  20.height,
                  Text(
                    controller.workflowError!,
                    textAlign: TextAlign.center,
                    style: AppTextStyle.mediumNormalText.copyWith(
                      fontSize: 14,
                      color: AppColors.textGreyColor,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        if (controller.workflowTriggerResponseModel == null ||
            controller.workflowTriggerResponseModel!.data!.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.work_history_outlined,
                    size: 60,
                    color: AppColors.textGreyColor,
                  ),
                  20.height,
                  Text(
                    'No workflow information available',
                    textAlign: TextAlign.center,
                    style: AppTextStyle.mediumNormalText.copyWith(
                      fontSize: 14,
                      color: AppColors.textGreyColor,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        final workflowData = controller.workflowTriggerResponseModel!.data!.first;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                workflowData.workflow!.workflowTitle!,
                style: AppTextStyle.mediumHeader.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.white,
                ),
              ),
              16.height,

              ...workflowData.levels!.asMap().entries.map((entry) {
                final index = entry.key;
                final level = entry.value;
                final isLast = index == workflowData.levels!.length - 1;
                return _buildWorkflowLevelCard(level, isLast, index, workflowData.levels!);
              }),
            ],
          ),
        );
      },
    );
  }

  Widget _buildWorkflowLevelCard(
      Level level, bool isLast, int levelIndex, List<Level> allLevels) {

  String actualStatus =
      _getActualLevelStatus(level, levelIndex, allLevels);

    final isCompleted = actualStatus.toLowerCase() == 'completed';
    final isRejected = actualStatus.toLowerCase() == 'rejected';
    final isPending = actualStatus.toLowerCase() == 'pending';
    final isExpanded = expandedLevels.contains(levelIndex);

    GetStorage().read(LocalStorageKeyStrings.loggedInUserId);

    return Column(
      children: [
        InkWell(
          onTap: () {
            if (isExpanded) {
              expandedLevels.remove(levelIndex);
            } else {
              expandedLevels.add(levelIndex);
            }
            assetcontroller.update([assetcontroller.assetsKey]);
          },
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.cardBackgroundColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isCompleted
                    ? Colors.green.withValues(alpha:0.5)
                    : isRejected
                        ? Colors.red.withValues(alpha:0.5)
                        : isPending
                            ? Colors.orange.withValues(alpha:0.5)
                            : AppColors.textGreyColor.withValues(alpha:0.3),
                width: 2,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: _getStatusColor(actualStatus).withValues(alpha:0.2),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isCompleted
                            ? Icons.check_circle
                            : isRejected
                                ? Icons.cancel
                                : isPending
                                    ? Icons.schedule
                                    : Icons.lock_outline,
                        color: _getStatusColor(actualStatus),
                        size: 20,
                      ),
                    ),
                    12.width,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Level ${level.placementOrder}',
                            style: AppTextStyle.mediumNormalText.copyWith(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.white,
                            ),
                          ),
                          if (level.role?.name != null &&
                              (level.role?.name?.trim() ?? '').isNotEmpty)
                            Text(
                              level.role?.name ?? '',
                              style: AppTextStyle.mediumNormalText.copyWith(
                                fontSize: 12,
                                color: AppColors.textGreyColor,
                              ),
                            ),
                        ],
                      ),
                    ),
                    Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: _getStatusColor(actualStatus).withValues(alpha:0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        actualStatus.toUpperCase(),
                        style: AppTextStyle.mediumNormalText.copyWith(
                          fontSize: 11,
                          color: _getStatusColor(actualStatus),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    8.width,
                    Icon(
                      isExpanded
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_down,
                      color: AppColors.white,
                      size: 24,
                    ),
                  ],
                ),

                if (isExpanded && (level.approvers?.isNotEmpty ?? false)) ...[
                  const Divider(color: AppColors.textGreyColor, height: 24),
                  ...level.approvers!.map((approver) {
                    final hasRejectedApprovers = level.approvers!
                        .any((a) => a.status!.toLowerCase() == 'rejected');

                    bool canShowButtons = isPending &&
                        approver.canApprove == true &&
                        !['approved', 'rejected']
                            .contains(approver.status!.toLowerCase()) &&
                        !hasRejectedApprovers;

                    return _buildApproverRow(approver, canShowButtons, level);
                  }),
                ],
              ],
            ),
          ),
        ),
        if (!isLast)
          Container(
            margin: const EdgeInsets.symmetric(vertical: 8),
            height: 30,
            width: 2,
            color: AppColors.textGreyColor.withValues(alpha:0.3),
          ),
      ],
    );
  }


  String _getActualLevelStatus(
      Level currentLevel, int currentIndex, List<Level> allLevels) {
    bool anyRejected = currentLevel.approvers!
        .any((approver) => approver.status!.toLowerCase() == 'rejected');

    if (anyRejected) {
      return 'rejected';
    }

    if (currentLevel.status!.toLowerCase() == 'completed') {
      return 'completed';
    }

    bool allApproversCompleted = currentLevel.approvers!.every((approver) =>
        approver.status!.toLowerCase() == 'approved' ||
        approver.status!.toLowerCase() == 'completed');

    if (allApproversCompleted && (currentLevel.approvers?.isNotEmpty ?? false)) {
      return 'completed';
    }

    bool hasPendingApprovers = currentLevel.approvers!
        .any((approver) => approver.status!.toLowerCase() == 'pending');

    if (hasPendingApprovers) {
      if (currentIndex == 0) {
        return 'pending';
      }

      if (currentIndex > 0) {
        Level previousLevel = allLevels[currentIndex - 1];

        bool previousRejected = previousLevel.approvers!
            .any((approver) => approver.status!.toLowerCase() == 'rejected');

        if (previousRejected) {
          return 'not started';
        }

        bool previousCompleted =
            previousLevel.status!.toLowerCase() == 'completed' ||
                previousLevel.approvers!.every((approver) =>
                    approver.status!.toLowerCase() == 'approved' ||
                    approver.status!.toLowerCase() == 'completed');

        if (previousCompleted) {
          return 'pending';
        }
      }
    }

    if (currentLevel.status!.toLowerCase() == 'pending') {
      if (currentIndex == 0) {
        return 'pending';
      }

      if (currentIndex > 0) {
        Level previousLevel = allLevels[currentIndex - 1];
        bool previousRejected = previousLevel.approvers!
            .any((approver) => approver.status!.toLowerCase() == 'rejected');

        if (!previousRejected) {
          bool previousCompleted =
              previousLevel.status!.toLowerCase() == 'completed' ||
                  previousLevel.approvers!.every((approver) =>
                      approver.status!.toLowerCase() == 'approved' ||
                      approver.status!.toLowerCase() == 'completed');

          if (previousCompleted) {
            return 'pending';
          }
        }
      }
    }

    if (currentIndex > 0) {
      Level previousLevel = allLevels[currentIndex - 1];

      bool previousRejected = previousLevel.approvers!
          .any((approver) => approver.status!.toLowerCase() == 'rejected');

      if (previousRejected) {
        return 'not started';
      }

      bool previousCompleted =
          previousLevel.status!.toLowerCase() == 'completed' ||
              previousLevel.approvers!.every((approver) =>
                  approver.status!.toLowerCase() == 'approved' ||
                  approver.status!.toLowerCase() == 'completed');

      if (!previousCompleted) {
        return 'not started';
      }
    }

    return 'not started';
  }

  Widget _buildManagerActionTab() {
    return GetBuilder<NewAssetsController>(
      id: newAssetsController.assetDetailsKey,
      builder: (newController) {
        if (newController.isLoadingDetails) {
          return const Center(
            child: CircularProgressIndicator(
              color: AppColors.parentBgColor,
            ),
          );
        }

        if (newController.selectedAssetDetails == null) {
          return const Center(
            child: DataNotFoundButtonWidget(
              title: 'Failed to load request details',
              buttonActive: false,
            ),
          );
        }
        if (widget.requestId.isEmpty || widget.request == null) {
          return Center(
            child: Text(
              'Invalid request data',
              style: AppTextStyle.mediumNormalText.copyWith(
                color: AppColors.textGreyColor,
              ),
            ),
          );
        }

        return NewAssetManagerActionWidget(
          requestId: widget.requestId,
          clientId: widget.request,
        );
      },
    );
  }
Widget _buildApproverRow(Approver approver, bool showActionButtons, Level level) {
    final firstName = approver.levelApprover!.approverUser?.firstName?.trim();
final lastName  = approver.levelApprover!.approverUser?.lastName?.trim();

final fullName = ((firstName?.isNotEmpty ?? false) || (lastName?.isNotEmpty ?? false))
            ? '${firstName ?? ''} ${lastName ?? ''}'.trim()
            : '-';

  final approverName = '${approver.approvedBy!.firstName} ${approver.approvedBy!.lastName}';
    final leavelApprover = level.recipientType!.name;
    final isApproved = approver.status!.toLowerCase() == 'approved';
    final isRejected = approver.status!.toLowerCase() == 'rejected';
    final isPending = approver.status!.toLowerCase() == 'pending';
    String? rejectionReason;
  if (approver.reason != null && approver.reason.toString().trim().isNotEmpty) {
      rejectionReason = approver.reason.toString();
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.backgroundColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: AppColors.parentBgColor.withValues(alpha:0.3),
                child: Text(
                  fullName != '-' && fullName.isNotEmpty
                      ? fullName[0].toUpperCase()
                      : 'U',
                  style: AppTextStyle.mediumNormalText.copyWith(
                    color: AppColors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ),
              12.width,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      fullName,
                      style: AppTextStyle.mediumNormalText.copyWith(
                        fontSize: 15,
                        color: AppColors.white,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    4.height,
                    Text(
                      leavelApprover!,
                      style: AppTextStyle.mediumNormalText.copyWith(
                        fontSize: 13,
                        color: AppColors.textGreyColor,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            

            ],
          ),
          10.height,
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (showActionButtons) ...[
                8.width,
                Flexible(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.end,
                    children: [
                      SizedBox(
                        height: 36,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            assetcontroller.approveWorkflowRequest(
                              clientId: widget.request ?? '',
                              approverId: approver.id!,
                              requestId: widget.requestId,
                            );
                          },
                          icon: const Icon(Icons.check_circle, size: 16),
                          label: const Text(
                            'Approve',
                            style: TextStyle(fontSize: 12),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor:const Color(0xff4ade80),
                            foregroundColor: AppColors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                            elevation: 0,
                          ),
                        ),
                      ),
                      SizedBox(
                        height: 36,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            assetcontroller.showRejectDialog(
                              context: context,
                              clientId: widget.request ?? '',
                              approverId: approver.id!,
                              requestId: widget.requestId,
                            );
                          },
                          icon: const Icon(Icons.cancel, size: 16),
                          label: const Text(
                            'Reject',
                            style: TextStyle(fontSize: 12),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xffef4444),
                            foregroundColor: AppColors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                            elevation: 0,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),

          if (!isPending && (isApproved || isRejected)) ...[
            12.height,
            Row(
              children: [
                Icon(
                  isApproved ? Icons.check_circle : Icons.cancel,
                  size: 16,
                  color: _getStatusColor(approver.status),
                ),
                8.width,
                Text(
                  isApproved ? "Approved By :" : "Rejected By :",
                  style: AppTextStyle.mediumNormalText.copyWith(
                    fontSize: 13,
                    color: _getStatusColor(approver.status),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                8.width,
                Text(
                  approverName,
                  style: AppTextStyle.mediumNormalText.copyWith(
                    fontSize: 12,
                    color: AppColors.white,
                  ),
                ),
                8.width,
              ],
            ),
            Row(
              children: [
                Text(
                  "Date Information :",
                  style: AppTextStyle.mediumNormalText.copyWith(
                    fontSize: 12,
                    color: AppColors.white,
                  ),
                ),
                6.width,
                Text(
                  DateTimeConversion.formatBackendDateTimeWithIST(approver.updatedAt?.toString()),
                  style: AppTextStyle.mediumNormalText.copyWith(
                    fontSize: 11,
                    color: AppColors.textGreyColor,
                  ),
                ),
              ],
            ),
          ],
          if (isRejected &&
              rejectionReason != null &&
              rejectionReason != 'null') ...[
            12.height,
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xffef4444).withValues(alpha:0.3),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: const Color(0xffef4444).withValues(alpha:0.3),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
             const     Icon(
                    Icons.info_outline,
                    size: 16,
                    color: Color(0xffef4444),
                  ),
                  8.width,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Reason: $rejectionReason',
                          style: AppTextStyle.mediumNormalText.copyWith(
                            fontSize: 12,
                            color: AppColors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
  Widget _buildAllocatedItemsSection(List allocations) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackgroundColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha:0.1),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Allocated Items (${allocations.length})',
            style: AppTextStyle.mediumNormalText.copyWith(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.white,
            ),
          ),
          const Divider(color: AppColors.textGreyColor, height: 20),
          ...allocations.map((allocation) {
            final asset = allocation.asset;
            final assetCategory = asset.assetCategory;

            final status = allocation.status;
            final String serialNumber = _normalizeValue(asset.serialNumber);
            final String uniqueIdentifier = _normalizeValue(asset.uniqueIdentifier);

            String? createdAtStr;
            String? updatedAtStr;

            try {
              createdAtStr = allocation.assignedDate.toString();
              updatedAtStr = allocation.returnDate?.toString();
            } catch (e) {
              createdAtStr = null;
              updatedAtStr = null;
            }

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.backgroundColor,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppColors.textGreyColor.withValues(alpha:0.3),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '${assetCategory.name ?? 'Unknown'}${assetCategory.subType != null && assetCategory.subType.toString().trim().isNotEmpty ? " - ${assetCategory.subType}" : ""}',
                          style: AppTextStyle.mediumNormalText.copyWith(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.white,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: _getStatusColor(status).withValues(alpha:0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          status.toUpperCase(),
                          style: AppTextStyle.mediumNormalText.copyWith(
                            fontSize: 11,
                            color: _getStatusColor(status),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Divider(color: AppColors.textGreyColor, height: 16),
                  _buildItemDetailRow('Serial Number', serialNumber),
                  _buildItemDetailRow('Unique ID', uniqueIdentifier),
                  if (createdAtStr != null)
                  _buildItemDetailRow('Assigned Date',DateTimeConversion.formatBackendDateWithIST(createdAtStr.toString())),
                  if (updatedAtStr != null)
                  _buildItemDetailRow('Return Date', DateTimeConversion.formatBackendDateWithIST(updatedAtStr.toString())),
                  _buildItemDetailRow('Asset Status', _normalizeValue(status)),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildItemDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 13,
                color: AppColors.textGreyColor,
              ),
            ),
          ),
          Expanded(
            child: Text(
              _normalizeValue(value),
              style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 13,
                color: AppColors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _normalizeValue(String? value) {
    final trimmed = value?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      return '--';
    }
    final lower = trimmed.toLowerCase();
    if (lower == 'null' || lower == 'n/a' || lower == 'na') {
      return '--';
    }
    return trimmed;
  }

  Widget _buildSectionCard({
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackgroundColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTextStyle.mediumNormalText.copyWith(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.white,
            ),
          ),
          const Divider(color: AppColors.textGreyColor, height: 20),
          ...children,
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 14,
                color: AppColors.textGreyColor,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 14,
                color: AppColors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }



  Color _getStatusColor(String? status) {
    if (status == null) return Colors.grey;

    switch (status.toLowerCase()) {
      case 'not started':
        return const Color(0xff6b7280);
      case 'pending':
        return const Color(0xfffacc15);
      case 'allocated':
        return const Color(0xff60a5fa);
      case 'approved':
      case 'completed':
        return const Color(0xff4ade80);
      case 'rejected':
        return const Color(0xffef4444);
      case 'replaced':
        return const Color(0xff22d3ee);
      case 'in_progress':
      case 'in progress':
        return const Color(0xffc084fc);
      case 'returned':
        return const Color(0xff818cf8);
      case 'pending approval':
      case 'pending_approval':
        return const Color(0xfffacc15);
      case 'disallocated':
        return const Color(0xfffb923c);
      case 'resolved':
        return const Color(0xff22c55e);
      case 'repaired':
        return const Color(0xff2dd4bf);
      default:
        return AppColors.lightGrey;
    }
  }

  String getFormattedAssetStatus(String? status) {
    if (status == null || status.isEmpty) return 'Unknown';

    final cleanStatus = status.trim().toLowerCase();

    final statusValue =
        cleanStatus.contains('.') ? cleanStatus.split('.').last : cleanStatus;

    switch (statusValue) {
      case 'not started':
        return 'Not Started';
      case 'pending':
        return 'Pending';
      case 'in_progress':
      case 'inprogress':
        return 'In Progress';
      case 'allocated':
        return 'Allocated';
      case 'approved':
        return 'Approved';
      case 'completed':
        return 'Completed';
      case 'rejected':
        return 'Rejected';
      case 'replaced':
        return 'Replaced';
      case 'returned':
        return 'Returned';
      case 'pending_approval':
      case 'pendingapproval':
        return 'Pending Approval';
      case 'resolved':
        return 'Resolved';
      case 'repaired':
        return 'Repaired';
      case 'disallocated':
        return 'Disallocated';
      default:
        return statusValue
            .split('_')
            .map((word) => word[0].toUpperCase() + word.substring(1))
            .join(' ');
    }
  }

  String _formatStatus(String status) {
    return status.substring(0, 1).toUpperCase() +
        status.substring(1).toLowerCase();
  }
}
