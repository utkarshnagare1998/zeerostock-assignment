import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:office_book_app/utils/constants/app_strings.dart';
import 'package:office_book_app/utils/date_conversion.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/bottomSheet/common_bottom_sheet.dart';
import '../controller/calendar_controller.dart';
import '../controller/dashboard_controller.dart';
import '../model/history_log_model.dart';
import 'attendance_regulization_bottomsheet_widget.dart';
import 'custom_in_out_row_history_widget.dart';
import 'custom_time_tracker_widget.dart';

class CustomAttendanceLogWidget extends StatelessWidget {
  final String date;
  final String inTime;
  final String outTime;
  final String totalTime;
  final List<HistoryLogModel> historyLogs;

  const CustomAttendanceLogWidget(
      {super.key,
      required this.date,
      required this.inTime,
      required this.outTime,
      required this.totalTime,
      required this.historyLogs});

  @override
  Widget build(BuildContext context) {
    final DashboardController dashboardController =
        Get.find<DashboardController>();
    final CalendarController calendarController =
        Get.find<CalendarController>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            InkWell(
                onTap: dashboardController.toggleAttendanceView,
                child: SvgPicture.asset(AppImages.coreArrowLeft)),
            10.width,
            Text(
              AppStrings.attendanceLogText,
              style: AppTextStyle.mediumNormalText.copyWith(
                  color: AppColors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.bold),
            ),
            const Spacer(),
            InkWell(
              onTap: () {
                CommonBottomSheet.show(
                  body: AttendanceRegularizationBottomSheet(),
                  constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width,
                      maxHeight: MediaQuery.of(context).size.height),
                );
              },
              child: Text(
                AppStrings.regularizeText,
                style: AppTextStyle.mediumNormalText.copyWith(
                    color: AppColors.parentBgColor,
                    fontSize: 15,
                    fontWeight: FontWeight.bold),
              ),
            ),
          ],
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
          date,
          style: AppTextStyle.mediumNormalText.copyWith(
              color: AppColors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold),
        ),
        10.height,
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
                      title: AppStrings.totalTimeText,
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
        40.height,
        Text(
          AppStrings.historyText,
          style: AppTextStyle.mediumNormalText.copyWith(
              color: AppColors.white,
              fontSize: 15,
              fontWeight: FontWeight.bold),
        ),
        const Row(
          children: [
            Expanded(
                child: Divider(
              color: AppColors.textGreyColor,
            ))
          ],
        ),
        10.height,
        10.height,
        historyLogs.where((log) => log.status != "absent").toList().isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    30.height,
                    const Icon(
                      Icons.history_outlined,
                      size: 40,
                      color: AppColors.textGreyColor,
                    ),
                    10.height,
                    Text(
                      "No history log data",
                      style: AppTextStyle.mediumNormalText.copyWith(
                        color: AppColors.textGreyColor,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              )
            : Column(
                children: historyLogs
                    .where((log) => log.status != "absent")
                    .map((log) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: CustomInOutRowHistoryWidget(
                            buttonColor: log.buttonColor,
                            buttonText: log.buttonText,
                            location: log.location,
                            onTap: log.onTap,
                            title:
                                DateTimeConversion().formatTimestamp(log.time),
                          ),
                        ))
                    .toList(),
              ),
      ],
    );
  }
}
