import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:office_book_app/features/bottom_nav_bar/bottom_nav_bar_controller.dart';
import 'package:office_book_app/features/profile/controller/profile_controller.dart';
import 'package:office_book_app/utils/date_conversion.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/constants/app_strings.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/bottomSheet/common_bottom_sheet.dart';
import '../../../utils/widgets/data_not_found/data_not_found_button_widget.dart';
import '../controller/attendance_regularization_controller.dart';
import '../controller/calendar_controller.dart';
import '../controller/dashboard_controller.dart';
import '../model/history_log_model.dart';
import 'attendance_regulization_bottomsheet_widget.dart';
import '../../comp_off/widget/comp_off_apply_sheet.dart';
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
    final ProfileController profileController = Get.put(ProfileController());
    final BottomNavBarController bottomNavController =
        Get.find<BottomNavBarController>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            GestureDetector(
                onTap: dashboardController.toggleAttendanceView,
                child: SvgPicture.asset(AppImages.coreArrowLeft)),
            10.width,
            InkWell(
              onTap: () => dashboardController.toggleAttendanceView(),
              child: Text(
                AppStrings.attendanceLogText,
                style: AppTextStyle.mediumNormalText.copyWith(
                    color: AppColors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.bold),
              ),
            ),
            const Spacer(),
            Builder(
              builder: (context) {
                final attendance = calendarController.selectedDateAttendance;

                final now = DateTime.now();
                final today = DateTime(now.year, now.month, now.day);

                final selected = calendarController.selectedDate;
              final selectedDate = DateTime(selected.year, selected.month, selected.day);

                final isPastDate = selectedDate.isBefore(today);
                final status = attendance?.status?.toUpperCase() ?? '';

                // Determine if the day is marked Late for the selected date
                final attendanceData = calendarController.getAttendanceForDate(
                  DateTime.parse(calendarController.selectedDate.toString()),
                );
                final isLate = attendanceData?.isLate ?? false;

                // Show Regularise when:
                // - we have attendance
                // - date is in the past
                // - status is not PENDING
                // - status is not RR
                // - if status is P (Present), allow only when it's a Late Mark
             final showRegularize = attendance != null &&
                    status != 'RR' &&
                    status != "PENDING" &&
                    // status != 'P' &&
                    (isPastDate);

                return showRegularize
                    ? InkWell(
                        onTap: () async {
                          final AttendanceRegularizationController
                              regularizationController =
                              Get.find<AttendanceRegularizationController>();

                          TimeOfDay? parseInTime(String value) {
                            final String time = value.trim();
                            if (time.isEmpty ||
                                time == '--' ||
                                time.toUpperCase() == 'N/A') {
                              return null;
                            }
                            try {
                              final parts = time.split(' ');
                              final timePart = parts[0];
                              final ampm = parts.length > 1
                                  ? parts[1].toUpperCase()
                                  : '';
                              final hm = timePart.split(':');
                              int hour = int.parse(hm[0]);
                              final int minute = int.parse(hm[1]);
                              if (ampm == 'PM' && hour < 12) hour += 12;
                              if (ampm == 'AM' && hour == 12) hour = 0;
                              return TimeOfDay(hour: hour, minute: minute);
                            } catch (_) {
                              return null;
                            }
                          }

                          regularizationController.startTime =
                              parseInTime(inTime);
                          regularizationController.endTime =
                              regularizationController.endTime;
                          regularizationController.update(
                              [regularizationController.timePickerWidgetKey]);

                          CommonBottomSheet.show(
                            body: AttendanceRegularizationBottomSheet(),
                            constraints: BoxConstraints(
                              maxWidth: MediaQuery.of(context).size.width,
                              maxHeight: MediaQuery.of(context).size.height,
                            ),
                          ).whenComplete(() {
                            Get.find<AttendanceRegularizationController>()
                                .resetForm();
                          });
                          await profileController.getAllProfileUserData();
                        },
                        child: Text(
                          AppStrings.regularizeText,
                          style: AppTextStyle.mediumNormalText.copyWith(
                            color: AppColors.parentBgColor,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      )
                    : const SizedBox.shrink();
              },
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
        Row(
          children: [
            Expanded(
              child: Text(
                DateTimeConversion.formatDateDynamic(date),
                style: AppTextStyle.mediumNormalText.copyWith(
                    color: AppColors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold),
              ),
            ),
            8.width,
        GetBuilder<CalendarController>(
  id: calendarController.calendarWidgetKey,
  builder: (_) {
    final String rawStatus =
        calendarController.getShiftStatus(calendarController.selectedDate);

    final attendanceData = calendarController.getAttendanceForDate(
      DateTime.parse(calendarController.selectedDate.toString()),
    );
    final isLate = attendanceData?.isLate ?? false;

    String displayStatus = calendarController.getReadableStatus(rawStatus);
    if (isLate && (rawStatus.toUpperCase() == 'P' || rawStatus.toUpperCase() == 'RR')) {
      displayStatus = 'Late Mark';
    }
    final status = calendarController.getShiftStatus(calendarController.selectedDate);
        Color statusColor = calendarController.getColorForStatus(status, isLate: isLate);


                return Flexible(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Padding(
                      padding: const EdgeInsets.only(right: 4),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.of(context).size.width * 0.6,
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            // color: AppColors.parentBgColor.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                                color: statusColor,
                                width: 0.7),
                          ),
                          child: Text(
                            displayStatus,
                            textAlign: TextAlign.right,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            softWrap: true,
                            style: AppTextStyle.mediumNormalText.copyWith(
                              color: statusColor,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
        10.height,
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: GetBuilder<CalendarController>(
              id: calendarController.calendarWidgetKey,
              builder: (controller) {
                // Get the attendance data for selected date
                final attendance = controller.selectedDateAttendance;

                String _formatToHoursMinutes(String time) {
                  try {
                    final t = time.trim();
                    if (t.isEmpty || t == 'N/A' || t == '--') return '--';
                    // Handle formats like "HH:MM:SS" or "HH:MM:SS AM/PM"
                    final parts = t.split(' ');
                    final timePart = parts[0];
                    final hm = timePart.split(':');
                    if (hm.length >= 2) {
                      final hour = hm[0];
                      final minute = hm[1];
                      return parts.length > 1 ? '$hour:$minute ${parts[1]}' : '$hour:$minute';
                    }
                    return t;
                  } catch (_) {
                    return time;
                  }
                }

                String _formatDurationToHoursMinutes(String? value) {
                  if (value == null || value.isEmpty || value == 'N/A') return '--';
                  try {
                    final parts = value.split(':');
                    if (parts.length >= 2) {
                      return '${parts[0]}:${parts[1]} Hrs';
                    }
                    return '$value Hrs';
                  } catch (_) {
                    return '$value Hrs';
                  }
                }

                return Row(
                  children: [
                    CustomTimeTrackerWidget(
                      title: AppStrings.lnTimeText,
                      time: (inTime.isEmpty || inTime == 'N/A') ? '-' : _formatToHoursMinutes(inTime),
                    ),
                    10.width,
                    CustomTimeTrackerWidget(
                      title: AppStrings.outTimeText,
                      time: (outTime.isEmpty || outTime == 'N/A')
                          ? '-'
                          : _formatToHoursMinutes(outTime),
                    ),
                    10.width,
                    CustomTimeTrackerWidget(
                      title: AppStrings.totalBreakTimeText,
                      time: (attendance?.totalBreak == null ||
                              attendance?.totalBreak == '' ||
                              attendance?.totalBreak == 'N/A')
                          ? '-'
                          : _formatDurationToHoursMinutes(attendance?.totalBreak),
                    ),
                    10.width,
                    CustomTimeTrackerWidget(
                      title: AppStrings.totalTimeText,
                      time: (totalTime.isEmpty || totalTime == 'N/A'|| totalTime == '00:00')
                          ? '-'
                          : _formatDurationToHoursMinutes(totalTime),
                    ),
                  ],
                );
              }),
        ),
        40.height,
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              AppStrings.historyText,
              style: AppTextStyle.mediumNormalText.copyWith(
                  color: AppColors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.bold),
            ),
            GetBuilder<CalendarController>(
              builder: (controller) {
                final status = calendarController.getShiftStatus(calendarController.selectedDate);
                if (status != 'CO' && status != "pending") {
                  return InkWell(
                    onTap: () {
                      CommonBottomSheet.show(
                        body: CompOffApplySheet(
                            selectedDate: calendarController.selectedDate),
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.of(context).size.width,
                          maxHeight: MediaQuery.of(context).size.height,
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: AppColors.textGreyColor,
                          width: 0.3,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Compensatory',
                        style: AppTextStyle.mediumNormalText.copyWith(
                          color: AppColors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  );
                } else {
                  return const SizedBox.shrink();
                }
              },
            ),
          ],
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
        historyLogs.isEmpty
            ? const DataNotFoundButtonWidget(buttonActive: false)
            : Column(
                children: historyLogs.map((log) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: CustomInOutRowHistoryWidget(
                      buttonColor: log.buttonColor,
                      buttonText: log.buttonText,
                      location: log.location,
                      onTap: log.onTap,
                      title: _formatLogTimeToHoursMinutes(log.time),
                    ),
                  );
                }).toList(),
              ),
      ],
    );
  }
}

String _formatLogTimeToHoursMinutes(String time) {
  try {
    final t = time.trim();
    if (t.isEmpty || t == 'N/A' || t == '--') return '--';
    final parts = t.split(' ');
    final timePart = parts[0];
    final hm = timePart.split(':');
    if (hm.length >= 2) {
      final hour = hm[0];
      final minute = hm[1];
      return parts.length > 1 ? '$hour:$minute ${parts[1]}' : '$hour:$minute';
    }
    return t;
  } catch (_) {
    return time;
  }
}
