import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:office_book_app/features/asset_managment/controller/asset_checkout_controller.dart';
import 'package:office_book_app/features/asset_managment/model/get_checkout_by_id_response.dart' as checkout_details;
import 'package:office_book_app/features/asset_managment/controller/new_assets_controller.dart';
import 'package:office_book_app/features/asset_managment/controller/repair_manager_action_controller.dart';
import 'package:office_book_app/features/asset_managment/controller/replacement_manager_action_controller.dart';
import 'package:office_book_app/features/asset_managment/controller/return_manager_action_controller.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/widgets/data_not_found/data_not_found_button_widget.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../controller/assets_requiest_controller.dart';
import '../controller/new_asset_manager_action_controller.dart';
import '../controller/retired_manager_action_controller.dart';
import '../model/asset_request_details_model.dart';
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
    _tabController = TabController(length: widget.isCheckout ? 2 : 3, vsync: this);

    _tabController.addListener(() {
      if (!widget.isCheckout) {
        final showManagerAction = managerController.areAllLevelsCompleted();
        if (!showManagerAction && _tabController.index == 2) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              _tabController.animateTo(1);
            }
          });
        }
      }

      if (_tabController.indexIsChanging) {
        expandedLevels.clear();
        assetcontroller.update([assetcontroller.assetsKey]);

        if (!widget.isCheckout && _tabController.previousIndex == 2) {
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
        }
      }
    });

    _fetchData();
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
        final bool showManagerAction =
            !widget.isCheckout && managerController.areAllLevelsCompleted();

        return Scaffold(
          backgroundColor: AppColors.backgroundColor,
          body: Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).padding.top,
            ),
            child: Column(
              children: [
                Container(
                  color: AppColors.parentBgColor,
                  child: SafeArea(
                    bottom: false,
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Row(
                            children: [
                              InkWell(
                                onTap: () => LocalStorageKeyStrings
                                    .appNavKey.currentContext
                                    ?.pop(),
                                child: const Icon(
                                  Icons.arrow_back_outlined,
                                  color: AppColors.white,
                                  size: 22,
                                ),
                              ),
                              12.width,
                              Expanded(
                                child: dashboardTitle(),
                              ),
                            ],
                          ),
                        ),
                        TabBar(
                          controller: _tabController,
                          indicatorColor: AppColors.white,
                          indicatorWeight: 3,
                          labelColor: AppColors.white,
                          unselectedLabelColor: AppColors.white.withOpacity(0.6),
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
                            if (showManagerAction)
                              const Tab(text: 'Manager Action'),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildRequestDetailsTab(),
                      _buildWorkflowTab(),
                      if (showManagerAction)
                        _buildManagerActionTab(),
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

        String requestName = '';
        if (requestDetails != null && requestDetails.items.isNotEmpty) {
          final category = requestDetails.items.first.assetCategory;
          final name = category.name ?? '';
          final subType = category.subType ?? '';

          if (name.isNotEmpty && subType.isNotEmpty) {
            requestName = ' - $name - $subType';
          } else if (name.isNotEmpty) {
            requestName = ' - $name';
          }
        }

        return Text(
          'Asset Request Details$requestName',
          style: AppTextStyle.mediumNormalText.copyWith(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppColors.white,
          ),
        );
      },
    );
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
                        text: controller.getFormattedAssetStatus(checkout.status),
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
                        '${checkout.user?.firstName ?? ''} ${checkout.user?.lastName ?? ''}'
                                .trim()
                                .isEmpty
                            ? 'N/A'
                            : '${checkout.user?.firstName ?? ''} ${checkout.user?.lastName ?? ''}'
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
                        checkout.asset!.assetCategory!.name ?? 'N/A'),
                    if (checkout.asset!.assetCategory?.subType != null)
                      _buildDetailRow('Sub Type',
                          checkout.asset!.assetCategory!.subType!),
                    _buildDetailRow('Unique Identifier',
                        checkout.asset!.uniqueIdentifier ?? 'N/A'),
                     if (checkout.asset!.serialNumber != null)
                      _buildDetailRow('Serial Number',
                          checkout.asset!.serialNumber!),
                        if (checkout.asset!.assetCategory?.code != null && checkout.asset!.assetCategory!.code!.isNotEmpty)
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
                        'Valid From', _formatDate(checkout.validFrom.toString())),
                    if (checkout.validTill != null)
                      _buildDetailRow(
                          'Valid Till', _formatDate(checkout.validTill.toString())),
                     if (checkout.createdAt != null)
                    _buildDetailRow(
                        'Created Date', _formatDate(checkout.createdAt.toString())),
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
                                color: AppColors.textGreyColor.withOpacity(0.3),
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
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 60,
                  color: AppColors.textGreyColor,
                ),
                20.height,
                Text(
                  'Failed to load request details',
                  style: AppTextStyle.mediumNormalText.copyWith(
                    color: AppColors.textGreyColor,
                  ),
                ),
              ],
            ),
          );
        }

        final request = newController.selectedAssetDetails!;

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
                      '${request.user.firstName ?? ''} ${request.user.middleName ?? ''} ${request.user.lastName ?? ''}'
                              .trim()
                              .isEmpty
                          ? 'N/A'
                          : '${request.user.firstName ?? ''} ${request.user.middleName ?? ''} ${request.user.lastName ?? ''}'
                              .trim().replaceAll(RegExp(r'\s+'), ' ')),
                  _buildDetailRow('Email', request.user.email ?? 'N/A'),
                  _buildDetailRow('Phone', request.user.phone ?? 'N/A'),
                ],
              ),
              20.height,

              _buildSectionCard(
                title: 'Request Information',
                children: [
                  if (request.items.isNotEmpty && request.items.first.assetCategory != null)
                    _buildDetailRow('Asset Category',
                        request.items.first.assetCategory.name ?? 'N/A'),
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
                      'Request Date', _formatDate(request.createdAt.toString())),
                  _buildDetailRow(
                      'Last Updated', _formatDate(request.updatedAt.toString())),
                ],
              ),
              20.height,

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
                              color: AppColors.textGreyColor.withOpacity(0.3),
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

              if (request.resolutionNotes != null &&
                  request.resolutionNotes.toString() != 'null' &&
                  request.resolutionNotes.toString().trim().isNotEmpty)
                Column(
                  children: [
                    _buildSectionCard(
                      title: 'Resolution Notes',
                      children: [
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.backgroundColor,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: AppColors.textGreyColor.withOpacity(0.3),
                            ),
                          ),
                          child: Text(
                            request.resolutionNotes.toString(),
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

             if (request.allocations != null && request.allocations.isNotEmpty) ...[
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
                  Icon(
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
            controller.workflowTriggerResponseModel!.data.isEmpty) {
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

        final workflowData = controller.workflowTriggerResponseModel!.data.first;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                workflowData.workflow.workflowTitle,
                style: AppTextStyle.mediumHeader.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.white,
                ),
              ),
              16.height,

              ...workflowData.levels.asMap().entries.map((entry) {
                final index = entry.key;
                final level = entry.value;
                final isLast = index == workflowData.levels.length - 1;
                return _buildWorkflowLevelCard(level, isLast, index, workflowData.levels);
              }).toList(),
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
  final isNotStarted = actualStatus.toLowerCase() == 'not started';
  final isExpanded = expandedLevels.contains(levelIndex);

  final currentUserId =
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
                  ? Colors.green.withOpacity(0.5)
                  : isRejected
                      ? Colors.red.withOpacity(0.5)
                      : isPending
                          ? Colors.orange.withOpacity(0.5)
                          : AppColors.textGreyColor.withOpacity(0.3),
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
                      color: _getStatusColor(actualStatus).withOpacity(0.2),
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
                      color: _getStatusColor(actualStatus).withOpacity(0.2),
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

              if (isExpanded && level.approvers.isNotEmpty) ...[
                const Divider(color: AppColors.textGreyColor, height: 24),
                ...level.approvers.map((approver) {
                  final currentUserId = GetStorage().read(LocalStorageKeyStrings.loggedInUserId);
                  bool isCurrentUserApprover = approver.approvedBy.id == currentUserId;
                  
                  final levelStatusPending = level.status.toLowerCase() == 'pending';
                  final approverStatusPending = approver.status.toLowerCase() == 'pending';
                  
                  final hasRejectedApprovers = level.approvers.any(
                    (a) => a.status.toLowerCase() == 'rejected'
                  );
   
                  bool canShowButtons = (isPending || levelStatusPending) && 
                                       approverStatusPending &&
                                       isCurrentUserApprover && 
                                       approver.canApprove == true &&
                                       !hasRejectedApprovers;

                  return _buildApproverRow(approver, canShowButtons, level);
                }).toList(),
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
          color: AppColors.textGreyColor.withOpacity(0.3),
        ),
    ],
  );
}


String _getActualLevelStatus(
    Level currentLevel, int currentIndex, List<Level> allLevels) {
  bool anyRejected = currentLevel.approvers
      .any((approver) => approver.status.toLowerCase() == 'rejected');

  if (anyRejected) {
    return 'rejected';
  }

  if (currentLevel.status.toLowerCase() == 'completed') {
    return 'completed';
  }

  bool allApproversCompleted = currentLevel.approvers.every((approver) =>
      approver.status.toLowerCase() == 'approved' ||
      approver.status.toLowerCase() == 'completed');

  if (allApproversCompleted && currentLevel.approvers.isNotEmpty) {
    return 'completed';
  }

  bool hasPendingApprovers = currentLevel.approvers
      .any((approver) => approver.status.toLowerCase() == 'pending');

  if (hasPendingApprovers) {
    if (currentIndex == 0) {
      return 'pending';
    }
    
    if (currentIndex > 0) {
      Level previousLevel = allLevels[currentIndex - 1];
      
      bool previousRejected = previousLevel.approvers
          .any((approver) => approver.status.toLowerCase() == 'rejected');
      
      if (previousRejected) {
        return 'not started';
      }
      
      bool previousCompleted =
          previousLevel.status.toLowerCase() == 'completed' ||
              previousLevel.approvers.every((approver) =>
                  approver.status.toLowerCase() == 'approved' ||
                  approver.status.toLowerCase() == 'completed');
      
      if (previousCompleted) {
        return 'pending';
      }
    }
  }

  if (currentLevel.status.toLowerCase() == 'pending') {
    if (currentIndex == 0) {
      return 'pending';
    }
    
    if (currentIndex > 0) {
      Level previousLevel = allLevels[currentIndex - 1];
      bool previousRejected = previousLevel.approvers
          .any((approver) => approver.status.toLowerCase() == 'rejected');
      
      if (!previousRejected) {
        bool previousCompleted =
            previousLevel.status.toLowerCase() == 'completed' ||
                previousLevel.approvers.every((approver) =>
                    approver.status.toLowerCase() == 'approved' ||
                    approver.status.toLowerCase() == 'completed');
        
        if (previousCompleted) {
          return 'pending';
        }
      }
    }
  }

  if (currentIndex > 0) {
    Level previousLevel = allLevels[currentIndex - 1];

    bool previousRejected = previousLevel.approvers
        .any((approver) => approver.status.toLowerCase() == 'rejected');

    if (previousRejected) {
      return 'not started';
    }

    bool previousCompleted =
        previousLevel.status.toLowerCase() == 'completed' ||
            previousLevel.approvers.every((approver) =>
                approver.status.toLowerCase() == 'approved' ||
                approver.status.toLowerCase() == 'completed');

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
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 60,
                  color: AppColors.textGreyColor,
                ),
                20.height,
                Text(
                  'Failed to load request details',
                  style: AppTextStyle.mediumNormalText.copyWith(
                    color: AppColors.textGreyColor,
                  ),
                ),
              ],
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
final firstName = approver.levelApprover.approverUser?.firstName?.trim();
final lastName  = approver.levelApprover.approverUser?.lastName?.trim();

final fullName = ((firstName?.isNotEmpty ?? false) || (lastName?.isNotEmpty ?? false))
    ? '${firstName ?? ''} ${lastName ?? ''}'.trim()
    : '-';

  final approverName = '${approver.approvedBy.firstName} ${approver.approvedBy.lastName}';
  final leavelApprover = level.recipientType.name;
  final isApproved = approver.status.toLowerCase() == 'approved';
  final isRejected = approver.status.toLowerCase() == 'rejected';
  final isPending = approver.status.toLowerCase() == 'pending';

  String? rejectionReason;
  if (approver.reason != null && approver.reason.toString().trim().isNotEmpty) {
    rejectionReason = approver.reason.toString();
  }
  
  bool canShowButtons = isPending && 
                       approver.canApprove == true &&
                       !level.approvers.any((a) => a.status.toLowerCase() == 'rejected');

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
              backgroundColor: AppColors.parentBgColor.withOpacity(0.3),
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
                    leavelApprover,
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
          children: [
            if (canShowButtons) ...[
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
                        onPressed: () async {
                          showDialog(
                            context: context,
                            barrierDismissible: false,
                            builder: (context) => const Center(
                              child: CircularProgressIndicator(
                                color: AppColors.parentBgColor,
                              ),
                            ),
                          );
                          await assetcontroller.approveWorkflowRequest(
                            clientId: widget.request ?? '',
                            approverId: approver.id,
                            requestId: widget.requestId,
                          );
                          if (context.mounted) Navigator.of(context).pop();
                          await _refreshWorkflowData();
                        },
                        icon: const Icon(Icons.check_circle, size: 16),
                        label: const Text(
                          'Approve',
                          style: TextStyle(fontSize: 12),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xff4ade80),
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
                            approverId: approver.id,
                            requestId: widget.requestId,
                          );
                        },
                        icon: const Icon(Icons.cancel, size: 16),
                        label: const Text(
                          'Reject',
                          style: TextStyle(fontSize: 12),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xffef4444),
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
                _formatWorkFlowDate(approver.updatedAt.toString()),
                style: AppTextStyle.mediumNormalText.copyWith(
                  fontSize: 11,
                  color: AppColors.textGreyColor,
                ),
              ),
            ],
          ),
        ],

        if (isRejected && rejectionReason != null && rejectionReason != 'null') ...[
          12.height,
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Color(0xffef4444).withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: Color(0xffef4444).withOpacity(0.3),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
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
          color: Colors.black.withOpacity(0.1),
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
          
          final assetName = assetCategory.name ?? 'N/A';
          final status = allocation.status;
          final serialNumber = asset.serialNumber ?? 'N/A';
          final uniqueIdentifier = asset.uniqueIdentifier;
          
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
                color: AppColors.textGreyColor.withOpacity(0.3),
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
                        assetName,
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
                        color: _getStatusColor(status).withOpacity(0.2),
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
                  _buildItemDetailRow('Assigned Date', _formatDate(createdAtStr)),
                if (updatedAtStr != null)
                  _buildItemDetailRow('Return Date', _formatDate(updatedAtStr)),
                _buildItemDetailRow('Asset Status', status),
              ],
            ),
          );
        }).toList(),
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
              value,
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
            color: Colors.black.withOpacity(0.1),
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

String _formatDate(String? isoDate) {
  if (isoDate == null || isoDate.isEmpty || isoDate == 'null') {
    return 'N/A';
  }
  
  try {
    return DateFormat('MM/dd/yyyy')
        .format(DateTime.parse(isoDate).toLocal());
  } catch (e) {
    return 'Invalid Date';
  }
}
String _formatWorkFlowDate(String? isoDate) {
  if (isoDate == null || isoDate.isEmpty || isoDate == 'null') {
    return 'N/A';
  }
  
  try {
    return DateFormat('MM/dd/yyyy, hh:mm a')
        .format(DateTime.parse(isoDate).toLocal());
  } catch (e) {
    return 'Invalid Date';
  }
}

  Color _getStatusColor(String? status) {
    if (status == null) return Colors.grey;

    switch (status.toLowerCase()) {
      case 'not started':
        return Color(0xff6b7280); 
      case 'pending':
        return Color(0xfffacc15);
      case 'allocated':
        return Color(0xff60a5fa);
      case 'approved':
      case 'completed':
        return Color(0xff4ade80);
      case 'rejected':
        return Color(0xffef4444);
      case 'replaced':
        return Color(0xff22d3ee);
      case 'in_progress':
      case 'in progress':
        return Color(0xffc084fc);
      case 'returned':
        return Color(0xff818cf8);
      case 'pending approval':
      case 'pending_approval':
        return Color(0xfffacc15);
      case 'disallocated':
        return Color(0xfffb923c);
      case 'resolved':
        return Color(0xff22c55e);
      case 'repaired':
        return Color(0xff2dd4bf);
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
