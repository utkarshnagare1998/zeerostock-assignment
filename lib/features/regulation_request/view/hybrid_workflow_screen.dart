import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/features/regulation_request/controller/leave_workflow_controller.dart';
import 'package:office_book_app/features/regulation_request/model/leave_work_flow_model.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/constants/app_images.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/widgets/backgourn_image_widget.dart';
import 'package:office_book_app/utils/widgets/workflow/workflow_custom_widget.dart';
import 'package:office_book_app/utils/widgets/hc_normal_appbar_widget.dart';

class HybridWorkflowScreen extends StatelessWidget {
  final String triggerId;
  final String title;
  final bool isReadOnly;

  const HybridWorkflowScreen({
    super.key,
    required this.triggerId,
    this.title = 'Hybrid Approval Workflow',
    this.isReadOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(LeaveWorkflowController());
    controller.fetchWorkflowDetails(triggerId);

    final String currentUserId =
        GetStorage().read(LocalStorageKeyStrings.loggedInUserId)?.toString() ?? '';

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: Stack(
        children: [
          Padding(
            padding:  EdgeInsets.only(bottom:MediaQuery.of(context).padding.bottom),
            child: Column(
              children: [
                const BackgroundImageWidget(
                  mobileHeightFactor: 0.25,
                  webHeight: 0.2,
                  imagePath: AppImages.dashboardScreenBgImage,
                ),
                Expanded(
                  child: GetBuilder<LeaveWorkflowController>(
                    builder: (ctrl) {
                      final levels = _mapToWorkflowLevels(ctrl.levels, currentUserId);
                
                      return SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            8.height,
                            WorkflowCustomWidget(
                              title: 'Request Progress',
                              levels: levels,
                              isLoading: ctrl.isLoading,
                              errorMessage: ctrl.errorMessage,
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                                                          onRefresh: () => ctrl.fetchWorkflowDetails(triggerId),
                              onApprove: isReadOnly
                                  ? null
                                  : (approverId) async {
                                      for (var level in ctrl.levels) {
                                        if (level.approvers != null) {
                                          final approver = level.approvers!
                                              .firstWhereOrNull((a) => a.id == approverId);
                                          if (approver != null) {
                                            await ctrl.takeAction(
                                              level: level,
                                              status: 'approved',
                                              reason: '',
                                              approverId: approverId,
                                            );
                                            break;
                                          }
                                        }
                                      }
                                    },
                              onReject: isReadOnly
                                  ? null
                                  : (approverId, reason) async {
                                      for (var level in ctrl.levels) {
                                        if (level.approvers != null) {
                                          final approver = level.approvers!
                                              .firstWhereOrNull((a) => a.id == approverId);
                                          if (approver != null) {
                                            await ctrl.takeAction(
                                              level: level,
                                              status: 'rejected',
                                              reason: reason,
                                              approverId: approverId,
                                            );
                                            break;
                                          }
                                        }
                                      }
                                    },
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
          ),
    
          Positioned(
            top: 40,
            left: 20,
            right: 20,
            child: HcNormalAppbarWidget(
              title: title,
            ),
          ),
        ],
      ),
    );
  }

  List<WorkflowLevel> _mapToWorkflowLevels(List<Level> modelLevels, String currentUserId) {
    return modelLevels.map((level) {
      return WorkflowLevel(
        id: level.id ?? '',
        placementOrder: level.placementOrder ?? 0,
        roleName: level.role?.name ?? level.recipientType?.name,
        status: level.status ?? 'pending',
        approvers: (level.approvers ?? []).map((a) {
          final firstName = a.levelApprover?.approverUser?.firstName ?? '';
          final lastName = a.levelApprover?.approverUser?.lastName ?? '';

          return WorkflowApprover(
            id: a.id ?? '',
            firstName: firstName,
            lastName: lastName,
            status: a.status ?? 'pending',
            canApprove: a.canApprove ?? false,
            reason: a.reason?.toString(),
            updatedAt: a.updatedAt,
            approvedByFirstName: a.approvedBy?.firstName,
            approvedByLastName: a.approvedBy?.lastName,
            currentUserId: currentUserId,
            userId: a.userId,
          );
        }).toList(),
      );
    }).toList();
  }
}
