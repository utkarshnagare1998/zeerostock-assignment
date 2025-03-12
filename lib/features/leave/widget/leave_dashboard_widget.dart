import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/constants/app_strings.dart';
import '../../../utils/constants/button_strings.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/navigation/route_manager.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/buttons/primary_elevated_button.dart';
import '../controller/leave_controller.dart';
import 'custom_leave_balance_card_widget.dart';
import 'custom_leave_history_card_widget.dart';

class LeaveDashboardWidget extends StatelessWidget {
  const LeaveDashboardWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final LeaveController controller = Get.find<LeaveController>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.leaveManagementText,
          style: AppTextStyle.mediumNormalText.copyWith(
              color: AppColors.white,
              fontSize: 15,
              fontWeight: FontWeight.bold),
        ),
        10.height,
        const Divider(color: AppColors.textGreyColor),
        10.height,
        Text(
          "2025-26",
          style: AppTextStyle.mediumNormalText.copyWith(
              color: AppColors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold),
        ),
        10.height,
        SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              const CustomLeaveBalanceCardWidget(
                  title: "Casual Leave", used: 10, total: 12),
              10.width,
              const CustomLeaveBalanceCardWidget(
                  title: "Sick Leave", used: 6, total: 6),
              10.width,
              const CustomLeaveBalanceCardWidget(
                  title: "Special Leave", used: 2, total: 2),
              10.width,
              const CustomLeaveBalanceCardWidget(
                  title: "Mendarity Leave", used: 2, total: 4),
            ],
          ),
        ),
        20.height,
        Text(
          AppStrings.leaveHistoryText,
          style: AppTextStyle.mediumNormalText.copyWith(
              color: AppColors.white,
              fontSize: 15,
              fontWeight: FontWeight.bold),
        ),
        10.height,
        const Divider(color: AppColors.textGreyColor),
        10.height,
        const CustomLeaveHistoryCardWidget(
            title: "Sick Leave",
            days: "2 Days",
            dateRange: "12/03/2024 - 14/03/2024",
            status: "Approved"),
        const CustomLeaveHistoryCardWidget(
            title: "Casual Leave",
            days: "2 Days",
            dateRange: "12/03/2024 - 14/03/2024",
            status: "Denied"),
        20.height,
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            PrimaryElevatedButton(
              label: ButtonStrings.applyLeaveText,
              onPressed: () => LocalStorageKeyStrings.appNavKey.currentContext
                  ?.push(AppRouter.leaveApplyScreen),
              buttonColor: AppColors.parentBgColor,
              showIcon: true,
              iconPath: AppImages.coreArrowRight,
            ),
          ],
        ),
      ],
    );
  }
}
