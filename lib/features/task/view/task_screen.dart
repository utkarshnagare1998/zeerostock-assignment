import 'package:flutter/material.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/footer_widget.dart';
import '../../../utils/widgets/user_header_widget.dart';
import '../widget/custom_task_balance_card_widget.dart';
import '../widget/custom_task_widget.dart';

class TaskScreen extends StatelessWidget {
  const TaskScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: AppColors.backgroundColor,
        body: Stack(
          children: [
            Column(
              children: [
                const BackgroundImageWidget(
                  mobileHeightFactor: 0.23,
                  webHeight: 0.2,
                  imagePath: AppImages.dashboardScreenBgImage,
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "MY TASKS",
                          style: AppTextStyle.mediumNormalText.copyWith(
                              color: AppColors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.bold),
                        ),
                        10.height,
                        const Divider(color: AppColors.textGreyColor),
                        10.height,
                        Row(
                          children: [
                            const CustomTaskBalanceCardWidget(
                                title: "New", used: 10, total: 12),
                            20.width,
                            const CustomTaskBalanceCardWidget(
                                title: "In Progress", used: 6, total: 6),
                            20.width,
                            const CustomTaskBalanceCardWidget(
                                title: "Pending", used: 2, total: 2),
                          ],
                        ),
                        20.height,
                        Text(
                          "DETAILS",
                          style: AppTextStyle.mediumNormalText.copyWith(
                              color: AppColors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.bold),
                        ),
                        10.height,
                        const Divider(color: AppColors.textGreyColor),
                        10.height,

                        /// ✅ **This is the correct way to handle scrolling**
                        Expanded(
                          child: ListView(
                            children: const [
                              CustomTaskWidget(
                                title: "Get Building Permissions",
                                priority: "High",
                                dueDate: "12/2/2024",
                                status: "In Progress",
                                statusColor: AppColors.parentBgColor,
                              ),
                              CustomTaskWidget(
                                title: "Build Gaogotha Foundation Company",
                                priority: "High",
                                dueDate: "12/2/2024",
                                status: "Blocked",
                                statusColor: AppColors.outButtonColor,
                              ),
                            ],
                          ),
                        ),

                        20.height,
                        const FooterWidget(getStart: false),
                      ],
                    ),
                  ),
                )
              ],
            ),
            const Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  UserHeaderWidget(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
