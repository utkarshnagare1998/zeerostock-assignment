import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/features/task/controller/task_controller.dart';
import 'package:office_book_app/utils/constants/app_strings.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/navigation/route_manager.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';
import 'custom_task_balance_card_widget.dart';
import 'custom_task_widget.dart';
import 'package:go_router/go_router.dart';

class TaskDashboardWidget extends StatelessWidget {
  const TaskDashboardWidget({super.key});

  @override
  Widget build(BuildContext context) {
    Get.find<TaskController>();
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppStrings.mytaskText,
            style: AppTextStyle.mediumNormalText.copyWith(
                color: AppColors.white,
                fontSize: 15,
                fontWeight: FontWeight.bold),
          ),
          10.height,
          const Divider(color: AppColors.textGreyColor),
          10.height,
          SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                const CustomTaskBalanceCardWidget(
                    title: "New", used: 10, total: 12),
                10.width,
                const CustomTaskBalanceCardWidget(
                    title: "In Progress", used: 6, total: 6),
                10.width,
                const CustomTaskBalanceCardWidget(
                    title: "Pending", used: 2, total: 2),
              ],
            ),
          ),
          20.height,
          Text(
            AppStrings.detailsText,
            style: AppTextStyle.mediumNormalText.copyWith(
                color: AppColors.white,
                fontSize: 15,
                fontWeight: FontWeight.bold),
          ),
          10.height,
          const Divider(color: AppColors.textGreyColor),
          10.height,
          // With this:
          InkWell(
            onTap: () {
              LocalStorageKeyStrings.appNavKey.currentContext
                  ?.push(AppRouter.viewTaskScreen);
            },
            splashColor: Colors.transparent,
            highlightColor: Colors.transparent,
            child: GetBuilder<TaskController>(
              id: TaskController.taskDataWidgetKey,
              builder: (controller) {
                if (controller.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                final tasksConfigs = controller.taskDataResponse?.tasks;
                if (tasksConfigs == null || tasksConfigs.isEmpty) {
                  return Column(
                    children: [
                      100.height,
                      30.height,
                      const Icon(
                        size: 60,
                        Icons.history_outlined,
                        color: AppColors.textGreyColor,
                      ),
                      10.height,
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text("No Task Request Available",
                              style: AppTextStyle.mediumNormalText.copyWith(
                                  color: AppColors.textGreyColor,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500)),
                        ],
                      ),
                    ],
                  );
                }
                return ListView.builder(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  physics: const BouncingScrollPhysics(),
                  itemCount: tasksConfigs.length,
                  itemBuilder: (context, index) {
                    final task = tasksConfigs[index];
                    return CustomTaskWidget(
                      title: task.title ?? "Unknown Task",
                      priority: task.milestone ?? "Unknown Milestone",
                      dueDate: task.dueDate.toString(),
                      status: task.status ?? "Unknown Status",
                      statusColor: AppColors.parentBgColor,
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
