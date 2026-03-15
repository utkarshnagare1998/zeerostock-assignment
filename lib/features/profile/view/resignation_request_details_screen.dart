import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/features/profile/controller/resignation_controller.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';

import '../../../utils/widgets/workflow/workflow_custom_widget.dart';

class ResignationRequestDetailsScreen extends StatefulWidget {
  final String resignationRequestId;

  const ResignationRequestDetailsScreen({
    super.key,
    required this.resignationRequestId,
  });

  @override
  State<ResignationRequestDetailsScreen> createState() =>
      _ResignationRequestDetailsScreenState();
}

class _ResignationRequestDetailsScreenState
    extends State<ResignationRequestDetailsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final controller = Get.find<ResignationController>();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    controller.getResignationRequestDetails(widget.resignationRequestId);
    controller.getWorkflowData(widget.resignationRequestId);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppColors.cardBackgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Resignation Request',
          style: AppTextStyle.largeHeader.copyWith(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.parentBgColor,
          indicatorWeight: 3,
          labelColor: AppColors.parentBgColor,
          unselectedLabelColor: Colors.grey,
          labelStyle: AppTextStyle.mediumNormalText.copyWith(
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
          unselectedLabelStyle: AppTextStyle.mediumNormalText.copyWith(
            fontWeight: FontWeight.normal,
            fontSize: 14,
          ),
          tabs: const [
            Tab(text: 'Details'),
            Tab(text: 'Workflow'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildDetailsTab(),
          _buildWorkflowTab(),
        ],
      ),
    );
  }

  Widget _buildDetailsTab() {
    return GetBuilder<ResignationController>(
      id: 'resignation_details',
      builder: (ctrl) {
        if (ctrl.isLoadingDetails) {
          return const Center(
            child: CircularProgressIndicator(
              color: AppColors.parentBgColor,
            ),
          );
        }

        if (ctrl.resignationRequestDetails == null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline,
                    size: 64, color: Colors.grey.shade700),
                16.height,
                Text(
                  "Failed to load resignation details",
                  style: AppTextStyle.mediumNormalText
                      .copyWith(color: Colors.grey),
                ),
                20.height,
                ElevatedButton.icon(
                  onPressed: () {
                    ctrl.getResignationRequestDetails(
                        widget.resignationRequestId);
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.parentBgColor,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          );
        }

        final details = ctrl.resignationRequestDetails!.data;
        final user = details.user;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.cardBackgroundColor,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha:0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 32,
                      backgroundColor: AppColors.redColorDark.withValues(alpha:0.2),
                      child: Text(
                        "${user.firstName[0]}${user.lastName[0]}",
                        style: AppTextStyle.mediumNormalText.copyWith(
                          color: AppColors.redColorDark,
                          fontWeight: FontWeight.bold,
                          fontSize: 24,
                        ),
                      ),
                    ),
                    16.width,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "${user.title} ${user.firstName} ${user.middleName} ${user.lastName}",
                            style: AppTextStyle.mediumNormalText.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          4.height,
                          Text(
                            user.email,
                            style: AppTextStyle.mediumNormalText.copyWith(
                              color: Colors.grey,
                              fontSize: 13,
                            ),
                          ),
                          2.height,
                          Text(
                            user.phone,
                            style: AppTextStyle.mediumNormalText.copyWith(
                              color: Colors.grey,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              20.height,
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.cardBackgroundColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _getStatusColor(details.status).withValues(alpha:0.3),
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      _getStatusIcon(details.status),
                      color: _getStatusColor(details.status),
                      size: 24,
                    ),
                    12.width,
                    Text(
                      'Status:',
                      style: AppTextStyle.mediumNormalText.copyWith(
                        color: Colors.grey,
                        fontSize: 14,
                      ),
                    ),
                    8.width,
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: _getStatusColor(details.status).withValues(alpha:0.2),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: _getStatusColor(details.status),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        details.status,
                        style: AppTextStyle.mediumNormalText.copyWith(
                          color: _getStatusColor(details.status),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              20.height,

              _buildSectionTitle('Resignation Information'),
              12.height,
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.cardBackgroundColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    _buildDetailRow(
                      Icons.calendar_today_outlined,
                      'Resignation Date',
                      controller.formatDate(details.resignationDate),
                    ),
                    16.height,
                    _buildDetailRow(
                      Icons.event_outlined,
                      'Last Working Date',
                      controller.formatDate(details.lastWorkingDate),
                    ),
                    16.height,
                    _buildDetailRow(
                      Icons.access_time,
                      'Notice Period',
                      '${details.noticePeriodDays} days',
                    ),
                    16.height,
                    _buildDetailRow(
                      Icons.notifications_outlined,
                      'Manager Notified',
                      details.isManagerNotified ? 'Yes' : 'No',
                    ),
                  ],
                ),
              ),

              20.height,

              _buildSectionTitle('Resignation Reason'),
              12.height,
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.cardBackgroundColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  details.resignationReason,
                  style: AppTextStyle.mediumNormalText.copyWith(
                    color: Colors.white,
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
              ),

              20.height,

              if (details.additionalComments.isNotEmpty) ...[
                _buildSectionTitle('Additional Comments'),
                12.height,
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.cardBackgroundColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    details.additionalComments,
                    style: AppTextStyle.mediumNormalText.copyWith(
                      color: Colors.white,
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                ),
                20.height,
              ],

              if (details.rejectedReason != null ||
                  details.revokedReason != null) ...[
                _buildSectionTitle(
                  details.rejectedReason != null
                      ? 'Rejection Reason'
                      : 'Revoke Reason',
                ),
                12.height,
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.redColorDark.withValues(alpha:0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.redColorDark.withValues(alpha:0.3),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                    const  Icon(
                        Icons.info_outline,
                        color: AppColors.redColorDark,
                        size: 20,
                      ),
                      12.width,
                      Expanded(
                        child: Text(
                          (details.rejectedReason ?? details.revokedReason)
                              .toString(),
                          style: AppTextStyle.mediumNormalText.copyWith(
                            color: Colors.white,
                            fontSize: 14,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                20.height,
              ],

              _buildSectionTitle('Timestamps'),
              12.height,
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.cardBackgroundColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    _buildDetailRow(
                      Icons.add_circle_outline,
                      'Created At',
                      controller.formatDateTime(details.createdAt),
                    ),
                    16.height,
                    _buildDetailRow(
                      Icons.update,
                      'Updated At',
                      controller.formatDateTime(details.updatedAt),
                    ),
                  ],
                ),
              ),

              20.height,
            ],
          ),
        );
      },
    );
  }

  Widget _buildWorkflowTab() {
    return GetBuilder<ResignationController>(
      id: 'resignation_workflow',
      builder: (ctrl) {
        String status = ctrl.workflowLevels.first.status;
        if (ctrl.isLoadingWorkflow) {
          return const Center(
            child: CircularProgressIndicator(
              color: AppColors.parentBgColor,
            ),
          );
        }

        if (ctrl.workflowLevels.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.work_history_outlined,
                    size: 64, color: Colors.grey.shade700),
                16.height,
                Text(
                  "No workflow data available",
                  style: AppTextStyle.mediumNormalText
                      .copyWith(color: Colors.grey),
                ),
                20.height,
                ElevatedButton.icon(
                  onPressed: () {
                    ctrl.getWorkflowData(widget.resignationRequestId);
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.parentBgColor,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          );
        }

        return WorkflowCustomWidget(
          title: 'User Management',
          levels: ctrl.workflowLevels,
          onApprove: (approverId) async {
            await ctrl.approveWorkflow(approverId);
          },
          onReject: (approverId, reason) async {
            await ctrl.rejectWorkflow(approverId, reason);
          },
          isLoading: ctrl.isLoadingWorkflow,
          errorMessage: ctrl.workflowErrorMessage,
          onRefresh: () {
            ctrl.getWorkflowData(widget.resignationRequestId);
          },
        );
      },
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: AppTextStyle.mediumHeader.copyWith(
        color: Colors.white,
        fontSize: 16,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.parentBgColor, size: 20),
        12.width,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: Colors.grey,
                  fontSize: 12,
                ),
              ),
              4.height,
              Text(
                value,
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: Colors.white,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return const Color(0xfffacc15);
      case 'approved':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      case 'revoked':
        return const Color(0xfff1c40f);
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Icons.schedule;
      case 'approved':
        return Icons.check_circle;
      case 'rejected':
        return Icons.cancel;
      case 'revoked':
        return Icons.undo;
      default:
        return Icons.help_outline;
    }
  }
}
