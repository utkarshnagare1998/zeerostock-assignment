import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../utils/extension/sized_box_extension.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_strings.dart';
import '../../../utils/constants/button_strings.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/date_conversion.dart';
import '../../../utils/navigation/app_routes.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/buttons/primary_elevated_button.dart';
import '../../profile/controller/profile_controller.dart';
import '../controller/dashboard_controller.dart';
import '../controller/calendar_controller.dart';
import '../controller/shift_controller.dart';
import '../model/shift_response_model.dart';
import '../../../features/bottom_nav_bar/bottom_nav_bar_controller.dart';
import '../model/attendance_response_model.dart';
import 'custom_time_tracker_widget.dart';
import 'dark_theme_week_calendar_widget.dart';
import 'productive_hours_card_widget.dart';

class _StatusHalf {
  final String label;
  final Color color;
  const _StatusHalf(this.label, this.color);
}

class AttendaceDashboardWidget extends StatelessWidget {
  const AttendaceDashboardWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final DashboardController dashboardController =
        Get.find<DashboardController>();
    final ShiftController shiftController = Get.find<ShiftController>();

    final CalendarController calendarController =
        Get.find<CalendarController>();
    final BottomNavBarController bottomNavController =
        Get.find<BottomNavBarController>();

    final ProfileController profileController = Get.find<ProfileController>();
    // Ensure attendance data is loaded
    calendarController.getAttendanceData();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (shiftController.availableShifts.isEmpty &&
          !(shiftController.isShiftsLoading)) {
        shiftController.fetchShifts();
      }
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              AppStrings.attendanceText,
              style: AppTextStyle.mediumNormalText.copyWith(
                  color: AppColors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.bold),
            ),
            Builder(
              builder: (context) {
                final bool markAttendancePermission =
                    bottomNavController.hasPermissionAction('HMA', 'all') ||
                        bottomNavController.hasPermissionAction('HMA', 'my_hierarchy') ||
                        bottomNavController.hasPermissionAction('HMA', 'my_team');

                if (!markAttendancePermission) return const SizedBox.shrink();

                return TextButton(
                  onPressed: () {

                    LocalStorageKeyStrings.appNavKey.currentContext!.push(AppRoutes.markAttendanceScreen);
                  },
                  child: Text(
                    "Mark Attendance",
                    style: AppTextStyle.mediumNormalText.copyWith(
                      color: AppColors.parentBgColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                );
              }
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
        if (GetStorage().read(LocalStorageKeyStrings.tripsId) != null)
          InkWell(
            onTap: () {
              bottomNavController
                  .navigateToTabByRoute(AppRoutes.tripMainScreen);
            },
            child: Container(
              margin: const EdgeInsets.only(bottom: 15),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFFFF9800),
                    Color(0xFFF44336),
                  ],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF4CAF50).withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  // Animated pulsing dot
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.white.withValues(alpha: 0.8),
                          blurRadius: 4,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                  ),
                  12.width,
                  // Trip icon
                  const Icon(
                    Icons.flight_takeoff,
                    color: Colors.white,
                    size: 20,
                  ),
                  10.width,
                  // Trip status text
                  Expanded(
                    child: Text(
                      "Trip is Active",
                      style: AppTextStyle.mediumNormalText.copyWith(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  // Status indicator
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      "ONGOING",
                      style: AppTextStyle.mediumNormalText.copyWith(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        DarkThemeWeekCalendarWidget(),
        15.height,
      GetBuilder<ShiftController>(
  id: ShiftController.shiftDropdownKey,
  builder: (_) {
    if (_.availableShifts.isEmpty) return const SizedBox.shrink();

    final String? storedShiftId =
        GetStorage().read(LocalStorageKeyStrings.shiftId)?.toString();
    final String? storedShiftName =
        GetStorage().read(LocalStorageKeyStrings.shiftName)?.toString();

    Shift? selectedShift;
    if (storedShiftId != null && storedShiftId.isNotEmpty) {
      selectedShift = _.availableShifts.firstWhereOrNull(
        (s) => (s.id?.toString() ?? '') == storedShiftId,
      );
    }
    if (selectedShift == null && _.availableShifts.length == 1) {
      selectedShift = _.availableShifts.first;
    }
    final String displayName =
        selectedShift?.shiftType ?? storedShiftName ?? '-';
    final inTimeRaw = selectedShift?.inTime ?? '-';
    final outTimeRaw = selectedShift?.outTime ?? '-';

    final String displayIn = _.formatToHoursMinutess(
        DateTimeConversion.formatTimeStringWithIST(inTimeRaw));
    final String displayOut = _.formatToHoursMinutess(
        DateTimeConversion.formatTimeStringWithIST(outTimeRaw));

    bool isEmptyDisplay(String? value) =>
        value == null ||
        value.trim().isEmpty ||
        value == '-' ||
        value == '--';

            return (isEmptyDisplay(displayName) &&
                    isEmptyDisplay(displayIn) &&
                    isEmptyDisplay(displayOut))
                ? const SizedBox.shrink()
                : Container(
                    decoration: BoxDecoration(
                      color: AppColors.bottomBarBackColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          Text(
                            '${AppStrings.shiftText}: ',
                            style: AppTextStyle.mediumNormalText.copyWith(
                              color: AppColors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Expanded(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  displayName.capitalizeEachWord(),
                                  style: AppTextStyle.mediumNormalText.copyWith(
                                    color: AppColors.white,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                                Row(
                                  children: [
                                    Text(
                                      displayIn,
                              style: AppTextStyle.mediumNormalText.copyWith(
                                        color: AppColors.white,
                                        fontSize: 13,
                                      ),
                                    ),
                                    4.width,
                                    Text(
                                      '-',
                              style: AppTextStyle.mediumNormalText.copyWith(
                                        color: AppColors.white,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    4.width,
                                    Text(
                                      displayOut,
                              style: AppTextStyle.mediumNormalText.copyWith(
                                        color: AppColors.white,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                )
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
          },
        ),

        15.height,
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: GetBuilder<CalendarController>(
              id: calendarController.calendarWidgetKey,
              builder: (controller) {
                final attendance = controller.selectedDateAttendance;

                final inTime = dashboardController.getEffectiveInTime(attendance);
                final outTime = dashboardController.getEffectiveOutTime(attendance);

                String _formatToHoursMinutes(String time) {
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

                String _formatDurationToHoursMinutes(String? value) {
  if (value == null || value.isEmpty || value == 'N/A') return '--';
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
                      time: inTime == null
                          ? "-"
                          : _formatToHoursMinutes(DateTimeConversion.formatIsoTime(inTime.toString())),
                    ),
                    10.width,
                    CustomTimeTrackerWidget(
                      title: AppStrings.outTimeText,
                      time: outTime == null
                          ? "-"
                          : _formatToHoursMinutes(DateTimeConversion.formatIsoTime(outTime.toString())),
                    ),
                    10.width,
                    CustomTimeTrackerWidget(
                      title: AppStrings.totalBreakTimeText,
                      time: attendance?.totalBreak!= null
                          ? _formatDurationToHoursMinutes(attendance?.totalBreak)
                          : "-",
                    ),
                    10.width,
                    CustomTimeTrackerWidget(
                      title: AppStrings.totalTimeText,
                      time: attendance?.totalHours != null
                          ? _formatDurationToHoursMinutes(attendance?.totalHours)
                          : "-",
                    ),
                  ],
                );
              }),
        ),
         12.height,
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

            if (!isOfficeIpAddressBased || !controller.isToday(controller.selectedDate) || !dashboardController.hasProductiveHours(attendance)) {
              return const SizedBox.shrink();
            }

            final progress = dashboardController.productiveHoursProgress(attendance);
            final required = dashboardController.productiveHoursRequired(attendance);
            final filledDisplay = dashboardController.productiveHoursFilledDisplay(attendance);
            final percentDisplay = dashboardController.productiveHoursPercentDisplay(attendance);
            final remainingDisplay = dashboardController.productiveHoursRemainingDisplay(attendance);

            return ProductiveHoursCardWidget(
              progress: progress,
              filledDisplay: filledDisplay,
              requiredHours: required,
              percentDisplay: percentDisplay,
              remainingDisplay: remainingDisplay,
            );
          },
        ),
        20.height,
        GetBuilder<CalendarController>(
          id: calendarController.calendarWidgetKey,
          builder: (calendarCtrl) {
            return GetBuilder<DashboardController>(
              id: DashboardController.punchInKey,
              builder: (controller) {
            final attendance = calendarController.selectedDateAttendance;

            if (attendance?.workPeriods != null) {
              controller.workPeriods = attendance?.workPeriods;
            }
            // Check if there's an active session by analyzing work periods
            bool isActiveSession = false;
            bool isOnBreak = false;
            if (attendance != null) {
              // Check if there are any open work periods (not punched out)
              if (attendance.workPeriods != null &&
                  attendance.workPeriods!.isNotEmpty) {
                isActiveSession = attendance.workPeriods!.any((period) =>
                    period.punchOutTime == null && (period.isOpen ?? false));
              }
              // Determine if user is on break
              if (attendance.breaks != null && attendance.breaks!.isNotEmpty) {
                final lastBreak = attendance.breaks!.last;
                isOnBreak = lastBreak.resumeTime == null;
              }
              // Sync controller state with actual state from response
              if (isActiveSession != controller.isPunchIn) {
                controller.setPunchInState(isActiveSession);
              }
              if (isOnBreak != controller.isOnBreak) {
                controller.setBreakState(isOnBreak);
              }
            }
            String rawStatus = calendarController.getShiftStatus(
              calendarController.selectedDate,
            );

            if (rawStatus.isEmpty || 
    rawStatus.trim().isEmpty || 
    rawStatus == "unavailable" || 
    rawStatus.toLowerCase() == "null" ||
    rawStatus == "N/A") {
  rawStatus = "A";
}
            final bool isLateMark = (attendance?.isLate ?? false) &&
                (rawStatus.toUpperCase() == 'P' || rawStatus.toUpperCase() == 'RR');
            String statusLabel = isLateMark
                ? 'Late Mark'
                : calendarController.getReadableStatus(rawStatus);
            if (rawStatus.toUpperCase() == 'HR') {
              statusLabel = 'Half Regularize';
            }
            if (rawStatus == 'regularize_pending') {
              statusLabel = 'Regularize Pending';
            }
            if (rawStatus == 'comp_off_pending') {
              statusLabel = 'Comp Off Pending';
            }
            final Color statusColor = calendarController.getColorForStatus(
              rawStatus,
              isLate: attendance?.isLate ?? false,
            );

            final userHrmsConfiguration = profileController
                .profileUserDataResponse?.user?.userHrmsConfiguration;

            final machine = userHrmsConfiguration?.isMachinePunch;

            final bool isMachinePunch =
                machine == true || machine == "true" || machine == 1;

            final bool isOvernight = shiftController.availableShifts
                .firstWhereOrNull((s) => s.id == shiftController.selectShift)
                ?.isOvernight ?? false;

            final bool isRemote = (userHrmsConfiguration != null &&
                (userHrmsConfiguration.isRemote == true ||
                    userHrmsConfiguration.isRemote == "true" ||
                    userHrmsConfiguration.isRemote == 1));

            final bool isRemoteTracker = (userHrmsConfiguration != null &&
                (userHrmsConfiguration.isRemoteTracker == true ||
                    userHrmsConfiguration.isRemoteTracker == "true" ||
                    userHrmsConfiguration.isRemoteTracker == 1));

            final bool isIpAddressBased =
                userHrmsConfiguration?.isIpAddressBased ?? false;

            final bool isOfficeIpAddressBased = (userHrmsConfiguration != null &&
                (userHrmsConfiguration.isOfficeIpAddressBased == true ||
                    userHrmsConfiguration.isOfficeIpAddressBased == "true" ||
                    userHrmsConfiguration.isOfficeIpAddressBased == 1));

            Attendance? _getAttendanceForDate(DateTime date) {
  String monthKey = "${date.year}-${date.month.toString().padLeft(2, '0')}";
              String formattedDate = DateFormat('yyyy-MM-dd').format(date);

  final monthAttendance = calendarController.getAttendanceDataForMonth(monthKey);
  if (monthAttendance == null || monthAttendance.attendances == null) {
                return null;
              }
              try {
                return monthAttendance.attendances!.firstWhere(
                  (attendance) => attendance.dateInIsoFormat == formattedDate,
                );
              } catch (e) {
                return null;
              }
            }
            bool shouldShowUnifiedPunchOutButton() {
              if (isOvernight) {
                final now = DateTime.now();
                final today = DateTime(now.year, now.month, now.day);
                final selected = DateTime(
                  calendarController.selectedDate.year,
                  calendarController.selectedDate.month,
                  calendarController.selectedDate.day,
                );
                final yesterday = today.subtract(const Duration(days: 1));

                Attendance? yesterdayAttendance =
                    _getAttendanceForDate(yesterday);
                bool hasYesterdayOpenShift = false;
                if (yesterdayAttendance != null) {
                  final bool outTimeNull = yesterdayAttendance.outTime == null;
                  bool lastPunchOutNull = false;
                  if (yesterdayAttendance.workPeriods != null &&
                      yesterdayAttendance.workPeriods!.isNotEmpty) {
                    lastPunchOutNull =
                        yesterdayAttendance.workPeriods!.last.punchOutTime ==
                            null;
                  } else {
                    lastPunchOutNull = false;
                  }
                  hasYesterdayOpenShift = outTimeNull && lastPunchOutNull;
                }

                if (selected.isAtSameMomentAs(today)) {
                  return controller.isPunchIn || hasYesterdayOpenShift;
                }

                if (selected.isAtSameMomentAs(yesterday)) {
                  return hasYesterdayOpenShift;
                }

                return false;
              }

              return controller.isPunchIn;
            }

            final bool isGeoFencing = (userHrmsConfiguration != null &&
                (userHrmsConfiguration.isGeofencing == true ||
                    userHrmsConfiguration.isGeofencing == "true" ||
                    userHrmsConfiguration.isGeofencing == 1));

        bool shouldShowButtons() {
          if (attendance?.isHybridOverrideApplied ?? false) return true;
          if (isIpAddressBased) return true;
  if (isOfficeIpAddressBased && !isRemoteTracker && !isMachinePunch && !isRemote && !isGeoFencing) {
            return false;
          }
    if (isRemoteTracker && !isOfficeIpAddressBased && !isMachinePunch && !isRemote && !isGeoFencing) {
            return false;
          }

          if (isGeoFencing && isOfficeIpAddressBased) return true;
          if (isGeoFencing && isRemoteTracker) return true;
          if (isRemote && isOfficeIpAddressBased) return true;
          if (isRemote && isRemoteTracker) return true;
    if (!isRemoteTracker && !isOfficeIpAddressBased && (!isMachinePunch || (isMachinePunch && (isRemote || isGeoFencing || isIpAddressBased)))) {
            return true;
          }

          return false;
        }

            return SingleChildScrollView(
              child:
                  SingleChildScrollView(
                child: Wrap(
                  alignment: WrapAlignment.start,
                  crossAxisAlignment: WrapCrossAlignment.start,
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    Builder(builder: (_) {
                      List<_StatusHalf>? parseCombined(String code) {
                        final s = code.trim().toUpperCase();
                        const yellow = Color(0xffFFC107); 
                        const green = Color(0xff28A745);  
                        const red = Color(0xffDC3545);   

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

                      final half = parseCombined(rawStatus);
                      if (half == null) {
                        return PrimaryElevatedButton(
                          label: statusLabel,
                          buttonColor: statusColor,
                          onPressed: () {},
                          textColor: Colors.white,
                        );
                      }

                      return Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(4),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [                       
                            Container(
                               decoration:const BoxDecoration(
                                 borderRadius: BorderRadius.only(
                                 topLeft: Radius.circular(8),
                                 bottomLeft: Radius.circular(8),
                               ),),
                              child: PrimaryElevatedButton(
                                label: half[0].label,
                                buttonColor: half[0].color,
                                onPressed: () {},
                                textColor: AppColors.white,
                                borderRadius:0 ,
                              ),
                            ),                         
                            Container(
                              decoration:const BoxDecoration(
                                 borderRadius: BorderRadius.only(
                                 bottomRight: Radius.circular(8),
                                 topRight: Radius.circular(8),
                              ),
                              ),
                              child: PrimaryElevatedButton(
                                label: half[1].label,
                                buttonColor: half[1].color,
                                onPressed: () {},
                                textColor: AppColors.white,
                                borderRadius: 0,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                if (shouldShowButtons()) ...[
                      if (!controller.isPunchIn &&
                      bottomNavController.hasPermissionAction('AT', 'Clock In'))
                        PrimaryElevatedButton(
                          buttonColor: const Color(0xff767676),
                          label: ButtonStrings.punchInText,
                          onPressed: () async {
                            await controller.handlePunchIn(context);
                          },
                        )
                      else if (!controller.isPunchIn)
                        const PrimaryElevatedButton(
                          buttonColor: AppColors.textGreyColor,
                          label: ButtonStrings.punchInText,
                          onPressed: null,
                        ),
                      if (controller.isPunchIn &&
                          !controller.isOnBreak &&
                          bottomNavController.hasPermissionAction('AT', 'Break'))
                        PrimaryElevatedButton(
                          buttonColor: const Color(0xff767676),
                          label: "Break",
                          onPressed: () async {
                            await controller
                                .puntchInOut("break_time", "break")
                                .then((success) {
                              if (success) {
                                controller.toggleBreak();
                              }
                            });
                          },
                        )
                      else if (controller.isPunchIn && !controller.isOnBreak)
                        const PrimaryElevatedButton(
                          buttonColor: AppColors.textGreyColor,
                          label: "Break",
                          onPressed: null,
                        ),
                      if (controller.isPunchIn &&
                          controller.isOnBreak &&
                          bottomNavController.hasPermissionAction('AT', 'Resume'))
                        PrimaryElevatedButton(
                          buttonColor: const Color(0xff767676),
                          label: "Resume",
                          onPressed: () async {
                            await controller
                                .puntchInOut("resume_time", "resumed")
                                .then((success) {
                              if (success) {
                                controller.toggleBreak();
                              }
                            });
                          },
                        )
                      else if (controller.isPunchIn && controller.isOnBreak)
                        const PrimaryElevatedButton(
                          buttonColor: AppColors.textGreyColor,
                          label: "Resume",
                          onPressed: null,
                        ),
                      if (shouldShowUnifiedPunchOutButton())
                          if (shouldShowUnifiedPunchOutButton() && !controller.isOnBreak)
                            if (bottomNavController.hasPermissionAction('AT', 'Clock Out'))
                            PrimaryElevatedButton(
                              label: ButtonStrings.punchOutText,
                              onPressed: () async {
                                if (isOvernight) {
                                  final today = DateTime.now();
                                    final yesterday = today.subtract(const Duration(days: 1));
                                    final yesterdayAttendance = _getAttendanceForDate(yesterday);

                                  bool shouldPunchOutYesterday(
                                      Attendance? attendance) {
                                    if (attendance == null) return false;
                                    final bool outTimeNull =
                                        attendance.outTime == null;
                                    bool lastPunchOutNull = false;
                                    final periods = attendance.workPeriods;
                                        if (periods != null &&
                                            periods.isNotEmpty) {
                                      final lastPeriod = periods.last;
                                      lastPunchOutNull =
                                          lastPeriod.punchOutTime == null;
                                    } else {
                                      lastPunchOutNull = false;
                                    }
                                    return outTimeNull && lastPunchOutNull;
                                  }

                                  if (shouldPunchOutYesterday(
                                      yesterdayAttendance)) {
                                        final success = await controller
                                            .punchOutPreviousShift();
                                    if (success) {
                                      controller.punchOut();
                                      controller.update();
                                      calendarController
                                              .refreshAttendanceForDate(
                                                  yesterday);
                                          calendarController
                                              .resetToCurrentDate();
                                      controller.update();
                                          calendarController.update([
                                            calendarController.calendarWidgetKey
                                          ]);
                                    }
                                  } else {
                                    await controller
                                            .puntchInOut(
                                                "out_time", "punch_out")
                                        .then((success) {
                                      if (success) {
                                        controller.punchOut();
                                      }
                                    });
                                  }
                                } else {
                                  await controller
                                      .puntchInOut("out_time", "punch_out")
                                      .then((success) {
                                    if (success) {
                                      controller.punchOut();
                                    }
                                  });
                                }
                              },
                              buttonColor: const Color(0xff767676),
                            )
                          else
                            const PrimaryElevatedButton(
                                label:ButtonStrings.punchOutText,
                              onPressed: null,
                              buttonColor: AppColors.textGreyColor,
                            ),
                    ],
                  ],
                )));
              },
            );
          },
        ),
      ],
    );
  }
}
