import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/extension/sized_box_extension.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/data_not_found/data_not_found_button_widget.dart';
import '../controller/employee_pip_task_controller.dart';
import '../model/employee_pip_model.dart';
import '../widgets/pip_task_card_widget.dart';

class EmployeePipTaskScreen extends StatelessWidget {
  final Pip pip;

  const EmployeePipTaskScreen({
    super.key,
    required this.pip,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: Stack(
        children: [
          const Column(
            children: [
              BackgroundImageWidget(
                mobileHeightFactor: 0.25,
                webHeight: 0.2,
                imagePath: AppImages.dashboardScreenBgImage,
              ),
            ],
          ),
          GetBuilder<PipTaskController>(
            id: "assetWidgetKey",
            global: false,
            init: PipTaskController(pip: pip)..fetchTaskDetails(),
            builder: (controller) {
              final taskHeader =
                  "PIP Tasks (${controller.completedTasksCount}/${controller.totalTasks})";
              if (controller.isLoading) {
                return const Center(
                  child:
                      CircularProgressIndicator(color: AppColors.parentBgColor),
                );
              }

              if (controller.tasks.isEmpty) {
                return const Center(
                  child: DataNotFoundButtonWidget(
                    title: "No Task Found",
                    des: "",
                    buttonActive: false,
                  ),
                );
              }

              return Stack(
                children: [
                  Positioned(
                    top: 160,
                    left: 16,
                    child: Text(
                      taskHeader,
                      style: AppTextStyle.largeHeader.copyWith(
                        color: AppColors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Positioned.fill(
                    top: 220,
                    child: RefreshIndicator.adaptive(
                      onRefresh: controller.fetchTaskDetails,
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        itemCount: controller.tasks.length,
                        separatorBuilder: (_, __) => 14.height,
                        itemBuilder: (context, index) {
                          final task = controller.tasks[index];
                          return PipTaskCardWidget(
                            controller: controller,
                            task: task,
                            responseController:
                                controller.responseControllerForTask(task),
                            statusText: controller.displayStatusForTask(task),
                            statusColor: controller.statusColorForTask(task),
                            isResponseEnabled:
                                controller.isResponseEnabledForTask(task),
                            isSubmitting: controller.isSubmittingTask(task),
                            showResponseInput:
                                controller.shouldShowResponseInput(task),
                            feedbackText: controller.feedbackForTask(task),


                            isTitleExpanded:
                                controller.isTaskTitleExpanded(task),
                            onTitleTap: () => controller.toggleTaskTitle(task),
                            isDescriptionExpanded:
                                controller.isTaskDescriptionExpanded(task),
                            onDescriptionTap: () =>
                                controller.toggleTaskDescription(task),
                            onSendTap: (_) =>
                                controller.submitTaskResponse(task),
                            daysText: controller.taskDaysText(task),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          Positioned(
            top: 10,
            left: 18,
            right: 14,
            child: Row(
              children: [
                InkWell(
                  onTap: () =>
                      LocalStorageKeyStrings.appNavKey.currentState?.pop(),
                  borderRadius: BorderRadius.circular(18),
                  child: const Padding(
                    padding: EdgeInsets.all(4),
                    child: Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 28,
                      color: AppColors.black,
                    ),
                  ),
                ),
                8.width,
                Expanded(
                  child: Text(
                    "PIP Tasks Requests",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyle.largeHeader.copyWith(
                      color: AppColors.black,
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
