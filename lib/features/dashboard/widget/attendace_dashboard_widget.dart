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
                // Format the time from API response
                String formatTimeString(String? timeString) {
                  if (timeString == null || timeString == "null") return "N/A";
                  try {
                    // Parse the ISO time string
                    DateTime dateTime = DateTime.parse(timeString);
                    // Format to 12-hour time
                    return DateFormat('hh:mm a').format(dateTime);
                  } catch (e) {
                    print("Error formatting time: $e");
                    return "N/A";
                  }
                }

                // Get the attendance data for selected date
                final attendance = controller.selectedDateAttendance;
                print("Attendance in widget: $attendance");

                return Row(
                  children: [
                    CustomTimeTrackerWidget(
                      title: AppStrings.lnTimeText,
                      time: formatTimeString(attendance?.inTime),
                    ),
                    10.width,
                    CustomTimeTrackerWidget(
                      title: AppStrings.outTimeText,
                      time: formatTimeString(attendance?.outTime),
                    ),
                    10.width,
                    CustomTimeTrackerWidget(
                      title: AppStrings.totalBreakTimeText,
                      time: attendance?.totalHours ?? "N/A",
                    ),
                    10.width,
                    CustomTimeTrackerWidget(
                      title: AppStrings.totalTimeText,
                      time: attendance?.totalBreak ?? "N/A",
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
              return Row(
                children: [
                  PrimaryElevatedButton(
                    buttonColor: const Color(0xff767676),
                    label: controller.isPunchIn
                        ? (controller.isOnBreak ? "Resume" : "Break")
                        : AppStrings.inOfficeText,
                    onPressed: () async {
                      if (controller.isPunchIn) {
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
                      } else {
                        await controller
                            .puntchInOut("in_time", "punch_in")
                            .then((success) {
                          if (success) {
                            controller.punchIn();
                          }
                        });
                      }
                    },
                  ),
                  20.width,
                  // Only show the Punch Out button when user has punched in
                  // (either in Break mode or actively working)
                  if (controller.isPunchIn)
                    PrimaryElevatedButton(
                      label: ButtonStrings.punchOutText,
                      onPressed: () {
                        dashboardController.punchOut();
                        dashboardController.puntchInOut(
                            "out_time", "punch_out");
                      },
                      // iconPath: AppImages.coreArrowRight,
                      // showIcon: true,
                      buttonColor: const Color(0xff767676),
                    ),
                ],
              );
            },
          )
        ]),
      ],
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case "present":
        return AppColors.parentBgColor;
      case "absent":
        return AppColors.redColorDark.withOpacity(0.5);
      case "leave":
        return Colors.yellow;
      default:
        return Colors.white;
    }
  }
}
