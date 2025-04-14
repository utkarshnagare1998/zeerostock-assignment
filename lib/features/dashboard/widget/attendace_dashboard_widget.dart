import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_strings.dart';
import '../../../utils/constants/button_strings.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/buttons/primary_elevated_button.dart';
import '../controller/dashboard_controller.dart';
import '../controller/calendar_controller.dart';
import 'custom_time_tracker_widget.dart';
import 'dark_theme_week_calendar_widget.dart';

class AttendaceDashboardWidget extends StatelessWidget {
  const AttendaceDashboardWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final DashboardController dashboardController =
        Get.find<DashboardController>();
    final CalendarController calendarController =
        Get.find<CalendarController>();
    // Ensure attendance data is loaded
    calendarController.getAttendanceData();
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
        // GetBuilder<CalendarController>(
        //   id: calendarController.calendarWidgetKey,
        //   builder: (controller) {
        //     // Display selected date attendance information
        //     return Column(
        //       crossAxisAlignment: CrossAxisAlignment.start,
        //       children: [
        //         Text(
        //           "Selected Date: ${controller.formatHeaderDate()}",
        //           style: AppTextStyle.mediumNormalText.copyWith(
        //             color: Colors.white,
        //             fontWeight: FontWeight.bold,
        //           ),
        //         ),
        //         5.height,
        //         GetBuilder<CalendarController>(
        //             id: calendarController.calendarWidgetKey,
        //             builder: (controller) {
        //               return Text(
        //                 "Status: ${controller.getShiftStatus(controller.selectedDate).toUpperCase()}",
        //                 style: AppTextStyle.mediumNormalText.copyWith(
        //                   color: _getStatusColor(controller
        //                       .getShiftStatus(controller.selectedDate)),
        //                   fontWeight: FontWeight.bold,
        //                 ),
        //               );
        //             }),
        //         20.height,
        //       ],
        //     );
        //   },
        // ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: GetBuilder<CalendarController>(
              id: calendarController.calendarWidgetKey,
              builder: (controller) {
                String formatTimeString(String? timeString) {
                  if (timeString == null || timeString == "null") return "N/A";
                  try {
                    DateTime dateTime = DateTime.parse(timeString);
                    return DateFormat('hh:mm a').format(dateTime);
                  } catch (e) {
                    print("Error formatting time: $e");
                    return "N/A";
                  }
                }
                final attendance = controller.selectedDateAttendance;
                print("Attendance in widget: $attendance");

                return Row(
                  children: [
                    CustomTimeTrackerWidget(
                      title: AppStrings.lnTimeText,
                      time: formatTimeString(attendance?.inTime.toString()),
                    ),
                    10.width,
                    CustomTimeTrackerWidget(
                      title: AppStrings.outTimeText,
                      time: formatTimeString(attendance?.outTime.toString()),
                    ),
                    10.width,
                    CustomTimeTrackerWidget(
                      title: AppStrings.totalBreakTimeText,
                      time: attendance?.totalBreak ?? "N/A",
                    ),
                    10.width,
                    CustomTimeTrackerWidget(
                      title: AppStrings.totalTimeText,
                      time: attendance?.totalHours ?? "N/A",
                    ),
                  ],
                );
              }),
        ),
        20.height,
        Row(children: [
          PrimaryElevatedButton(
            label: AppStrings.inOfficeText,
            buttonColor: AppColors.parentBgColor,
            onPressed: () {},
          ),
          20.width,
          GetBuilder<DashboardController>(
  id: DashboardController.punchInKey,
  builder: (controller) {
    // Check if there's already an in-time recorded for the selected date
    bool hasInTime = calendarController.selectedDateAttendance?.inTime != null;

    // Check if there's an out-time recorded for the selected date
    bool hasOutTime = calendarController.selectedDateAttendance?.outTime != null;
    
    // Auto punch-in if in-time exists but controller state doesn't reflect it
    if (hasInTime && !controller.isPunchIn && !hasOutTime) {
      controller.punchIn();
    }
    
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          // Show Punch In button only when neither in-time nor out-time exists
          // OR when both in-time and out-time exist (for a new session)
          if (!hasInTime || (hasInTime && hasOutTime))
            PrimaryElevatedButton(
              buttonColor: const Color(0xff767676),
              label: AppStrings.inOfficeText,
              onPressed: () async {
                await controller
                    .puntchInOut("in_time", "punch_in")
                    .then((success) {
                  if (success) {
                    controller.punchIn();
                  }
                });
              },
            ),
          
          // Show Break/Resume button only when punched in and not punched out
          if (controller.isPunchIn && !hasOutTime)
            PrimaryElevatedButton(
              buttonColor: const Color(0xff767676),
              label: controller.isOnBreak ? "Resume" : "Break",
              onPressed: () async {
                if (controller.isOnBreak) {
                  await controller
                      .puntchInOut("resume_time", "resume")
                      .then((success) {
                    if (success) {
                      controller.toggleBreak();
                    }
                  });
                } else {
                  await controller
                      .puntchInOut("break_time", "break")
                      .then((success) {
                    if (success) {
                      controller.toggleBreak();
                    }
                  });
                }
              },
            ),
            
          // Add spacing between buttons when both Break/Resume and Punch Out are shown
          if (controller.isPunchIn && !hasOutTime) 20.width,
          
          // Show Punch Out button only when punched in and not punched out
          if (controller.isPunchIn && !hasOutTime)
            PrimaryElevatedButton(
              label: ButtonStrings.punchOutText,
              onPressed: () {
                dashboardController.punchOut();
                dashboardController.puntchInOut(
                    "out_time", "punch_out");
              },
              buttonColor: const Color(0xff767676),
            ),
        ],
      ),
    );
  },
)
        ]),
      ],
    );
  }
}
