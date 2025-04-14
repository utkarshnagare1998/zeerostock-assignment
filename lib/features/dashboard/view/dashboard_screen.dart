import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/custom_drawer_widget.dart';
import '../../../utils/widgets/footer_widget.dart';
import '../../../utils/widgets/user_header_widget.dart';
import '../../shimmer/attendance_shimmmer_loadder.dart';
import '../controller/calendar_controller.dart';
import '../controller/dashboard_controller.dart';
import '../model/attendance_response_model.dart';
import '../model/history_log_model.dart';
import '../widget/attendace_dashboard_widget.dart';
import '../widget/custom_attendance_log_widget.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
    final DashboardController dashboardController =
        Get.find<DashboardController>();
    final CalendarController calendarController =
        Get.find<CalendarController>();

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
                child: GetBuilder<DashboardController>(
                  id: dashboardController.dashboardUiChangeKey,
                  builder: (controller) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0),
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        child: Column(
                          children: [
                            controller.isLoading
                                ? const AttendanceShimmerLoader()
                                : controller.isActive
                                    ? CustomAttendanceLogWidget(
                                        date: calendarController
                                            .formatHeaderDate(),
                                        inTime: "08:00 AM",
                                        outTime: "08:00 PM",
                                        totalTime: "08:00 Hour",
                                        historyLogs: _buildHistoryLogs(calendarController),
                                      )
                                    : const AttendaceDashboardWidget(),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(left: 20.0, bottom: 20),
                child: FooterWidget(
                  getStart: false,
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(20),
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
    );
  }
  
 List<HistoryLogModel> _buildHistoryLogs(CalendarController calendarController) {
  final List<HistoryLogModel> logs = [];
  
  // Add In Time log if data exists
  final String? inTime = calendarController.selectedDateAttendance?.inTime?.toString();
  final String? inStatus = calendarController.selectedDateAttendance?.status?.toString();
  
  if (inTime != null && inTime.isNotEmpty && inTime != "N/A") {
    logs.add(
      HistoryLogModel(
        buttonText: "In",
        location: "Paregaon Office",
        time: inTime,
        buttonColor: AppColors.parentBgColor,
        onTap: () {},
        status: inStatus ?? "",
      ),
    );
  }
  
  // Add Break and Resume logs if data exists
  final List<Break>? breaks = calendarController.selectedDateAttendance?.breaks;
  
  if (breaks != null && breaks.isNotEmpty) {
    for (int i = 0; i < breaks.length; i++) {
      final Break breakItem = breaks[i];
      
      // Add Break Time log
      final String? breakTime = breakItem.breakTime?.toString();
      if (breakTime != null && breakTime.isNotEmpty) {
        logs.add(
          HistoryLogModel(
            buttonText: "Break",
            location: "Paregaon Office",
            time: breakTime,
            buttonColor: Colors.lightBlue.withOpacity(0.2), // You may need to define this color
            onTap: () {},
            status: inStatus ?? "",
          ),
        );
      }
      
      // Add Resume Time log
      final String? resumeTime = breakItem.resumeTime?.toString();
      if (resumeTime != null && resumeTime.isNotEmpty) {
        logs.add(
          HistoryLogModel(
            buttonText: "Resume",
            location: "Paregaon Office",
            time: resumeTime,
            buttonColor: Colors.red.withOpacity(0.2), 
            onTap: () {},
            status: inStatus ?? "",
          ),
        );
      }
    }
  }
  
  // Add Out Time log if data exists
  final String? outTime = calendarController.selectedDateAttendance?.outTime?.toString();
  final String? outStatus = calendarController.selectedDateAttendance?.status?.toString();
  
  if (outTime != null && outTime.isNotEmpty && outTime != "N/A") {
    logs.add(
      HistoryLogModel(
        buttonText: "Out",
        location: "Paregaon Office",
        time: outTime,
        buttonColor: AppColors.outButtonColor,
        onTap: () {},
        status: outStatus ?? "",
      ),
    );
  }
  
  return logs;
}

}