
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/navigation/app_routes.dart';
import '../../../utils/widgets/data_not_found/data_not_found_button_widget.dart';
import '../../leave_request/widget/comment_bottom_sheet_widget.dart';
import 'package:get/get.dart';
import 'package:office_book_app/utils/date_conversion.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';
import '../controller/leave_workflow_controller.dart';
import '../model/leave_work_flow_model.dart';
import '../../leave_request/controller/leave_request_controller.dart';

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
  int _lastPendingIndex = -1;

  @override
  void initState() {
    super.initState();
    controller = Get.put(LeaveWorkflowController());
    controller.fetchWorkflowDetails(widget.triggerId);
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

                  // Calculate current pending index
                  int currentPendingIndex = -1;
                  for (int i = 0; i < ctrl.levels.length; i++) {
                    final l = ctrl.levels[i];
                    final status = l.status?.toLowerCase() ?? '';
                    final approvers = l.approvers ?? [];
                    
                    final bool isRejected = status == 'rejected' || approvers.any((a) => a.status?.toLowerCase() == 'rejected');
                    final bool isCancelled = status == 'cancelled' || approvers.any((a) => a.status?.toLowerCase() == 'cancelled');
                    
                    if (isRejected || isCancelled) {
                       currentPendingIndex = -1; 
                       break;
                    }

                    bool lAllApproved = approvers.isNotEmpty && approvers.every((a) {
                      final as = a.status?.toLowerCase() ?? '';
                      return as == 'approved' || as == 'completed';
                    });

                    if (!lAllApproved) {
                      currentPendingIndex = i;
                      break;
                    }
                  }

                  // If the pending level has changed (e.g. data loaded, or level approved/rejected)
                  if (currentPendingIndex != _lastPendingIndex) {
                     _lastPendingIndex = currentPendingIndex;
                     expandedLevels.clear();
                     if (currentPendingIndex != -1) {
                       expandedLevels.add(currentPendingIndex);
                     }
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
    bool hasRejected = false;
    bool hasPending = false;

    for (var level in ctrl.levels) {
      final status = level.status?.toLowerCase() ?? '';
      final approvers = level.approvers ?? [];
      
      bool levelAllApproved = approvers.isNotEmpty && approvers.every((a) {
        final as = a.status?.toLowerCase() ?? '';
        return as == 'approved' || as == 'completed';
      });
      bool levelAnyRejected = status == 'rejected' || approvers.any((a) => a.status?.toLowerCase() == 'rejected');
      
      if (levelAnyRejected) {
        hasRejected = true;
      } else if (levelAllApproved) {
        approvedCount++;
      } else {
        hasPending = true;
      }
    }

    String globalStatus;
    Color statusColor;
    if (hasRejected) {
      globalStatus = "Completed";
      statusColor = Colors.red;
    } else if (hasPending || (ctrl.levels.isNotEmpty && approvedCount < ctrl.levels.length)) {
      globalStatus = "Pending";
      statusColor = Colors.orange;
    } else if (ctrl.levels.isNotEmpty && approvedCount == ctrl.levels.length) {
      globalStatus = "Completed";
      statusColor = Colors.green;
    } else {
      globalStatus = "Unknown";
      statusColor = Colors.grey;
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
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Approval Progress",
                    style: AppTextStyle.mediumHeader.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  4.height,
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: statusColor.withOpacity(0.3)),
                    ),
                    child: Text(
                      "Status: $globalStatus",
                      style: AppTextStyle.smallNormalText.copyWith(
                        color: statusColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
              Text(
                "$approvedCount / ${ctrl.levels.length} Approved",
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
       final l = controller.levels[j];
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
                    color: Colors.white.withOpacity(0.5),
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
                
                if (hasActed) ...[
                  16.height,
                  Divider(height: 1, color: Colors.white.withOpacity(0.1)),
                  16.height,
                  _buildOriginalDecisionInfo(approver),
                ] else if (canApprove) ...[
                  16.height,
                  Divider(height: 1, color: Colors.white.withOpacity(0.1)),
                  16.height,
                  _buildOriginalActionButtons(level, approver),
                ],
              ],
            ),
          );
        }).toList(),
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