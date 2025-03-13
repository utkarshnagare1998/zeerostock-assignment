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
    final TaskController taskController = Get.find<TaskController>();
    return Column(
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
        InkWell(
          onTap: () {
           LocalStorageKeyStrings.appNavKey.currentContext?.push(AppRouter.viewTaskScreen);
          },
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
          child: const CustomTaskWidget(
            title: "Get Building Permissions",
            priority: "High",
            dueDate: "12/2/2024",
            status: "In Progress",
            statusColor: AppColors.parentBgColor,
          ),
        ),
        const CustomTaskWidget(
          title: "Build Gaogotha Foundation Company",
          priority: "High",
          dueDate: "12/2/2024",
          status: "Blocked",
          statusColor: AppColors.outButtonColor,
        ),
      ],
    );
  }
}
