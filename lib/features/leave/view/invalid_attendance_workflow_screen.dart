import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controller/invalid_attendance_workflow_controller.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/hc_normal_appbar_widget.dart';
import '../../../utils/widgets/workflow/workflow_custom_widget.dart';

class InvalidAttendanceWorkflowScreen extends StatelessWidget {
  final String requestId;

  const InvalidAttendanceWorkflowScreen({
    super.key,
    required this.requestId,
  });

  @override
  Widget build(BuildContext context) {
    Get.put(InvalidAttendanceWorkflowController(requestId), tag: requestId);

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
                  child: GetBuilder<InvalidAttendanceWorkflowController>(
                    tag: requestId,
                    dispose: (_) {
                      Get.delete<InvalidAttendanceWorkflowController>(tag: requestId);
                    },
                    builder: (controller) {
                        return Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: WorkflowCustomWidget(
                            title: "Approval Workflow",
                            levels: controller.workflowLevels,
                            isLoading: controller.isLoading,
                            errorMessage: controller.errorMessage,
                            onApprove: null,
                            onReject: null,
                            onRefresh: () {
                              controller.fetchWorkflowData();
                            },
                            shrinkWrap: false,
                            physics: const BouncingScrollPhysics(),
                            // listPadding: const EdgeInsets.all(20),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
               Positioned(
                top: 0,
                left: 20,
                right: 20,
                child: HcNormalAppbarWidget(
                  title: 'Workflow Details',
                ),
              ),
            ],
          ),
        ),
      );
    }
  }
