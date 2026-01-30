import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';
import 'package:office_book_app/utils/widgets/workflow/workflow_custom_widget.dart';
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import '../controller/getpass_controller.dart';
import '../../../../utils/constants/app_images.dart';
import '../../../../utils/widgets/backgourn_image_widget.dart';
import '../../../../utils/widgets/hc_normal_appbar_widget.dart';

class GatepassWorkflowScreen extends StatelessWidget {
  final String gatepassId;
  final bool isEditable;
  final String? userName;
  final String? reason;

  const GatepassWorkflowScreen({
    super.key,
    required this.gatepassId,
    this.isEditable = false,
    this.userName,
    this.reason,
  });

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<GatepassController>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.fetchWorkflowDetails(gatepassId);
    });

    final currentUserId = GetStorage().read(LocalStorageKeyStrings.loggedInUserId)?.toString() ?? '';
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
     
      body: Stack(
        children: [
          SafeArea(
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: 60.height,
                ),
                SliverToBoxAdapter(
                  child: SizedBox(height: screenHeight * 0.15),
                ),
                SliverToBoxAdapter(
                  child: GetBuilder<GatepassController>(
                    id: controller.workflowViewKey,
                    builder: (_) {
                      if (controller.isLoading) {
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.only(top: 50),
                            child: CircularProgressIndicator(
                              color: AppColors.parentBgColor,
                            ),
                          ),
                        );
                      }

                      if (controller.workflowErrorMessage != null) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Text(
                              controller.workflowErrorMessage!,
                              style: AppTextStyle.mediumNormalText.copyWith(color: Colors.red),
                            ),
                          ),
                        );
                      }
                      
                      if (controller.levels.isEmpty) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Text(
                              "No workflow details found.",
                              style: AppTextStyle.mediumNormalText.copyWith(color: AppColors.textGreyColor),
                            ),
                          ),
                        );
                      }

                      final workflowLevels = controller.levels.map((level) {
                        return WorkflowLevel(
                          id: level.id,
                          placementOrder: level.placementOrder,
                          roleName: level.recipientType.name,
                          status: level.status,
                          approvers: level.approvers.map((approver) {
                            return WorkflowApprover(
                              id: approver.id,
                              firstName: approver.levelApprover.approverUser.firstName,
                              lastName: approver.levelApprover.approverUser.lastName,
                              status: approver.status,
                              canApprove: isEditable && approver.canApprove, 
                              reason: approver.reason?.toString(),
                              updatedAt: approver.updatedAt,
                              approvedByFirstName: approver.approvedBy.firstName,
                              approvedByLastName: approver.approvedBy.lastName,
                              currentUserId: currentUserId,
                              userId: approver.userId,
                              recipientType: level.recipientType.name,
                            );
                          }).toList(),
                        );
                      }).toList();

                      return WorkflowCustomWidget(
                        title: "Gatepass Workflow Status",
                        levels: workflowLevels,
                        isLoading: controller.isLoading,
                        errorMessage: controller.workflowErrorMessage,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        onRefresh: () => controller.fetchWorkflowDetails(gatepassId),
                        onApprove: isEditable ? (id) async {
                          await controller.approveWorkflow(id, 'approved', '');
                        } : null,
                        onReject: isEditable ? (id, reason) async {
                          await controller.approveWorkflow(id, 'rejected', reason);
                        } : null,
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: IgnorePointer(
              child: Container(
                color: Colors.transparent,
                child: const BackgroundImageWidget(
                  mobileHeightFactor: 0.25,
                  webHeight: 0.2,
                  imagePath: AppImages.dashboardScreenBgImage,
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: HcNormalAppbarWidget(
                title: "Gatepass Workflow",
                textColor: AppColors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}