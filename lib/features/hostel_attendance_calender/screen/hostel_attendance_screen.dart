import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/features/hostel_attendance_calender/controller/hostel_attendance_data_controller.dart';
import 'package:office_book_app/features/hostel_attendance_calender/widget/monthly_hostel_calendar_widget.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/constants/app_images.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';
import 'package:office_book_app/utils/widgets/backgourn_image_widget.dart';
import 'package:office_book_app/utils/widgets/custom_drawer_widget.dart';
import 'package:office_book_app/utils/widgets/footer_widget.dart';
import 'package:office_book_app/utils/widgets/user_header_widget.dart';

class HostelAttendanceDetailsScreen extends StatelessWidget {
  const HostelAttendanceDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
    final controller = Get.find<HostelAttendanceDataController>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.resetToCurrentMonth();
      controller.initializeAttendance();
    });

    return Scaffold(
      key: scaffoldKey,
      drawer: const CustomDrawer(),
      backgroundColor: AppColors.backgroundColor,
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
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      _buildHeader(),
                      14.height,
                      Expanded(
                        child: GetBuilder<HostelAttendanceDataController>(
                          id: HostelAttendanceDataController.calendarKey,
                          builder: (controller) {
                            if (controller.isLoading) {
                              return const Center(
                                child: CircularProgressIndicator(
                                  color: AppColors.white,
                                ),
                              );
                            }

                            if (controller.errorMessage != null &&
                                controller.errorMessage!.isNotEmpty) {
                              return Center(
                                child: Text(
                                  controller.errorMessage!,
                                  style: AppTextStyle.mediumNormalText.copyWith(
                                    color: AppColors.white,
                                    fontSize: 16,
                                  ),
                                ),
                              );
                            }

                            if (controller.hasHostelPermission) {
                              return const MonthlyHostelCalendarWidget();
                            }

                            return const Center(
                              child: CircularProgressIndicator(
                                color: AppColors.parentBgColor,
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(left: 20, bottom: 20),
                child: FooterWidget(
                  getStart: false,
                  isLast: true,
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Column(
              children: [
                UserHeaderWidget(
                  scaffoldKey: scaffoldKey,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return GetBuilder<HostelAttendanceDataController>(
      id: HostelAttendanceDataController.attendanceKey,
      builder: (controller) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "My Hostel Attendance",
              style: AppTextStyle.mediumNormalText.copyWith(
                color: AppColors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        );
      },
    );
  }
}
