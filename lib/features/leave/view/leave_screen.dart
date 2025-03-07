import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/footer_widget.dart';
import '../../../utils/widgets/user_header_widget.dart'; // Ensure UserHeaderWidget is included
import '../controller/leave_controller.dart';
import '../widget/apply_leave_widget.dart';
import '../widget/leave_dashboard_widget.dart';

class LeaveScreen extends StatelessWidget {
  const LeaveScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final LeaveController controller = Get.find<LeaveController>();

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
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      children: [
                        Expanded(
                          child: GetBuilder<LeaveController>(
                            id: controller.leaveUiKey,
                            builder: (controller) {
                              return SingleChildScrollView(
                                child: Column(
                                  children: [
                                    controller.isActive
                                        ? const ApplyLeaveWidget()
                                        : const LeaveDashboardWidget(),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                        const FooterWidget(getStart: false),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            // ignore: prefer_const_constructors
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: const UserHeaderWidget(),
            ),
          ],
        ),
      ),
    );
  }
}
