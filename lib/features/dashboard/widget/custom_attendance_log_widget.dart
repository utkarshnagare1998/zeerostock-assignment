import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import '../../configuration/controller/configuration_controller.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import '../../bottom_nav_bar/bottom_nav_bar_controller.dart';
import '../../profile/controller/profile_controller.dart';
import '../../../utils/date_conversion.dart';
import '../../../utils/extension/sized_box_extension.dart';
import '../../../utils/networks/toast_services/toast_services.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/constants/app_strings.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/navigation/app_routes.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/bottomSheet/common_bottom_sheet.dart';
import '../../../utils/widgets/data_not_found/data_not_found_button_widget.dart';
import '../controller/attendance_regularization_controller.dart';
import '../controller/calendar_controller.dart';
import '../controller/dashboard_controller.dart';
import '../controller/shift_controller.dart';
import '../model/history_log_model.dart';
import 'attendance_regulization_bottomsheet_widget.dart';
import '../../comp_off/widget/comp_off_apply_sheet.dart';
import 'custom_in_out_row_history_widget.dart';
import 'custom_time_tracker_widget.dart';
import '../../holiday_calendar/controller/holiday_calendar_controller.dart';
import '../controller/break_adjustment_controller.dart';
import 'productive_hours_card_widget.dart';

class ColorPair {
  final Color left;
  final Color right;
  const ColorPair(this.left, this.right);
}

class _StatusHalf {
  final String label;
  final Color color;
  const _StatusHalf(this.label, this.color);
}

class CustomAttendanceLogWidget extends StatelessWidget {
  final String date;
  final String inTime;
  final String outTime;
  final String totalTime;
  final List<HistoryLogModel> historyLogs;

  const CustomAttendanceLogWidget({
    super.key,
    required this.date,
    required this.inTime,
    required this.outTime,
    required this.totalTime,
    required this.historyLogs,
  });

  @override
  Widget build(BuildContext context) {
    final DashboardController dashboardController =
        Get.find<DashboardController>();
    final CalendarController calendarController =
        Get.find<CalendarController>();
    final ProfileController profileController = Get.put(ProfileController());
    final BottomNavBarController bottomNavController =
        Get.find<BottomNavBarController>();
    final ShiftController shiftController = Get.put(ShiftController());
    final breakAdjustmentController = Get.find<BreakAdjustmentController>();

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
            GetBuilder<CalendarController>(
              builder: (calendarController) {
                final attendance = calendarController.selectedDateAttendance;
    final regularizetion = calendarController.regularizetionConfigration;
                final status = attendance?.status?.toUpperCase() ?? '';

   final isRegularizationEnabled = (regularizetion?.configuration != null &&    regularizetion?.configuration?.regularizationRequestEnabled == true);

                final isPresent = (status == 'P' || status == 'RR');
                final hasInvalidAttendancePermission =
                    bottomNavController.hasPermissionAction('INVP', 'create');

                void onInvalidAttendanceTap() {
                  LocalStorageKeyStrings.appNavKey.currentContext?.push(
                    AppRoutes.invalidAttendanceScreen,
                extra: {
                      'attendance_id': attendance?.id ?? '',
                      'date': date,
                    },
                  );
                }

                Future<void> onRegularizeTap() async {
                  final regularizationController = Get.find<AttendanceRegularizationController>();
                  if (regularizationController.isRegularizeBottomSheetOpen) {
                    return;
                  }

                  if (status == 'COMP_OFF_PENDING' || status == 'CO') {
                    ToastServices.error("Error", "You have already applied comp-off request");
                    return;
                  }

                  TimeOfDay? parseInTime(String value) {
                if (value.isEmpty || value == '--' || value.toUpperCase() == 'N/A') return null;
                    final parts = value.split(' ');
                    int hour = int.parse(parts[0].split(':')[0]);
                    int minute = int.parse(parts[0].split(':')[1]);
                final ampm = parts.length > 1 ? parts[1].toUpperCase() : '';
                    if (ampm == 'PM' && hour < 12) hour += 12;
                    if (ampm == 'AM' && hour == 12) hour = 0;
                    return TimeOfDay(hour: hour, minute: minute);
                  }

              regularizationController.startTime = parseInTime(inTime);
              regularizationController.update([regularizationController.timePickerWidgetKey]);

                  regularizationController.isRegularizeBottomSheetOpen = true;

                  await shiftController.fetchShifts();
                  await profileController.getAllProfileUserData();

                  CommonBottomSheet.show(
                    body: const AttendanceRegularizationBottomSheet(),
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width,
                      maxHeight: MediaQuery.of(context).size.height * 0.8,
                    ),
                  ).whenComplete(() {
                    regularizationController.resetForm();
                  });
                }

                if (attendance == null) return const SizedBox.shrink();

                final isInvalidAttendance = attendance.isInvalidAttendance ?? false;

                if (isInvalidAttendance == false) {
                  if (isRegularizationEnabled &&
                      status != 'REGULARIZE_PENDING' &&
                      status != 'CO' &&
                      status != 'COMP_OFF_PENDING' &&
                      status != 'PL') {
                    return InkWell(
                      onTap: onRegularizeTap,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 4),
                        child: Text(
                          "Regularize",
                          style: AppTextStyle.mediumNormalText.copyWith(
                            color: AppColors.parentBgColor,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                } else {
                  final bool showRegularize = isRegularizationEnabled &&
                      status != 'REGULARIZE_PENDING' &&
                      status != 'CO' &&
                      status != 'COMP_OFF_PENDING' &&
                      status != 'P' &&
                      status != 'PL';

                  if (showRegularize) {
                  return PopupMenuButton<String>(
                    elevation: 1,
                    color: AppColors.bottomBarBackColor,
                    padding: EdgeInsets.zero,
                    onSelected: (value) {
                      if (value == 'invalid') {
                        onInvalidAttendanceTap();
                      } else if (value == 'regularize') {
                        onRegularizeTap();
                      }
                    },
                    icon: const Icon(Icons.more_vert, color: AppColors.white),
                    itemBuilder: (context) => [
                      if (hasInvalidAttendancePermission)
                        PopupMenuItem(
                          value: 'invalid',
                          child: Text(
                            "Invalid Attendance",
                            style: AppTextStyle.largeNormalText.copyWith(
                              fontSize: 14,
                              color: AppColors.white,
                            ),
                          ),
                        ),
                        PopupMenuItem(
                          value: 'regularize',
                          child: Text(
                            "Regularize",
                            style: AppTextStyle.largeNormalText.copyWith(
                              fontSize: 14,
                              color: AppColors.white,
                            ),
                          ),
                        ),
                    ],
                  );
                  } else if (hasInvalidAttendancePermission) {
                    return InkWell(
                      onTap: onInvalidAttendanceTap,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 4),
                        child: Text(
                          "Invalid Attendance",
                          style: AppTextStyle.mediumNormalText.copyWith(
                            color: AppColors.parentBgColor,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                }

              },
            )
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    DateTimeConversion.formatDateDynamic(date),
                    style: AppTextStyle.mediumNormalText.copyWith(
                        color: AppColors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold),
                  ),
                  GetBuilder<CalendarController>(
                    id: calendarController.calendarWidgetKey,
                    builder: (controller) {
                      final attendance = controller.selectedDateAttendance;
                      if (attendance == null) return const SizedBox.shrink();
                      
                      final configController = Get.isRegistered<ConfigurationController>()
                          ? Get.find<ConfigurationController>()
                          : null;
                      final allowRemoteWithGeofence = configController?.hrmsConfigurationData?.config.allowRemoteWithGeofencing ?? false;
                      
                      String? typeString;
                      bool isRemote = false;
                      if (attendance.workPeriods?.isNotEmpty ?? false) {
                        for (var p in attendance.workPeriods!) {
                          if (p.punchInAttendanceType?.toLowerCase() == 'remote' || 
                              p.punchOutAttendanceType?.toLowerCase() == 'remote') {
                            isRemote = true;
                            typeString = p.punchInAttendanceType ?? p.punchOutAttendanceType;
                            break;
                          }
                        }
                      }
                      
                      if (!isRemote) return const SizedBox.shrink();

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          4.height,
                          Row(
                            children: [
                              if (allowRemoteWithGeofence && attendance.remoteLatitude != null) ...[
                                const Icon(Icons.location_on, color: AppColors.textGreyColor, size: 14),
                                4.width,
                                Flexible(
                                  child: GetBuilder<DashboardController>(
                                    builder: (dashCtrl) {
                                      return Text(
                                        dashCtrl.getAddress(attendance.remoteLatitude, attendance.remoteLongitude),
                                        style: AppTextStyle.smallNormalText.copyWith(
                                          color: AppColors.textGreyColor,
                                          fontSize: 12,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      );
                                    }
                                  ),
                                ),
                                8.width,
                              ],
                              Text(
                                typeString ?? "--",
                                style: AppTextStyle.smallNormalText.copyWith(
                                  color: AppColors.parentBgColor,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      );
                    }
                  ),
                ],
              ),
            ),
            8.width,
            GetBuilder<CalendarController>(
              id: calendarController.calendarWidgetKey,
              builder: (_) {
                final String rawStatus = calendarController
                    .getShiftStatus(calendarController.selectedDate);

                final attendanceData = calendarController.getAttendanceForDate(
                  DateTime.parse(calendarController.selectedDate.toString()),
                );
                final isLate = attendanceData?.isLate ?? false;

                String normalizedStatus = rawStatus;

                // Check if status is missing, empty, or invalid - default to "A" (Absent)
                bool hasNoValidStatus = normalizedStatus.isEmpty ||
                    normalizedStatus.trim().isEmpty ||
                    normalizedStatus == "unavailable" ||
                    normalizedStatus.toLowerCase() == "null" ||
                    normalizedStatus == "N/A" ||
                    normalizedStatus == "null" ||
                    normalizedStatus.toLowerCase() == "error" ||
                    normalizedStatus.toLowerCase().contains("error") ||
                    normalizedStatus == "-" ||
                    normalizedStatus == "--" ||
        attendanceData == null;  // If API fails, attendanceData will be null

                if (hasNoValidStatus) {
      normalizedStatus = "A";  // Default to Absent
                }

                // Use normalizedStatus instead of rawStatus here
                String displayStatus =
                    calendarController.getReadableStatus(normalizedStatus);

                if (isLate &&
                    (normalizedStatus.toUpperCase() == 'P' ||
                        normalizedStatus.toUpperCase() == 'RR')) {
                  displayStatus = 'Late Mark';
                }
                if (normalizedStatus.toUpperCase() == 'HR') {
                  displayStatus = 'Half Regularize';
                }
                if (normalizedStatus == 'regularize_pending') {
                  displayStatus = 'Regularize Pending';
                }
                if (normalizedStatus == 'comp_off_pending') {
                  displayStatus = 'Comp Off Pending';
                }

                final status = normalizedStatus;
    Color statusColor =
        calendarController.getColorForStatus(status, isLate: isLate);

                return Align(
                  alignment: Alignment.centerRight,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 4),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.of(context).size.width * 0.6,
                      ),
                      child: Builder(builder: (_) {
                        List<_StatusHalf>? parseCombined(String code) {
                          final s = code.trim().toUpperCase();
                          const yellow = Color(0xffFFC107); // Paid Leave
              const green = Color(0xff28A745);  // Regularize
              const red = Color(0xffDC3545);    // Unpaid Leave

                          _StatusHalf? mapHalf(String half) {
                            switch (half) {
                              case 'HPL':
                                return const _StatusHalf('Half Paid Leave', yellow);
                              case 'HUL':
                                return const _StatusHalf('Half Unpaid Leave', red);
                              case 'HR':
                                return const _StatusHalf('Half Regularize', green);
                                 case 'HCO':
                              return const _StatusHalf('Half Comp Off', Color(0xff7c4dff));
                              case 'HP':                             
                                     return const _StatusHalf('Half Present', green);
                              default:
                                return null;
                            }
                          }

                          String? first;
                          String? second;
                          if (s.startsWith('HPL') || s.startsWith('HUL')) {
                       first = s.substring(0, 3);
                       second = s.substring(3);
                     } else if (s.startsWith('HCO')) {        
                       first = 'HCO';
                       second = s.substring(3);
                     } else if (s.startsWith('HR')) {
                       first = 'HR';
                       second = s.substring(2);
                     } else if (s.startsWith('HP')) {
                       first = 'HP';
                       second = s.substring(2);
                     }
                          if (first == null || second == null) return null;
                          final left = mapHalf(first);
                          final right = mapHalf(second);
                          if (left == null || right == null) return null;
                          return [left, right];
                        }

                        final half = parseCombined(status);
                        if (half == null) {
                          return Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: statusColor, width: 0.7),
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
                          );
                        }

                        return Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: Colors.transparent,
                              width: 0,
                            ),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                decoration: BoxDecoration(
                                  color: Colors.transparent,
                      border: Border.all(color: half[0].color, width: 0.7),
                                  borderRadius: const BorderRadius.only(
                                    topLeft: Radius.circular(16),
                                    bottomLeft: Radius.circular(16),
                                  ),
                                ),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 6),
                                child: Text(
                                  half[0].label,
                                  style: AppTextStyle.mediumNormalText.copyWith(
                                    color: half[0].color,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              Container(
                                decoration: BoxDecoration(
                                  color: Colors.transparent,
                      border: Border.all(color: half[1].color, width: 0.7),
                                  borderRadius: const BorderRadius.only(
                                    topRight: Radius.circular(16),
                                    bottomRight: Radius.circular(16),
                                  ),
                                ),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 6),
                                child: Text(
                                  half[1].label,
                                  style: AppTextStyle.mediumNormalText.copyWith(
                                    color: half[1].color,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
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
                final attendance = controller.selectedDateAttendance;

                String formatToHoursMinutes(String time) {
                  try {
                    final t = time.trim();
                    if (t.isEmpty || t == 'N/A' || t == '--') return '--';
                    final parts = t.split(' ');
                    final timePart = parts[0];
                    final hm = timePart.split(':');
                    if (hm.length >= 2) {
                      final hour = hm[0];
                      final minute = hm[1];
                      return parts.length > 1
                          ? '$hour:$minute ${parts[1]}'
                          : '$hour:$minute';
                    }
                    return t;
                  } catch (_) {
                    return time;
                  }
                }

                String formatDurationToHoursMinutes(String? value) {
                  if (value == null || value.isEmpty || value == 'N/A')
                    return '--';
                  try {
                    final parts = value.split(':');
                    final isZeroTime = parts.every((p) => int.tryParse(p) == 0);
                    if (isZeroTime) return '-';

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
                      time: (inTime.isEmpty || inTime == 'N/A')
                          ? '-'
                          : formatToHoursMinutes(inTime),
                    ),
                    10.width,
                    CustomTimeTrackerWidget(
                      title: AppStrings.outTimeText,
                      time: (outTime.isEmpty || outTime == 'N/A')
                          ? '-'
                          : formatToHoursMinutes(outTime),
                    ),
                    10.width,
                    CustomTimeTrackerWidget(
                      title: AppStrings.totalBreakTimeText,
                      time: (attendance?.totalBreak == null ||
                              attendance?.totalBreak == '' ||
                              attendance?.totalBreak == 'N/A')
                          ? '-'
                          : formatDurationToHoursMinutes(attendance?.totalBreak),
                    ),
                    10.width,
                    CustomTimeTrackerWidget(
                      title: AppStrings.totalTimeText,
                      time: (totalTime.isEmpty ||
                              totalTime == 'N/A' ||
                              totalTime == '00:00')
                          ? '-'
                          : formatDurationToHoursMinutes(totalTime),
                    ),
                  ],
                );
              }),
        ),
        GetBuilder<CalendarController>(
          id: calendarController.calendarWidgetKey,
          builder: (controller) {
            final attendance = controller.selectedDateAttendance;

            final userHrmsConfiguration = profileController
                .profileUserDataResponse?.user?.userHrmsConfiguration;

            final userMapping = (profileController.profileUserDataResponse?.user?.userMappings != null && 
                                profileController.profileUserDataResponse!.user!.userMappings!.isNotEmpty) 
                                ? profileController.profileUserDataResponse!.user!.userMappings!.first : null;
            
            final bool isOfficeIpAddressBased = (userHrmsConfiguration?.isOfficeIpAddressBased == true ||
                                                userHrmsConfiguration?.isOfficeIpAddressBased == "true" ||
                                                userHrmsConfiguration?.isOfficeIpAddressBased == 1) ||
                                                (userMapping?.isOfficeIpAddressBased == true);

            if (!isOfficeIpAddressBased || controller.isToday(controller.selectedDate) || !dashboardController.hasProductiveHours(attendance)) {
              return const SizedBox.shrink();
            }

            final progress = dashboardController.productiveHoursProgress(attendance);
            final required = dashboardController.productiveHoursRequired(attendance);
            final filledDisplay = dashboardController.productiveHoursFilledDisplay(attendance);
            final percentDisplay = dashboardController.productiveHoursPercentDisplay(attendance);
            final remainingDisplay = dashboardController.productiveHoursRemainingDisplay(attendance);

            return Column(
              children: [
                12.height,
                ProductiveHoursCardWidget(
                  progress: progress,
                  filledDisplay: filledDisplay,
                  requiredHours: required,
                  percentDisplay: percentDisplay,
                  remainingDisplay: remainingDisplay,
                ),
              ],
            );
          },
        ),
        20.height,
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
                final DateTime logDate = DateTime.tryParse(date) ?? controller.selectedDate;
                final status = controller.getShiftStatus(logDate).trim().toUpperCase();

                final attendanceData = controller.getAttendanceForDate(logDate);

                final bool hasUserAction = historyLogs.isNotEmpty ||
                    (attendanceData?.inTime != null) ||
                    (attendanceData?.outTime != null) ||
                    (attendanceData?.breaks != null && attendanceData!.breaks!.isNotEmpty) ||
                    (attendanceData?.workPeriods != null && attendanceData!.workPeriods!.isNotEmpty);

                final isSunday = logDate.weekday == DateTime.sunday;
                final isCompOff = status == 'CO';
                final isCompOffPending = status == 'COMP_OFF_PENDING';

                final isHolidayCurrent = status == 'H' || status == 'HOLIDAY';
                final isWeeklyOffCurrent = status == 'WO' || status == 'WEEKLY_OFF' || status == 'WEEKLY OFF';

                bool isHolidayOriginal = isHolidayCurrent;
                try {
                  if (Get.isRegistered<HolidayController>()) {
                    final HolidayController holidayController = Get.find<HolidayController>();
                    final DateTime dayOnly = DateTime(logDate.year, logDate.month, logDate.day);
                    for (final h in holidayController.allHolidays) {
                      final DateTime? hDate = h.date == null
                          ? null
                          : DateTime(h.date!.year, h.date!.month, h.date!.day);
                      if (hDate != null && hDate.isAtSameMomentAs(dayOnly)) {
                        isHolidayOriginal = true;
                        break;
                      }
                    }
                  }
                } catch (_) {
                }

                bool isWeeklyOffOriginal = isWeeklyOffCurrent;
                if (!isWeeklyOffCurrent && hasUserAction && isSunday) {
                  isWeeklyOffOriginal = true;
                } else if (!isWeeklyOffCurrent && hasUserAction) {
                  final String monthKey = "${logDate.year}-${logDate.month.toString().padLeft(2, '0')}";
                  final monthAttendance = controller.getAttendanceDataForMonth(monthKey);
                  if (monthAttendance != null && monthAttendance.attendances != null) {
                    final weekday = logDate.weekday;
                    int woCountForThisWeekday = 0;
                    int totalCountForThisWeekday = 0;

                     for (var att in monthAttendance.attendances!) {
                      if (att.dateInIsoFormat != null) {
                        try {
                          final attDate = DateTime.parse(att.dateInIsoFormat!);
                          if (attDate.weekday == weekday) {
                            totalCountForThisWeekday++;
                            final attStatus = (att.status ?? '').trim().toUpperCase();
                            if (attStatus == 'WO' || attStatus == 'WEEKLY_OFF' || attStatus == 'WEEKLY OFF') {
                              woCountForThisWeekday++;
                            }
                          }
                        } catch (_) {}
                      }
                    }

                    if (totalCountForThisWeekday >= 2 && woCountForThisWeekday >= (totalCountForThisWeekday * 0.5)) {
                      isWeeklyOffOriginal = true;
                    }
                  }
                }

                bool shouldShowButton = false;

                if (attendanceData?.isWeeklyOff == true && hasUserAction) {
                  shouldShowButton = true;
                } else if (isSunday && hasUserAction) {
                  shouldShowButton = true;
                }
                else if (isWeeklyOffCurrent || (isWeeklyOffOriginal && hasUserAction)) {
                  shouldShowButton = true;
                }
                else if (isHolidayCurrent || (isHolidayOriginal && hasUserAction)) {
                  shouldShowButton = true;
                }

                if (isCompOff || isCompOffPending) {
                  shouldShowButton = false;
                }

                if (shouldShowButton) {
                  return InkWell(
                    onTap: () {
                      if (status == 'REGULARIZE_PENDING') {
                        ToastServices.error("Error","You have already applied regularization request");

                        return;
                      }

                      if (status == 'RR') {
            ToastServices.error("Error","You have already applied regularization request");

                        return;
                      }

                      CommonBottomSheet.show(
                        body: CompOffApplySheet(selectedDate: logDate),
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.of(context).size.width,
                          maxHeight: MediaQuery.of(context).size.height,
                        ),
                      );
                    },
                    child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: AppColors.textGreyColor,
                          width: 0.3,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Compensatory Off',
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
        historyLogs.isEmpty
            ? const DataNotFoundButtonWidget(buttonActive: false)
            : Column(
                children: historyLogs.asMap().entries.map((entry) {
                  final index = entry.key;
                  final log = entry.value;
                  final isBreakLog = log.status.toLowerCase() == 'break';
                  bool hasResumeAfter = false;
                  final remainsLogs = historyLogs.sublist(index + 1);
                  for (final nextLog in remainsLogs) {
                    final nextStatus = nextLog.status.toLowerCase();
                    if (nextStatus == 'resume') {
                      hasResumeAfter = true;
                      break;
                    } else if (nextStatus == 'break') {
                      break;
                    }
                  }

                  return CustomInOutRowHistoryWidget(
                    buttonColor: log.buttonColor,
                    buttonText: log.buttonText,
                    location: log.location,
                    onTap: log.onTap,
                    title: _formatLogTimeToHoursMinutes(log.time),
                    showAdjustmentIcon: isBreakLog && hasResumeAfter && bottomNavController.hasPermissionAction('BA', 'create')&&
                        !calendarController.isToday(calendarController.selectedDate),
                    onAdjustmentTap: () {
                      final istBreakTime = log.rawTime != null
                          ? TimeOfDay.fromDateTime(
                              DateTimeConversion.convertUTCToIST(log.rawTime!))
                          : TimeOfDay.now();

                      TimeOfDay? istResumedTime;

                      DateTime? nextResumeDateTime;
                      for (int i = index + 1; i < historyLogs.length; i++) {
                        if (historyLogs[i].status.toLowerCase() == 'resume') {
                          nextResumeDateTime = historyLogs[i].rawTime;
                          break;
                        }
                      }

                      if (nextResumeDateTime != null) {
                        istResumedTime = TimeOfDay.fromDateTime(
                            DateTimeConversion.convertUTCToIST(
                                nextResumeDateTime));
                      }

                      TimeOfDay? dayStart;
                      TimeOfDay? dayEnd;
                      if (historyLogs.isNotEmpty) {
                        final first = historyLogs.firstWhere((e) => e.rawTime != null, orElse: () => historyLogs.first);
                        final last = historyLogs.lastWhere((e) => e.rawTime != null, orElse: () => historyLogs.last);
                        if (first.rawTime != null) {
                          dayStart = TimeOfDay.fromDateTime(DateTimeConversion.convertUTCToIST(first.rawTime!));
                        }
                        if (last.rawTime != null) {
                          dayEnd = TimeOfDay.fromDateTime(DateTimeConversion.convertUTCToIST(last.rawTime!));
                        }
                      }

                      breakAdjustmentController.initializeTime(
                        date: calendarController.selectedDate,
                        attId: log.attendanceId,
                        initialBreakTime: istBreakTime,
                        initialResumeTime: istResumedTime,
                        dayStart: dayStart,
                        dayEnd: dayEnd,
                      );

                      LocalStorageKeyStrings.appNavKey.currentContext?.push(AppRoutes.breakAdjustmentScreen);
                    },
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
