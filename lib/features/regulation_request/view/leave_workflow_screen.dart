
import 'package:flutter/material.dart';
import '../../../utils/widgets/data_not_found/data_not_found_button_widget.dart';
import '../../leave_request/widget/comment_bottom_sheet_widget.dart';
import 'package:get/get.dart';
import 'package:office_book_app/utils/date_conversion.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';
import '../controller/leave_workflow_controller.dart';
import '../model/leave_work_flow_model.dart';

class LeaveWorkflowScreen extends StatefulWidget {
  final String triggerId;
  final String title;

  const LeaveWorkflowScreen({
    super.key,
    required this.triggerId,
    this.title = 'Approval Workflow',
  });

  @override
  State<LeaveWorkflowScreen> createState() => _LeaveWorkflowScreenState();
}

class _LeaveWorkflowScreenState extends State<LeaveWorkflowScreen> {
  late LeaveWorkflowController controller;
  Set<int> expandedLevels = {}; 

  @override
  void initState() {
    super.initState();
    controller = Get.put(LeaveWorkflowController());
    controller.fetchWorkflowDetails(widget.triggerId);
    expandedLevels.add(0);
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
                    onTap: () => Navigator.pop(context),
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
            GetBuilder<LeaveWorkflowController>(
              builder: (ctrl) {
                if (!ctrl.isLoading && ctrl.levels.isNotEmpty) {
                  return _buildProgressHeader(ctrl);
                }
                return const SizedBox.shrink();
              },
            ),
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
                      return _buildLevelCard(level, index);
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

  Widget _buildProgressHeader(LeaveWorkflowController ctrl) {
    int approvedCount = 0;
    for (var level in ctrl.levels) {
      final status = level.status?.toLowerCase() ?? '';
      if (status == 'approved' || status == 'completed') {
        approvedCount++;
      }
    }

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Approval Progress",
                style: AppTextStyle.mediumHeader.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              Text(
                "$approvedCount / ${ctrl.levels.length} Completed",
                style: AppTextStyle.smallNormalText.copyWith(
                  color: AppColors.parentBgColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          12.height,
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: ctrl.levels.isEmpty ? 0 : approvedCount / ctrl.levels.length,
              backgroundColor: Colors.white.withOpacity(0.1),
              color: AppColors.parentBgColor,
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLevelCard(Level level, int index) {
    int firstPendingIndex = -1;
    // ignore: unused_local_variable
    bool isWorkflowTerminated = false;
    
    for (int i = 0; i < controller.levels.length; i++) {
        final l = controller.levels[i];
        final s = l.status?.toLowerCase() ?? '';
        
        String? aStatus;
        if (l.approvers != null && l.approvers!.isNotEmpty) {
           aStatus = l.approvers!.first.status?.toLowerCase();
        }
        
        bool lRejected = (s == 'rejected' || aStatus == 'rejected' || s == 'cancelled' || aStatus == 'cancelled');
        bool lApproved = (s == 'approved' || s == 'completed' || aStatus == 'approved');
        
        if (lRejected) {
           isWorkflowTerminated = true; 
          break; 
        }
        
        if (!lApproved && !lRejected) {
           firstPendingIndex = i;
           break;
        }
    }
    
    final rawStatus = level.status?.toLowerCase() ?? '';
    String? approverStatus;
    if (level.approvers != null && level.approvers!.isNotEmpty) {
      approverStatus = level.approvers!.first.status?.toLowerCase();
    }

    bool isRejected = rawStatus == 'rejected' || approverStatus == 'rejected';
    bool isCancelled = rawStatus == 'cancelled' || approverStatus == 'cancelled';
    
    bool isPreviousTerminated = false;
    for(int j=0; j<index; j++) {
       final l = controller.levels[j];
       final s = l.status?.toLowerCase() ?? '';
       String? as;
       if (l.approvers != null && l.approvers!.isNotEmpty) {
           as = l.approvers!.first.status?.toLowerCase();
       }
       if (s == 'rejected' || as == 'rejected' || s == 'cancelled' || as == 'cancelled') {
         isPreviousTerminated = true;
         break;
       }
    }

    if (isPreviousTerminated) {
      isCancelled = true;
       isRejected = false; 
    }

    final isApproved = !isRejected && !isCancelled && (rawStatus == 'approved' || rawStatus == 'completed' || approverStatus == 'approved');
    final isPending = !isRejected && !isCancelled && !isApproved && (rawStatus == 'pending');
    
    bool isActiveLevel = (index == firstPendingIndex) && !isPreviousTerminated;
    bool isExpanded = expandedLevels.contains(index);

    Color statusColor;
    String statusText;
    IconData statusIcon;

    if (isApproved) {
      statusColor = Colors.green;
      statusText = "Completed";
      statusIcon = Icons.check_circle;
    } else if (isRejected) {
      statusColor = Colors.red;
      statusText = "Rejected";
      statusIcon = Icons.cancel;
    } else if (isCancelled) {
      statusColor = Colors.grey;
      statusText = "Cancelled"; 
      statusIcon = Icons.block;
    } else if (isPending) {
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
          color: isActiveLevel ? AppColors.parentBgColor : Colors.white.withOpacity(0.1),
          width: isActiveLevel ? 2 : 1,
        ),
        boxShadow: isActiveLevel
            ? [
                BoxShadow(
                  color: AppColors.parentBgColor.withOpacity(0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                )
              ]
            : null,
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () {
              setState(() {
                if (isExpanded) {
                  expandedLevels.remove(index);
                } else {
                  expandedLevels.add(index);
                }
              });
            },
            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isActiveLevel 
                    ? AppColors.parentBgColor.withOpacity(0.1)
                    : Colors.white.withOpacity(0.03),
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
                          ? Colors.green.withOpacity(0.2)
                          : isActiveLevel
                              ? AppColors.parentBgColor.withOpacity(0.2)
                              : Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isApproved 
                            ? Colors.green
                            : isActiveLevel
                                ? AppColors.parentBgColor
                                : Colors.white.withOpacity(0.3),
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
                            color: Colors.white.withOpacity(0.6),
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
                      color: statusColor.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: statusColor.withOpacity(0.3)),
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
                    color: Colors.white.withOpacity(0.5),
                    size: 24,
                  ),
                ],
              ),
            ),
          ),
          
          // Expandable Content
          if (isExpanded) ...[
            Divider(height: 1, color: Colors.white.withOpacity(0.1)),
            Container(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Approver Section
                  _buildApproverSection(level),
                  
                  if (isApproved || isRejected) ...[
                    16.height,
                    Divider(height: 1, color: Colors.white.withOpacity(0.1)),
                    16.height,
                    _buildDecisionInfo(level, isRejected: isRejected),
                  ],
                  
                  if (showActions) ...[
                    16.height,
                    Divider(height: 1, color: Colors.white.withOpacity(0.1)),
                    16.height,
                    _buildActionButtons(controller, level),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildApproverSection(Level level) {
    if (level.approvers == null || level.approvers!.isEmpty) {
      return Row(
        children: [
          Icon(Icons.person_outline, color: Colors.white.withOpacity(0.3), size: 20),
          8.width,
          Text(
            "No Approver Assigned",
            style: AppTextStyle.smallNormalText.copyWith(
              color: Colors.white.withOpacity(0.5),
            ),
          ),
        ],
      );
    }

    final approver = level.approvers!.first;
    final firstName = approver.levelApprover?.approverUser?.firstName ?? '';
    final lastName = approver.levelApprover?.approverUser?.lastName ?? '';
    final fullName = "$firstName $lastName".trim();
    final initial = fullName.isNotEmpty ? fullName[0].toUpperCase() : 'A';
    final roleName = level.recipientType?.name.toString() ?? "Manager";

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "APPROVER",
          style: AppTextStyle.smallNormalText.copyWith(
            color: Colors.white.withOpacity(0.5),
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
        12.height,
        Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [
                    AppColors.parentBgColor.withOpacity(0.7),
                    AppColors.parentBgColor,
                  ],
                ),
                border: Border.all(color: Colors.white.withOpacity(0.2), width: 2),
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
                      Icon(Icons.work_outline, size: 12, color: Colors.white.withOpacity(0.5)),
                      4.width,
                      Expanded(
                        child: Text(
                          roleName,
                          style: AppTextStyle.smallNormalText.copyWith(
                            color: Colors.white.withOpacity(0.6),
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
      ],
    );
  }

  Widget _buildDecisionInfo(Level level, {required bool isRejected}) {
    final approver = level.approvers != null && level.approvers!.isNotEmpty
        ? level.approvers!.first
        : null;

    if (approver == null) return const SizedBox.shrink();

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
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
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
                          Icon(Icons.access_time, size: 12, color: Colors.white.withOpacity(0.5)),
                          4.width,
                          Text(
                            dateStr,
                            style: AppTextStyle.smallNormalText.copyWith(
                              color: Colors.white.withOpacity(0.6),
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
                   color: Colors.black.withOpacity(0.2),
                   borderRadius: BorderRadius.circular(4),
                 ),
                 child: Text(
                   "Reason: $reasonText",
                   style: AppTextStyle.smallNormalText.copyWith(
                     color: Colors.white.withOpacity(0.8),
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

  Widget _buildActionButtons(LeaveWorkflowController ctrl, Level level) {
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
                           ctrl.takeAction(level: level, status: 'rejected', reason: value);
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
                   ctrl.takeAction(level: level, status: 'approved');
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