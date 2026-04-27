
import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'package:go_router/go_router.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/navigation/app_routes.dart';
import '../../../utils/widgets/data_not_found/data_not_found_button_widget.dart';
import '../../leave_request/widget/comment_bottom_sheet_widget.dart';
import 'package:get/get.dart';
import '../../../utils/date_conversion.dart';
import '../../../utils/extension/sized_box_extension.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';
import '../controller/leave_workflow_controller.dart';
import '../model/leave_work_flow_model.dart';
import '../../leave_request/controller/leave_request_controller.dart';
import '../../leave_request/model/leave_approve_reject_model.dart';

class LeaveWorkflowScreen extends StatefulWidget {
  final String triggerId;
  final String title;
  final LeaveRequest? leaveRequest;

  const LeaveWorkflowScreen({
    super.key,
    required this.triggerId,
    this.title = 'Approval Workflow',
    this.leaveRequest,
  });

  @override
  State<LeaveWorkflowScreen> createState() => _LeaveWorkflowScreenState();
}

class _LeaveWorkflowScreenState extends State<LeaveWorkflowScreen> {
  late LeaveWorkflowController controller;

 @override
void initState() {
  super.initState();
  controller = Get.put(LeaveWorkflowController());
  controller.isReasonExpanded = false; 
  controller.fetchWorkflowDetails(widget.triggerId);
  if (widget.leaveRequest?.id != null) {
    controller.fetchLeaveDetails(widget.leaveRequest!.id!);
  }
}

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
              child: Row(
                children: [
                  InkWell(
                    onTap: () {
                  final context =
                    LocalStorageKeyStrings.appNavKey.currentContext;
                      if (context != null && Navigator.of(context).canPop()) {
                        Navigator.of(context).pop();
                      if (Get.isRegistered<LeaveRequestController>()) {
                        Get.find<LeaveRequestController>().refreshLeaveRequests();
                      }
                      } else {
                        context?.go(AppRoutes.defaultLocation);
                      }
                    },
                    borderRadius: BorderRadius.circular(20),
                    child: const Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Icon(
                        Icons.arrow_back,
                        color: Colors.white, 
                        size: 24,
                      ),
                    ),
                  ),
                  8.width,
                  Text(
                    widget.title, 
                    style: AppTextStyle.largeHeader.copyWith(
                      color: Colors.white, 
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            if (widget.leaveRequest != null)
              _buildLeaveDetailsCard(widget.leaveRequest!),
            Expanded(
              child: GetBuilder<LeaveWorkflowController>(
                builder: (ctrl) {
                  if (ctrl.isLoading) {
                    return const Center(
                      child: CircularProgressIndicator(color: AppColors.parentBgColor),
                    );
                  }

                  if (ctrl.errorMessage != null) {
                    return Center(
                      child: DataNotFoundButtonWidget(
                        title: "Error",
                        des: ctrl.errorMessage,
                        buttonActive: true,
                      ),
                    );
                  }

                  if (ctrl.levels.isEmpty) {
                    return const DataNotFoundButtonWidget(
                      title: "No workflow levels found",
                      des: "No workflow levels found for this request.",
                      buttonActive: false,
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: ctrl.levels.length,
                    itemBuilder: (context, index) {
                      final level = ctrl.levels[index];
                      return _buildLevelCard(level, index, ctrl);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatLeaveType(String raw, {String? requesterRole}) {
    final String loggedInRole =
        GetStorage().read(LocalStorageKeyStrings.roleName)?.toString().toLowerCase() ??
            '';
    final bool isCandidate = loggedInRole == 'candidate' || 
                             (requesterRole?.toLowerCase() == 'candidate');

    final normalized = raw.toLowerCase().trim();
    if (isCandidate && (normalized == 'unpaid leave' || normalized == 'unpaid_leave')) {
      return 'Leave';
    }

    return raw
        .split('_')
        .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}')
        .join(' ');
  }

  String _formatNoOfDays(String? days) {
    if (days == null || days == '-') return '-';
    try {
      double d = double.parse(days);
      if (d % 1 == 0) {
        return d.toInt().toString();
      }
      return d.toString();
    } catch (e) {
      return days;
    }
  }

  Widget _buildLeaveDetailsCard(LeaveRequest leaveRequest) {
    final String? requesterRole = (leaveRequest.user?.userMapping != null && leaveRequest.user!.userMapping.isNotEmpty)
        ? leaveRequest.user!.userMapping.first.role.name
        : null;
    final String loggedInRole = GetStorage().read(LocalStorageKeyStrings.roleName)?.toString().toLowerCase() ?? '';
    final bool isCandidate = loggedInRole == 'candidate' || (requesterRole?.toLowerCase() == 'candidate');

    final leaveTypeName = _formatLeaveType(
      leaveRequest.leaveTypeDetails.name,
      requesterRole: requesterRole,
    );
    final fromDate = leaveRequest.leaveFrom != null
        ? DateTimeConversion.formatBackendDateWithIST(leaveRequest.leaveFrom.toString())
        : '-';
    final toDate = leaveRequest.leaveTill != null
        ? DateTimeConversion.formatBackendDateWithIST(leaveRequest.leaveTill.toString())
        : '-';
    final noOfDays = _formatNoOfDays(leaveRequest.noOfDays);
    final reason = leaveRequest.leaveReason ?? '-';

    return GetBuilder<LeaveWorkflowController>(
      id: LeaveWorkflowController.shiftUpdate,
      builder: (ctrl) {
        final shiftDisplay = ctrl.shiftName ?? leaveRequest.shiftId ?? '-';
        final employeeName = '${leaveRequest.user?.firstName ?? ""} ${leaveRequest.user?.lastName ?? ""}'.trim();
        
        return Container(
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 4),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.cardBackgroundColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withValues(alpha:0.1)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Leave Details',
                style: AppTextStyle.mediumHeader.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              16.height,
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(child: _buildDetailSection('Employee Name', employeeName.isNotEmpty ? employeeName : 'Unknown User')),
                  Expanded(child: _buildDetailSection('Leave Type', leaveTypeName)),

                ],
              ),
              12.height,
              Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(child: _buildDetailSection('From Date', fromDate)),
                  Expanded(child: _buildDetailSection('To Date', toDate)),

                ],
              ),
              12.height,
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(child: _buildDetailSection('No. of Days', noOfDays)),
                  if (!isCandidate)
                    Expanded(child: _buildDetailSection('Shift', shiftDisplay)),
                  if (isCandidate)
                    const Spacer(),
                ],
              ),
              12.height,
               _buildExpandableReason('Reason', reason, ctrl),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailSection(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyle.smallNormalText.copyWith(
            color: Colors.white.withValues(alpha:0.5),
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        4.height,
        Text(
          value,
          style: AppTextStyle.smallNormalText.copyWith(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _buildExpandableReason(String label, String value, LeaveWorkflowController ctrl) {
    return GestureDetector(
      onTap: () => ctrl.toggleReasonExpand(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTextStyle.smallNormalText.copyWith(
              color: Colors.white.withValues(alpha:0.5),
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
          4.height,
          Text(
            value,
            style: AppTextStyle.smallNormalText.copyWith(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
            maxLines: ctrl.isReasonExpanded ? null : 1,
            overflow: ctrl.isReasonExpanded ? TextOverflow.visible : TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildLevelCard(Level level, int index, LeaveWorkflowController ctrl) {
    int firstPendingIndex = -1;
    // ignore: unused_local_variable
    bool isWorkflowTerminated = false;
    
    for (int i = 0; i < ctrl.levels.length; i++) {
        final l = ctrl.levels[i];
        final s = l.status?.toLowerCase() ?? '';
        final approvers = l.approvers ?? [];
        
        bool lAllApproved = approvers.isNotEmpty && approvers.every((a) {
          final as = a.status?.toLowerCase() ?? '';
          return as == 'approved' || as == 'completed';
        });
        bool lAnyRejected = s == 'rejected' || s == 'cancelled' || approvers.any((a) {
          final as = a.status?.toLowerCase() ?? '';
          return as == 'rejected' || as == 'cancelled';
        });

        if (lAnyRejected) {
           isWorkflowTerminated = true; 
          break; 
        }
        
        if (!lAllApproved) {
           firstPendingIndex = i;
           break;
        }
    }
    
    final rawStatus = level.status?.toLowerCase() ?? '';
    final approvers = level.approvers ?? [];
    
    bool allApproved = approvers.isNotEmpty && approvers.every((a) {
        final as = a.status?.toLowerCase() ?? '';
        return as == 'approved' || as == 'completed';
    });
    bool anyRejected = rawStatus == 'rejected' || approvers.any((a) => a.status?.toLowerCase() == 'rejected');
    bool anyCancelled = rawStatus == 'cancelled' || approvers.any((a) => a.status?.toLowerCase() == 'cancelled');

    bool isRejected = anyRejected;
    bool isCancelled = anyCancelled;
    
    bool isPreviousTerminated = false;
    for(int j=0; j<index; j++) {
       final l = ctrl.levels[j];
       final ls = l.status?.toLowerCase() ?? '';
       final lApprovers = l.approvers ?? [];
       bool lAnyTerminated = ls == 'rejected' || ls == 'cancelled' || lApprovers.any((a) {
           final as = a.status?.toLowerCase() ?? '';
           return as == 'rejected' || as == 'cancelled';
       });
       if (lAnyTerminated) {
         isPreviousTerminated = true;
         break;
       }
    }

    if (isPreviousTerminated) {
       isCancelled = true;
       isRejected = false; 
    }

    final isApproved = !isRejected && !isCancelled && allApproved;
    final isPending = !isRejected && !isCancelled && !isApproved && (rawStatus == 'pending' || approvers.any((a) => a.status?.toLowerCase() == 'pending'));
    
    bool isActiveLevel = (index == firstPendingIndex) && !isPreviousTerminated;
    bool isExpanded = ctrl.expandedLevels.contains(index);

    Color statusColor;
    String statusText;
    IconData statusIcon;

    if (isApproved) {
      statusColor = Colors.green;
      statusText = "Completed";
      statusIcon = Icons.check_circle;
    } else if (isRejected) {
      statusColor = Colors.red;
      statusText = "Completed";
      statusIcon = Icons.cancel;
    } else if (isCancelled) {
      statusColor = Colors.grey;
      statusText = "Cancelled"; 
      statusIcon = Icons.block;
    } else if (isActiveLevel && isPending) {
      statusColor = Colors.orange;
      statusText = "Pending";
      statusIcon = Icons.pending;
    } else {
      statusColor = Colors.grey;
      statusText = "Not Started";
      statusIcon = Icons.radio_button_unchecked;
    }

    bool canApprove = false;
    if (level.approvers != null) {
      for (var approver in level.approvers!) {
        if (approver.canApprove == true) {
          canApprove = true;
          break;
        }
      }
    }
    
    bool showActions = isActiveLevel && canApprove && !isCancelled && !isRejected;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppColors.cardBackgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isActiveLevel ? AppColors.parentBgColor : Colors.white.withValues(alpha:0.1),
          width: isActiveLevel ? 2 : 1,
        ),
        boxShadow: isActiveLevel
            ? [
                BoxShadow(
                  color: AppColors.parentBgColor.withValues(alpha:0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                )
              ]
            : null,
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () => ctrl.toggleLevelExpand(index),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isActiveLevel 
                    ? AppColors.parentBgColor.withValues(alpha:0.1)
                    : Colors.white.withValues(alpha:0.03),
                   
                borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
              ),
              child: Row(
                children: [
                  // Level Number Badge
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: isApproved 
                          ? Colors.green.withValues(alpha:0.2)
                          : isActiveLevel
                              ? AppColors.parentBgColor.withValues(alpha:0.2)
                              : Colors.white.withValues(alpha:0.2),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isApproved 
                            ? Colors.green
                            : isActiveLevel
                                ? AppColors.parentBgColor
                                : Colors.white.withValues(alpha:0.3),
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      "${index + 1}",
                      style: AppTextStyle.mediumHeader.copyWith(
                        color: isApproved 
                            ? Colors.green
                            : isActiveLevel
                                ? AppColors.parentBgColor
                                : Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  12.width,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Level ${index + 1}",
                          style: AppTextStyle.mediumHeader.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        4.height,
                        Text(
                          level.role?.name ?? "Approver",
                          style: AppTextStyle.smallNormalText.copyWith(
                            color: Colors.white.withValues(alpha:0.6),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Status Badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha:0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: statusColor.withValues(alpha:0.3)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(statusIcon, color: statusColor, size: 14),
                        6.width,
                        Text(
                          statusText,
                          style: AppTextStyle.smallNormalText.copyWith(
                            color: statusColor,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  8.width,
                  Icon(
                    isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                    color: Colors.white.withValues(alpha:0.5),
                    size: 24,
                  ),
                ],
              ),
            ),
          ),
          
          // Expandable Content
          if (isExpanded) ...[
            Divider(height: 1, color: Colors.white.withValues(alpha:0.1)),
            Container(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Approver Section
                  _buildApproverSection(level, isActiveLevel: isActiveLevel),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildApproverSection(Level level, {required bool isActiveLevel}) {
    if (level.approvers == null || level.approvers!.isEmpty) {
      return Row(
        children: [
          Icon(Icons.person_outline, color: Colors.white.withValues(alpha:0.3), size: 20),
          8.width,
          Text(
            "No Approver Assigned",
            style: AppTextStyle.smallNormalText.copyWith(
              color: Colors.white.withValues(alpha:0.5),
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ...level.approvers!.asMap().entries.map((entry) {
          final index = entry.key;
          final approver = entry.value;
          final firstName = approver.levelApprover?.approverUser?.firstName ?? '';
          final lastName = approver.levelApprover?.approverUser?.lastName ?? '';
          final fullName = "$firstName $lastName".trim();
          final initial = fullName.isNotEmpty ? fullName[0].toUpperCase() : 'A';
          final roleName = level.recipientType?.name.toString() ?? "Manager";
          
          final status = approver.status?.toLowerCase() ?? '';
          final hasActed = status == 'approved' || status == 'rejected' || status == 'completed';
          final canApprove = approver.canApprove == true && isActiveLevel && status == 'pending';

          return Container(
            margin: EdgeInsets.only(bottom: index == level.approvers!.length - 1 ? 0 : 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "APPROVER ${level.approvers!.length > 1 ? (index + 1) : ''}",
                  style: AppTextStyle.smallNormalText.copyWith(
                    color: Colors.white.withValues(alpha:0.5),
                    
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
                12.height,
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [
                            AppColors.parentBgColor.withValues(alpha:0.7),
                            AppColors.parentBgColor.withValues(alpha:0.7),
                            AppColors.parentBgColor,
                          ],
                        ),
                        border: Border.all(color: Colors.white.withValues(alpha:0.2), width: 2),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        initial,
                        style: AppTextStyle.mediumHeader.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ),
                    12.width,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            fullName.isNotEmpty ? fullName : "Unknown",
                            style: AppTextStyle.mediumNormalText.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          4.height,
                          Row(
                            children: [
                              Icon(Icons.work_outline, size: 12, color: Colors.white.withValues(alpha:0.5)),
                              4.width,
                              Expanded(
                                child: Text(
                                  roleName,
                                  style: AppTextStyle.smallNormalText.copyWith(
                                    color: Colors.white.withValues(alpha:0.6),
                                    fontSize: 12,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                
                if (hasActed) ...[
                  16.height,
                  Divider(height: 1, color: Colors.white.withValues(alpha:0.1)),
                  Divider(height: 1, color: Colors.white.withValues(alpha:0.1)),
                  16.height,
                  _buildOriginalDecisionInfo(approver),
                ] else if (canApprove) ...[
                  16.height,
                  Divider(height: 1, color: Colors.white.withValues(alpha:0.1)),
                  Divider(height: 1, color: Colors.white.withValues(alpha:0.1)),
                  16.height,
                  _buildOriginalActionButtons(level, approver),
                ],
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildOriginalDecisionInfo(Approver approver) {
    final status = approver.status?.toLowerCase() ?? '';
    final isRejected = status == 'rejected';
    
    final firstName = approver.approvedBy?.firstName ?? '';
    final lastName = approver.approvedBy?.lastName ?? '';
    final actorName = "$firstName $lastName".trim();

    String dateStr = "";
    if (approver.updatedAt != null) {
       dateStr = DateTimeConversion.formatDateString(approver.updatedAt.toString());
    }
    final color = isRejected ? Colors.red : Colors.green;
    final icon = isRejected ? Icons.cancel : Icons.check_circle;
    final mText = isRejected ? "Rejected by" : "Approved by";
    final reasonText = approver.reason ?? ""; 

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha:0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha:0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
            Row(
              children: [
                Icon(icon, color: color, size: 24),
                12.width,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "$mText $actorName",
                        style: AppTextStyle.mediumNormalText.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                      4.height,
                      Row(
                        children: [
                          Icon(Icons.access_time, size: 12, color: Colors.white.withValues(alpha:0.5)),
                          4.width,
                          Text(
                            dateStr,
                            style: AppTextStyle.smallNormalText.copyWith(
                              color: Colors.white.withValues(alpha:0.6),
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (isRejected && reasonText.isNotEmpty) ...[
               8.height,
               Container(
                 width: double.infinity,
                 padding: const EdgeInsets.all(8),
                 decoration: BoxDecoration(
                   color: Colors.black.withValues(alpha:0.2),
                   borderRadius: BorderRadius.circular(4),
                 ),
                 child: Text(
                   "Reason: $reasonText",
                   style: AppTextStyle.smallNormalText.copyWith(
                     color: Colors.white.withValues(alpha:0.8),
                     fontStyle: FontStyle.italic,
                     fontSize: 12
                   ),
                 ),
               )
            ]
        ],
      ),
    );
  }

  Widget _buildOriginalActionButtons(Level level, Approver approver) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "ACTION REQUIRED",
          style: AppTextStyle.smallNormalText.copyWith(
            color: Colors.orange,
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
        12.height,
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {
                   AddReasonSheet.showCommentSheet(
                     addCallBack: (value) {
                        if (value.isNotEmpty) {
                           controller.takeAction(
                             level: level, 
                             status: 'rejected', 
                             reason: value,
                             approverId: approver.id,
                           );
                        }
                     },
                   );
                },
                icon: const Icon(Icons.close, size: 18),
                label: const Text("Reject"),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                  side: const BorderSide(color: Colors.red),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
            12.width,
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () {
                   controller.takeAction(
                     level: level, 
                     status: 'approved',
                     approverId: approver.id,
                   );
                },
                icon: const Icon(Icons.check, size: 18),
                label: const Text("Approve"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  elevation: 2,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}