import 'package:flutter/material.dart';
import 'package:office_book_app/utils/widgets/workflow/workflow_custom_widget.dart';

class GatepassWorkflowWidget extends StatelessWidget {
  final String title;
  final List<WorkflowLevel> levels;
  final OnApproveCallback? onApprove;
  final OnRejectCallback? onReject;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback? onRefresh;

  const GatepassWorkflowWidget({
    super.key,
    required this.title,
    required this.levels,
    this.onApprove,
    this.onReject,
    this.isLoading = false,
    this.errorMessage,
    this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final modifiedLevels = levels.map((level) {
      return WorkflowLevel(
        id: level.id,
        placementOrder: level.placementOrder,
        roleName: null, 
        status: level.status,
        approvers: level.approvers.map((approver) {
          return WorkflowApprover(
            id: approver.id,
            firstName: approver.firstName,
            lastName: approver.lastName,
            recipientType: approver.recipientType, 
            status: approver.status,
            canApprove: approver.canApprove,
            reason: approver.reason,
            updatedAt: approver.updatedAt,
            approvedByFirstName: approver.approvedByFirstName,
            approvedByLastName: approver.approvedByLastName,
            currentUserId: approver.currentUserId,
            userId: approver.userId,
            inactiveMessage: approver.inactiveMessage,
          );
        }).toList(),
      );
    }).toList();

    return WorkflowCustomWidget(
      title: title,
      levels: modifiedLevels,
      onApprove: onApprove,
      onReject: onReject,
      isLoading: isLoading,
      errorMessage: errorMessage,
      onRefresh: onRefresh,
    );
  }
}
