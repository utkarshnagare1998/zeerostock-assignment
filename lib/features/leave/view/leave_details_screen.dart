import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:office_book_app/features/leave/controller/leave_details_controller.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/widgets/workflow/workflow_custom_widget.dart';

class LeaveDetailsScreen extends StatelessWidget {
  final String leaveId;
  final String userName;

  const LeaveDetailsScreen({
    super.key,
    required this.leaveId,
    required this.userName,
  });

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
          'Leave Details',
          style: AppTextStyle.largeHeader.copyWith(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: GetBuilder<LeaveDetailsController>(
        tag: leaveId,
        builder: (ctrl) {
          if (ctrl.isLoading) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.parentBgColor),
            );
          }

          if (ctrl.errorMessage != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 60,
                    color: AppColors.textGreyColor,
                  ),
                  20.height,
                  Text(
                    ctrl.errorMessage!,
                    textAlign: TextAlign.center,
                    style: AppTextStyle.mediumNormalText.copyWith(
                      color: AppColors.textGreyColor,
                      fontSize: 14,
                    ),
                  ),
                  20.height,
                  ElevatedButton.icon(
                    onPressed: () => ctrl.fetchLeaveDetails(),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Retry'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.parentBgColor,
                      foregroundColor: AppColors.white,
                    ),
                  ),
                ],
              ),
            );
          }

          if (ctrl.leaveRequest == null) {
            return Center(
              child: Text(
                "No details available",
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: AppColors.textGreyColor,
                ),
              ),
            );
          }

          final request = ctrl.leaveRequest!;
          final fromDate = request.leaveFrom != null
              ? DateFormat('dd/MM/yyyy').format(request.leaveFrom!)
              : '-';
          final toDate = request.leaveTill != null
              ? DateFormat('dd/MM/yyyy').format(request.leaveTill!)
              : '-';

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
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
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: AppColors.parentBgColor.withOpacity(0.2),
                        child: Text(
                          userName.isNotEmpty ? userName[0].toUpperCase() : 'U',
                          style: AppTextStyle.mediumNormalText.copyWith(
                            color: AppColors.parentBgColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 20,
                          ),
                        ),
                      ),
                      16.width,
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              userName.isNotEmpty ? userName : 'User',
                              style: AppTextStyle.largeHeader.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                            4.height,
                            Text(
                              'Leave Request Details',
                              style: AppTextStyle.mediumNormalText.copyWith(
                                color: Colors.grey.shade400,
                                fontSize: 14,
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
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Leave Information',
                        style: AppTextStyle.mediumHeader.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.white,
                        ),
                      ),
                      16.height,
                      Row(
                        children: [
                          Expanded(
                            child: _buildDetailField(
                              label: "Leave Type",
                              value: _displayLeaveType(request.leaveType),
                            ),
                          ),
                          16.width,
                          Expanded(
                            child: _buildDetailField(
                              label: "No of Days",
                              value: request.noOfDays,
                            ),
                          ),
                        ],
                      ),
                      16.height,
                      Row(
                        children: [
                          Expanded(
                            child: _buildDetailField(
                              label: "From Date",
                              value: fromDate,
                            ),
                          ),
                          16.width,
                          Expanded(
                            child: _buildDetailField(
                              label: "To Date",
                              value: toDate,
                            ),
                          ),
                        ],
                      ),
                      16.height,
                      _buildDetailField(
                        label: "Reason",
                        value: request.leaveReason ?? "-",
                        isMultiLine: true,
                      ),
                    ],
                  ),
                ),

                20.height,

                if (ctrl.workflowLevels.isNotEmpty)
                  WorkflowCustomWidget(
                    title: "Approval Workflow",
                    levels: ctrl.workflowLevels,
                    onApprove: null, 
                    onReject: null, 
                  )
                else
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.work_history_outlined,
                            size: 60,
                            color: AppColors.textGreyColor,
                          ),
                          16.height,
                          Text(
                            "No workflow information available",
                            style: AppTextStyle.mediumNormalText.copyWith(
                              color: AppColors.textGreyColor,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildDetailField({
    required String label,
    required String value,
    bool isMultiLine = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyle.smallNormalText.copyWith(
            color: AppColors.textGreyColor,
            fontSize: 12,
          ),
        ),
        8.height,
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.backgroundColor.withOpacity(0.5),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.textGreyColor.withOpacity(0.2)),
          ),
          child: Text(
            value,
            style: AppTextStyle.mediumNormalText.copyWith(
              color: AppColors.white,
              fontSize: 14,
            ),
            maxLines: isMultiLine ? null : 1,
            overflow: isMultiLine ? TextOverflow.visible : TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  String _displayLeaveType(String? raw) {
    if (raw == null) return '-';
    final key = raw.toLowerCase().trim();
    switch (key) {
      case 'unpaid_leave':
        return 'Unpaid Leave';
      case 'compensatory_off':
        return 'Compensatory Off';
      case 'paid_leave':
        return 'Paid Leave';
      case 'sick_leave':
        return 'Sick Leave';
      case 'casual_leave':
        return 'Casual Leave';
      default:
        if (key.isEmpty) return 'Unknown Leave';
        return key
            .split('_')
            .map((w) => w.isEmpty ? w : (w[0].toUpperCase() + w.substring(1)))
            .join(' ');
    }
  }
}