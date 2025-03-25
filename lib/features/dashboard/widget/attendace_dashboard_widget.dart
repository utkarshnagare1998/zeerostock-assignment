import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/constants/app_strings.dart';
import '../../../utils/constants/button_strings.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/buttons/primary_elevated_button.dart';
import '../controller/dashboard_controller.dart';
import 'custom_time_tracker_widget.dart';
import 'dark_theme_week_calendar_widget.dart';

class AttendaceDashboardWidget extends StatelessWidget {
  const AttendaceDashboardWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final DashboardController dashboardController =
        Get.find<DashboardController>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.attendanceText,
          style: AppTextStyle.mediumNormalText.copyWith(
              color: AppColors.white,
              fontSize: 15,
              fontWeight: FontWeight.bold),
        ),
        10.height,
        const Row(
          children: [
            Expanded(
                child: Divider(
              color: AppColors.textGreyColor,
            ))
          ],
        ),
        10.height,
        DarkThemeWeekCalendarWidget(),
        30.height,
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              const CustomTimeTrackerWidget(
                title: AppStrings.lnTimeText,
                time: "08:00 AM",
              ),
              10.width,
              const CustomTimeTrackerWidget(
                title: AppStrings.outTimeText,
                time: "08:00 PM",
              ),
              10.width,
              const CustomTimeTrackerWidget(
                title: AppStrings.totalTimeText,
                time: "08:00 Hour",
              ),
            ],
          ),
        ),
        20.height,
        Row(
          children: [
            PrimaryElevatedButton(
              label: ButtonStrings.inOfficeText,
              onPressed: () {
                dashboardController.puntchInOut("in_time", "punch_in");
              },
              buttonColor: AppColors.parentBgColor,
            ),
            20.width,
            PrimaryElevatedButton(
              label: ButtonStrings.punchOutText,
              onPressed: () {
                dashboardController.puntchInOut("out_time", "punch_out");
              },
              iconPath: AppImages.coreArrowRight,
              showIcon: true,
              // ignore: prefer_const_constructors
              buttonColor: Color(0xff767676),
            )
          ],
        )
      ],
    );
  }
}
