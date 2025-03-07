import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/features/leave/controller/leave_controller.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/buttons/primary_elevated_button.dart';
import '../../../utils/widgets/footer_widget.dart';
import '../../../utils/widgets/user_header_widget.dart';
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
        const UserHeaderWidget(),
        100.height,
        Text(
          "LEAVE MANAGEMENT",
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
        Row(
          children: [
            const CustomLeaveBalanceCardWidget(
                title: "Casual Leave", used: 10, total: 12),
            20.width,
            const CustomLeaveBalanceCardWidget(
                title: "Sick Leave", used: 6, total: 6),
            20.width,
            const CustomLeaveBalanceCardWidget(
                title: "Special Day", used: 2, total: 2),
          ],
        ),
        20.height,
        Text(
          "LEAVE HISTORY",
          style: AppTextStyle.mediumNormalText.copyWith(
              color: AppColors.white,
              fontSize: 15,
              fontWeight: FontWeight.bold),
        ),
        10.height,
        const Divider(color: AppColors.textGreyColor),
        10.height,
        ListView(
          shrinkWrap: true,
          children: const [
            CustomLeaveHistoryCardWidget(
                title: "Sick Leave",
                days: "2 Days",
                dateRange: "12/03/2024 - 14/03/2024",
                status: "Approved"),
            CustomLeaveHistoryCardWidget(
                title: "Casual Leave",
                days: "2 Days",
                dateRange: "12/03/2024 - 14/03/2024",
                status: "Denied"),
          ],
        ),
        20.height,
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            PrimaryElevatedButton(
              label: "Apply Leave",
              onPressed: controller.toggleLeaveView,
              buttonColor: AppColors.bottomBarBackColor,
              showIcon: true,
              iconPath: AppImages.coreArrowRight,
            ),
          ],
        ),
        20.height,
        const FooterWidget(getStart: false),
      ],
    );
  }
}
