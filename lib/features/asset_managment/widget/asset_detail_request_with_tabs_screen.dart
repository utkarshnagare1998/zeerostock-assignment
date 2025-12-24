import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:office_book_app/features/asset_managment/controller/new_assets_controller.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../controller/assets_requiest_controller.dart';
import '../model/asset_request_details_model.dart';
import '../model/workflow_trigger_response_model.dart';

class AssetRequestDetailWithTabsScreen extends StatefulWidget {
  final String requestId;
  final String? request;

  const AssetRequestDetailWithTabsScreen({
    super.key,
    required this.requestId,
    this.request,
  });

  @override
  State<AssetRequestDetailWithTabsScreen> createState() =>
      _AssetRequestDetailWithTabsScreenState();
}

class _AssetRequestDetailWithTabsScreenState
    extends State<AssetRequestDetailWithTabsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final NewAssetsController controller = Get.find<NewAssetsController>();
    final AssetsController assetcontroller = Get.find<AssetsController>();


  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _fetchData();
  }

  void _fetchData() async {
    await controller.getAssetRequestDetails(widget.requestId);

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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AssetsController>(
      id: assetcontroller.assetsKey,
      builder: (controller) {
        return Scaffold(
          backgroundColor: AppColors.backgroundColor,
          body: Column(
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
                                  .appNavKey.currentContext?.pop(),
                              child: const Icon(
                                Icons.arrow_back_outlined,
                                color: AppColors.white,
                                size: 22,
                              ),
                            ),
                            12.width,
                            Expanded(
                              child: Text(
                                'Asset Request Details',
                                style: AppTextStyle.mediumNormalText.copyWith(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.white,
                                ),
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
                        tabs: const [
                          Tab(text: 'Request Details'),
                          Tab(text: 'Workflow'),
                          Tab(text: 'Manager Action'),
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
                    _buildManagerActionTab(),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRequestDetailsTab() {
    return GetBuilder<NewAssetsController>(
      id: controller.assetDetailsKey,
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
                      '${request.user.firstName ?? ''} ${request.user.lastName ?? ''}'.trim().isEmpty ? 'N/A' : '${request.user.firstName ?? ''} ${request.user.lastName ?? ''}'.trim()),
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
                  _buildDetailRow('Priority', request.priority.isNotEmpty ? _formatStatus(request.priority) : 'N/A'),
                  _buildDetailRow(
                      'Request Type', request.requestType.isNotEmpty ? _formatStatus(request.requestType) : 'N/A'),
                  if (request.items.isNotEmpty)
                    _buildDetailRow(
                        'Quantity', request.items.first.quantity.toString()),
                ],
              ),
              20.height,

              _buildSectionCard(
                title: 'Date Information',
                children: [
                  _buildDetailRow('Request Date', _formatDate(request.createdAt)),
                  _buildDetailRow('Last Updated', _formatDate(request.updatedAt)),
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
                            color: AppColors.backgroundColor,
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
                  Icon(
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
                'Asset Request',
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
                return _buildWorkflowLevelCard(level, isLast);
              }).toList(),
            ],
          ),
        );
      },
    );
  }

  Widget _buildManagerActionTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.cardBackgroundColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.admin_panel_settings_outlined,
                  size: 60,
                  color: AppColors.textGreyColor,
                ),
                20.height,
                Text(
                  'Manager action features will be displayed here',
                  textAlign: TextAlign.center,
                  style: AppTextStyle.mediumNormalText.copyWith(
                    fontSize: 14,
                    color: AppColors.textGreyColor,
                  ),
                ),
                20.height,
                Text(
                  'This section can include:\n• Approve/Reject actions\n• Reassignment options\n• Comments/Notes\n• Status updates',
                  textAlign: TextAlign.center,
                  style: AppTextStyle.mediumNormalText.copyWith(
                    fontSize: 13,
                    color: AppColors.textGreyColor.withOpacity(0.7),
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWorkflowLevelCard(Level level, bool isLast) {
    final isCompleted = level.status.toLowerCase() == 'completed';
    final isPending = level.status.toLowerCase() == 'pending';

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.cardBackgroundColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isCompleted
                  ? Colors.green.withOpacity(0.5)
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
                      color: _getStatusColor(level.status).withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isCompleted
                          ? Icons.check_circle
                          : isPending
                              ? Icons.schedule
                              : Icons.radio_button_unchecked,
                      color: _getStatusColor(level.status),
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
                        if (level.role != null)
                          Text(
                            level.role!.name,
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
                      color: _getStatusColor(level.status).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      level.status.toUpperCase(),
                      style: AppTextStyle.mediumNormalText.copyWith(
                        fontSize: 11,
                        color: _getStatusColor(level.status),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              if (level.approvers.isNotEmpty) ...[
                const Divider(color: AppColors.textGreyColor, height: 24),
                ...level.approvers.map((approver) {
                  return _buildApproverRow(approver);
                }).toList(),
              ],
            ],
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

  Widget _buildApproverRow(Approver approver) {
    final fullName =
        "${approver.approvedBy.firstName} ${approver.approvedBy.lastName}";
    final isApproved = approver.status.toLowerCase() == 'approved';
    final isRejected = approver.status.toLowerCase() == 'rejected';
    final isPending = approver.status.toLowerCase() == 'pending';

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.backgroundColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: AppColors.parentBgColor.withOpacity(0.3),
            child: Text(
              fullName.substring(0, 1).toUpperCase(),
              style: AppTextStyle.mediumNormalText.copyWith(
                color: AppColors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          12.width,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  fullName,
                  style: AppTextStyle.mediumNormalText.copyWith(
                    fontSize: 14,
                    color: AppColors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  approver.approvedBy.phone,
                  style: AppTextStyle.mediumNormalText.copyWith(
                    fontSize: 12,
                    color: AppColors.textGreyColor,
                  ),
                ),
                Text(
                  _formatDate(approver.updatedAt),
                  style: AppTextStyle.mediumNormalText.copyWith(
                    fontSize: 11,
                    color: AppColors.textGreyColor,
                  ),
                ),
              ],
            ),
          ),
          Column(
            children: [
              Icon(
                isApproved
                    ? Icons.check_circle
                    : isRejected
                        ? Icons.cancel
                        : Icons.schedule,
                color: _getStatusColor(approver.status),
                size: 24,
              ),
              4.height,
              Text(
                approver.status.toUpperCase(),
                style: AppTextStyle.mediumNormalText.copyWith(
                  fontSize: 10,
                  color: _getStatusColor(approver.status),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAllocatedItemsSection(List<Allocation> allocations) {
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
                          allocation.asset.assetCategory.name,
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
                          color: _getStatusColor(allocation.status)
                              .withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          allocation.status.toUpperCase(),
                          style: AppTextStyle.mediumNormalText.copyWith(
                            fontSize: 11,
                            color: _getStatusColor(allocation.status),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Divider(color: AppColors.textGreyColor, height: 16),
                  _buildItemDetailRow(
                      'Serial Number', allocation.asset.serialNumber),
                  _buildItemDetailRow('Unique ID',
                      allocation.asset.uniqueIdentifier),
                  _buildItemDetailRow(
                      'Assigned Date', _formatDate(allocation.assignedDate)),
                  if (allocation.returnDate != null)
                    _buildItemDetailRow(
                        'Return Date', allocation.returnDate.toString()),
                  _buildItemDetailRow(
                      'Asset Status', allocation.asset.status),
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

  String _formatDate(DateTime date) {
    return DateFormat('dd MMM yyyy, hh:mm a').format(date);
  }

  
   Color _getStatusColor(String? status) {
    if (status == null) return Colors.grey;

    switch (status.toLowerCase()) {
      case 'pending':
        return Color(0xfffacc15);
      case 'allocated':
        return Color(0xff60a5fa);
      case 'approved':
        return Color(0xff4ade80);
      case 'rejected':
        return Color(0xffef4444);
      case 'replaced':
        return Color(0xff22d3ee);
      case 'in_progress' || 'in progress':
        return Color(0xffc084fc);
      case 'replaced':
        return Color(0xff22d3ee);
      case 'returned':
        return Color(0xff818cf8);
      case 'pending approval' || 'pending_approval':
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
      case 'pending':
        return 'Pending';
      case 'in_progress':
      case 'inprogress':
        return 'In Progress';
      case 'allocated':
        return 'Allocated';
      case 'approved':
        return 'Approved';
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
