import 'package:flutter/material.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/buttons/primary_elevated_button.dart';
import '../../../utils/widgets/footer_widget.dart';
import '../../../utils/widgets/user_header_widget.dart';
import '../widget/custom_leave_balance_card_widget.dart';
import '../widget/custom_leave_history_card_widget.dart';

class LeaveScreen extends StatelessWidget {
  const LeaveScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: AppColors.backgroundColor,
        body: Stack(children: [
          const BackgroundImageWidget(
            mobileHeightFactor: 0.23,
            webHeight: 0.2,
            imagePath: AppImages.dashboardScreenBgImage,
          ),
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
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
                const Row(
                  children: [
                    Expanded(
                        child: Divider(
                      color: AppColors.textGreyColor,
                    ))
                  ],
                ),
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
                const Row(
                  children: [
                    Expanded(
                        child: Divider(
                      color: AppColors.textGreyColor,
                    ))
                  ],
                ),
                10.height,
                Expanded(
                  child: ListView(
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
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    PrimaryElevatedButton(
                      label: "Apply Leave",
                      onPressed: () {},
                      buttonColor: AppColors.bottomBarBackColor,
                      showIcon: true,
                      iconPath: AppImages.coreArrowRight,
                    ),
                  ],
                ),
                20.height,
                const FooterWidget(getStart: false),
              ],
            ),
          ),
        ]),
      ),
    );
  }
}
