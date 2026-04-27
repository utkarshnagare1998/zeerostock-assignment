import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../controller/leave_details_controller.dart';
import 'package:get_storage/get_storage.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/date_conversion.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/extension/sized_box_extension.dart';
import '../../../utils/widgets/workflow/workflow_custom_widget.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/widgets/hc_normal_appbar_widget.dart';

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
    Get.put(LeaveDetailsController(leaveId), tag: leaveId);

    return SafeArea(
      bottom: true,
      top: false,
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
                  child: GetBuilder<LeaveDetailsController>(
              tag: leaveId,
              dispose: (_) {
                Get.delete<LeaveDetailsController>(tag: leaveId);
              },
              builder: (ctrl) {
                if (ctrl.isLoading) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.parentBgColor,
                    ),
                  );
                }

                if (ctrl.errorMessage != null) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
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
                

                return SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      20.height,
                            
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.cardBackgroundColor,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha:0.1),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 28,
                                    backgroundColor: AppColors.parentBgColor.withValues(alpha:0.2),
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
                                    value: _displayLeaveType(request.leaveTypeDetails.name),
                                  ),
                                ),
                                16.width,
                                Expanded(
                                  child: _buildDetailField(
                                    label: "No of Days",
                                    value: _formatNoOfDays(request.noOfDays),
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
                                    value: DateTimeConversion.formatBackendDateWithIST(request.leaveFrom.toString()),
                                  ),
                                ),
                                16.width,
                                Expanded(
                                  child: _buildDetailField(
                                    label: "To Date",
                                    value: DateTimeConversion.formatBackendDateWithIST(request.leaveTill.toString()),
                                  ),
                                ),
                              ],
                            ),
                            if (request.startHalfDayType != null ||
                                request.endHalfDayType != null) ...[
                              16.height,
                              Row(
                                children: [
                                  if (request.startHalfDayType != null)
                                    Expanded(
                                      child: _buildDetailField(
                                        label: "Start Half",
                                        value: _getHalfDayLabel(
                                            request.startHalfDayType),
                                      ),
                                    ),
                                  if (request.startHalfDayType != null &&
                                      request.endHalfDayType != null)
                                    16.width,
                                  if (request.endHalfDayType != null)
                                    Expanded(
                                      child: _buildDetailField(
                                        label: "End Half",
                                        value: _getHalfDayLabel(
                                            request.endHalfDayType),
                                      ),
                                    ),
                                ],
                              ),
                            ],
                            Builder(
                              builder: (context) {
                                final String roleName = GetStorage().read(LocalStorageKeyStrings.roleName)?.toString().toLowerCase() ?? '';
                                final bool isCandidate = roleName == 'candidate';
                                
                                if (isCandidate || request.shift.shiftType.isEmpty) {
                                  return const SizedBox.shrink();
                                }
                                
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    16.height,
                                    _buildDetailField(
                                      label: "Shift",
                                      value: request.shift.shiftType,
                                    ),
                                  ],
                                );
                              },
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
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                        )
                      else
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.all(10.0),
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
                            
                      30.height,
                    ],
                  ),
                );
              },
            ),
                ),
              ],
            ),

            Positioned(
              top: 0,
              left: 15,
              right: 20,
              child: HcNormalAppbarWidget(
                title: 'Leave Details',
              ),
            ),
          ],
        ),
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
            color: AppColors.backgroundColor.withValues(alpha:0.5),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.textGreyColor.withValues(alpha:0.2)),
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

    final String roleName =
        GetStorage().read(LocalStorageKeyStrings.roleName)?.toString().toLowerCase() ??
            '';
    final bool isCandidate = roleName == 'candidate';

    if (isCandidate && (key == 'unpaid leave' || key == 'unpaid_leave')) {
      return 'Leave';
    }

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

  String _formatNoOfDays(dynamic noOfDays) {
    if (noOfDays == null) return '-';
    final days = double.tryParse(noOfDays.toString()) ?? 0.0;
    if (days % 1 == 0) {
      return days.toInt().toString();
    }
    return days.toString();
  }

  String _getHalfDayLabel(String? type) {
    if (type == null) return '-';
    final t = type.toUpperCase().trim();
    if (t == 'F') return 'First Half';
    if (t == 'S') return 'Second Half';
    return t.isNotEmpty ? t : '-';
  }
}