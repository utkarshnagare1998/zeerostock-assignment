import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/features/profile/controller/resignation_controller.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';
import '../../../utils/widgets/workflow/workflow_custom_widget.dart';
import '../model/get_my_own_approval_resignation_request_model.dart' as model;

class ResignationWorkflowScreen extends StatefulWidget {
  final String resignationRequestId;
  final model.User user;

  const ResignationWorkflowScreen({
    super.key,
    required this.resignationRequestId,
    required this.user,
  });

  @override
  State<ResignationWorkflowScreen> createState() =>
      _ResignationWorkflowScreenState();
}

class _ResignationWorkflowScreenState extends State<ResignationWorkflowScreen> {
  final controller = Get.find<ResignationController>();

  @override
  void initState() {
    super.initState();
    controller.getWorkflowData(widget.resignationRequestId);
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
          'Workflow Details',
          style: AppTextStyle.largeHeader.copyWith(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: GetBuilder<ResignationController>(
        id: 'resignation_workflow',
        builder: (ctrl) {
          final user = widget.user;
          String status = ctrl.workflowLevels.isNotEmpty
              ? ctrl.workflowLevels.first.status
              : 'Pending';

          return Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.cardBackgroundColor,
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
                        "${user.firstName[0]}${user.lastName[0]}",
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
                            "${user.firstName} ${user.lastName}",
                            style: AppTextStyle.largeHeader.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                          4.height,
                          Row(
                            children: [
                              Icon(Icons.phone,
                                  size: 14, color: Colors.grey.shade400),
                              4.width,
                              Text(
                                user.phone,
                                style: AppTextStyle.mediumNormalText.copyWith(
                                  color: Colors.grey.shade400,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              
              Expanded(
                child: ctrl.workflowLevels.isEmpty
                    ? Center(
                        child: Text(
                          "No workflow data available",
                          style: AppTextStyle.mediumNormalText
                              .copyWith(color: Colors.grey),
                        ),
                      )
                    : WorkflowCustomWidget(
                        title: 'Approval Workflow',
                        levels: ctrl.workflowLevels,
                        onApprove: (approverId) async {
                          await ctrl.approveWorkflow(approverId);
                          await ctrl.getWorkflowData(widget.resignationRequestId);
                        },
                        onReject: (approverId, reason) async {
                          await ctrl.rejectWorkflow(approverId, reason);
                          await ctrl.getWorkflowData(widget.resignationRequestId);
                        },
                        isLoading: ctrl.isLoadingWorkflow,
                        errorMessage: ctrl.workflowErrorMessage,
                        onRefresh: () {
                          ctrl.getWorkflowData(widget.resignationRequestId);
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
