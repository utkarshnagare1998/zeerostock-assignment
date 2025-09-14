// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/custom_drawer_widget.dart';
import '../../../utils/widgets/footer_widget.dart';
import '../../../utils/widgets/user_header_widget.dart';
import '../../bottom_nav_bar/bottom_navigation_handler.dart';
import '../../shimmer/leave_shimmer_loadder.dart';
import '../widget/leave_dashboard_widget.dart';
import '../controller/leave_controller.dart';

class LeaveScreen extends StatelessWidget with BackNavigationHandler {
  const LeaveScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
    final controller = Get.find<LeaveController>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.refreshData();
      controller.resetToDefaultTab();
    });

    // Use PopScope instead of WillPopScope for better compatibility
    return PopScope(
      canPop: false,
      onPopInvoked: (bool didPop) async {
        if (didPop) return;
        
        bool shouldExit = await handleBackPress(context);
        if (shouldExit && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        key: scaffoldKey,
        backgroundColor: AppColors.backgroundColor,
        drawer: const CustomDrawer(),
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
                  child: Column(
                    children: [
                      Expanded(
                        child: RefreshIndicator.adaptive(
                          color: AppColors.parentBgColor,
                          backgroundColor: AppColors.cardBackgroundColor,
                          onRefresh: () async {
                            await controller.refreshData();
                          },
                          child: ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            children: [
                              GetBuilder<LeaveController>(
                                id: LeaveController().leaveShimmerKey,
                                builder: (controller) {
                                  return controller.isLoading
                                      ? const LeaveShimmerLoader()
                                      : const Column(
                                          children: [
                                            LeaveDashboardWidget(),
                                          ],
                                        );
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.only(left: 20, bottom: 20),
                        child: FooterWidget(getStart: false),
                      ),
                    ],
                  ),
                )
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20,vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  UserHeaderWidget(
                    scaffoldKey: scaffoldKey,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}