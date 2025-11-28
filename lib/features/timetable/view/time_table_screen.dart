// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/features/timetable/widgtes/timetable_date_info_widget.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/constants/app_images.dart';
import '../../../../utils/logger_service.dart';
import '../../../../utils/widgets/backgourn_image_widget.dart';
import '../../../../utils/widgets/buttons/primary_elevated_button.dart';
import '../../../../utils/widgets/custom_drawer_widget.dart';
import '../../../../utils/widgets/footer_widget.dart';
import '../../../../features/bottom_nav_bar/bottom_nav_bar_controller.dart';
import '../../../../utils/widgets/user_header_widget.dart';

import '../../bottom_nav_bar/bottom_navigation_handler.dart';
import '../controller/time_table_calendar_controller.dart';
import '../widgtes/time_table_calendar_wiget.dart';
import '../widgtes/timetable_schedule_widget.dart';

class TimetableScreen extends StatelessWidget with BackNavigationHandler {
  const TimetableScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
    final TimetableController controller = Get.put(TimetableController());
    final BottomNavBarController bottomNavController =
        Get.find<BottomNavBarController>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.initializeTimetable();
    });

    return PopScope(
      canPop: false,
      onPopInvoked: (bool didPop) async {
        LoggerService.log(
            "=== TIMETABLE SCREEN: PopScope onPopInvoked triggered, didPop: $didPop ===");

        if (didPop) {
          return;
        }

        bool shouldExit = await handleBackPress(context);
        LoggerService.log(
            "=== TIMETABLE SCREEN: handleBackPress returned: $shouldExit ===");

        if (shouldExit && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: SafeArea(
        bottom: true,
      top: false,
        child: Scaffold(
          key: scaffoldKey,
          drawer: const CustomDrawer(),
          backgroundColor: AppColors.backgroundColor,
          body: Stack(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const BackgroundImageWidget(
                    mobileHeightFactor: 0.25,
                    webHeight: 0.2,
                    imagePath: AppImages.dashboardScreenBgImage,
                  ),
                   Padding(
                     padding: const EdgeInsets.only(left: 20),
                     child: Text(
                            "Timetable",
                            style: AppTextStyle.mediumNormalText.copyWith(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: AppColors.white,
                            ),
                          ),
                   ),
                   15.height,
                  Expanded(
                    child: GetBuilder<TimetableController>(
                      builder: (_) {
                        if (controller.isLoading) {
                          return const Center(
                            child: CircularProgressIndicator(
                              color: AppColors.parentBgColor,
                            ),
                          );
                        }
        
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20.0, vertical: 0),
                          child:controller.showCalendar
    ? ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        children: [
          TimetableCalendarWidget(controller: controller),
          20.height,
        ],
      )
    : Column(
        children: [
          TimetableDateInfoWidget(controller: controller),
          15.height,
          Expanded(
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              children: [
                TimetableScheduleWidget(controller: controller),
                20.height,
              ],
            ),
          ),
        ],
      )
                        );
                      },
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.only(left: 20.0, bottom: 20),
                    child: FooterWidget(
                      getStart: false,
                      isLast: true,
                    ),
                  ),
                ],
              ),
        
              // Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    UserHeaderWidget(
                      scaffoldKey: scaffoldKey,
                    ),
                    20.height,
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                      
                        // GetBuilder<TimetableController>(
                        //   builder: (_) {
                        //     final bool canCreateSchedule = bottomNavController
                        //         .hasPermissionAction('TT', 'create');
                        //     return PrimaryElevatedButton(
                        //       label: "View Schedule",
                        //       onPressed: canCreateSchedule
                        //           ? () => {
                        //                 // Navigate to create/view screen
                        //                 // LocalStorageKeyStrings
                        //                 //     .appNavKey.currentContext
                        //                 //     ?.push(AppRoutes.fullScheduleScreen)
                        //               }
                        //           : null,
                        //       buttonColor: canCreateSchedule
                        //           ? AppColors.backgroundColor
                        //           : AppColors.textGreyColor.withOpacity(0.5),
                        //       fontSize: 14,
                        //       borderRadius: 20,
                        //     );
                        //   },
                        // ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}