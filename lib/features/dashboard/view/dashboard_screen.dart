import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import '../../configuration/controller/configuration_controller.dart';
import '../controller/shift_controller.dart';
import '../../profile/controller/profile_controller.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/date_conversion.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/custom_drawer_widget.dart';
import '../../../utils/widgets/footer_widget.dart';
import '../../../utils/widgets/user_header_widget.dart';
import '../../bottom_nav_bar/bottom_nav_bar_controller.dart';
import '../../bottom_nav_bar/bottom_navigation_handler.dart';
import '../../bottom_nav_bar/repo/bottom_bar_repo.dart';
import '../../shimmer/attendance_shimmmer_loadder.dart';
import '../controller/calendar_controller.dart';
import '../controller/dashboard_controller.dart';
import '../model/history_log_model.dart';
import '../widget/attendace_dashboard_widget.dart';
import '../widget/custom_attendance_log_widget.dart';
 
class DashboardScreen extends StatelessWidget with BackNavigationHandler {
  const DashboardScreen({super.key});
 
  @override
  Widget build(BuildContext context) {
     
    final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
    final DashboardController dashboardController =
        Get.find<DashboardController>();
    final CalendarController calendarController =
        Get.find<CalendarController>();
 
    final BottomNavBarController bottomNavBarController =
        Get.find<BottomNavBarController>();
         final ShiftController shiftController =
        Get.find<ShiftController>();
 
    final ProfileController profileController = Get.put(ProfileController());
 
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(seconds: 1), () async {
        // Double check we are still on the dashboard before proceeding with background init
        // This prevents initialization logic from overriding a notification navigation 
        // that might have happened during the 1 second delay.
        // if (context.mounted) {
        //   final String currentPath = GoRouterState.of(context).uri.path;
        //   if (currentPath != AppRoutes.dashboardScreen && currentPath != AppRoutes.defaultLocation) {
        //      LoggerService.log("Not on Dashboard anymore ($currentPath), skipping background initialization");
        //      return;
        //   }
        // }

        ConfigurationController().getAllConfigurations();
        await bottomNavBarController.fetchBottomNavData();
        // bottomNavBarController.updateBottomNavIndex(0); // Removed to prevent overriding notification navigation
        await calendarController.getAttendanceData();
        if (dashboardController.isActive == true) {
          dashboardController.toggleAttendanceView();
        }
        calendarController.update([calendarController.calendarWidgetKey]);
        Get.find<DashboardController>()
            .update([DashboardController.punchInKey]);
        await profileController.getAllProfileUserData();
        await shiftController.fetchShifts();
        await profileController.getAllUsers(profileController.currentPage, profileController.userPageSize);
        shiftController.update([ShiftController.shiftDropdownKey]);
        
        final clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
        if (clientId != null) {
          BottomRepoImpl().dateformatDeviceCheck(clientId.toString());
        }
      });
    });
 
    return PopScope(
      canPop: false,
      // ignore: deprecated_member_use
      onPopInvoked: (bool didPop) async {
        if (didPop) return;
 
        bool shouldExit = await handleBackPress(context);
        if (shouldExit && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: SafeArea(
        bottom:true,
        top: false,
        child: Scaffold(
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
                                        ? _buildAttendanceLog(calendarController,dashboardController)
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
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Builder(builder: (context) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      UserHeaderWidget(
                        scaffoldKey: scaffoldKey,
                      ),
                    ],
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
 
  // Build the attendance log with date and summary information
  Widget _buildAttendanceLog(CalendarController calendarController,
      DashboardController dashboardController) {
    final attendance = calendarController.selectedDateAttendance;
 
    // Get total hours
    String getTotalHours() {
      if (attendance?.totalHours != null &&
          attendance!.totalHours!.isNotEmpty) {
        return attendance.totalHours!;
      }
      return "00:00";
    }
 
    return CustomAttendanceLogWidget(
      date:
          DateTimeConversion.formatHeaderDate(calendarController.selectedDate),
      inTime:
          formatDisplayTime(dashboardController.getEffectiveInTime(attendance)),
      outTime: formatDisplayTime(
          dashboardController.getEffectiveOutTime(attendance)),
      totalTime: getTotalHours(),
      historyLogs: _buildHistoryLogs(calendarController,dashboardController),
    );
  }
 
  String formatDisplayTime(dynamic timeValue) {
    if (timeValue == null) return "N/A";
    try {
      DateTime dateTime;
 
      if (timeValue is DateTime) {
        dateTime = timeValue.toLocal();
      } else {
        String timeString = timeValue.toString().trim();
        if (timeString.isEmpty) return "N/A";
        dateTime = DateTime.parse(timeString).toLocal();
      }
 
      // Example: 12:23:09 AM
      return DateFormat('hh:mm:ss a').format(dateTime);
    } catch (e) {
      LoggerService.log("Error formatting time: $e");
      return "N/A";
    }
  }
 
 
  // Build history logs with proper indexing for each event type
  List<HistoryLogModel> _buildHistoryLogs(CalendarController calendarController,
      DashboardController dashboardController) {
    final attendance = calendarController.selectedDateAttendance;
 
    if (attendance == null) {
      return [];
    }
 
    // Check if there are any time-based records (in_time, out_time, work_periods, or breaks)
    // final bool hasInTime = attendance.inTime != null;
    // final bool hasOutTime = attendance.outTime != null;
    // final bool hasWorkPeriods = attendance.workPeriods != null && attendance.workPeriods!.isNotEmpty;
    // final bool hasBreaks = attendance.breaks != null && attendance.breaks!.isNotEmpty;
    // if ((attendance.status == "A" ||
    //         attendance.status == "H" ||
    //         attendance.status == "L" ||
    //         attendance.status == "RR" ||
    //         attendance.status == "CO" ||
    //         attendance.status == "P") &&
    //     !hasInTime && !hasOutTime && !hasWorkPeriods && !hasBreaks) {
     
    //   final displayStatus = attendance.status == "RR" ? "P" : attendance.status;

    //   final fullName = calendarController.shiftStatusMap[displayStatus] ?? displayStatus ?? '--';
 
    //   return [
    //     HistoryLogModel(
    //       buttonText: fullName,
    //       location: "Biometric Machine",
    //       time: "All Day",
    //       buttonColor: displayStatus == "P"
    //   ? const Color(0xFF3fe817)  // Late-Mark color
    //           : displayStatus == "L"
    //               ? const Color(0xffFFC107)
    //               : displayStatus == "H"
    //           ?const Color(0xff4fc3f7)
    //                   : displayStatus == "CO"
    //                       ? const Color(0xff7c4dff)
    //           : const Color(0xffDC3545),  // Fallback color for "absent" or others
    //       onTap: () {},
    //       status: attendance.status ?? "",
    //     )

    //   ];
    // }
 
    // Create a list of all events in chronological order
     List<Map<String, dynamic>> allEvents = [];
    int punchInCount = 0;
    int punchOutCount = 0;
 
    // Remove top-level inTime from history logs - only show work periods punch_in_time and punch_out_time
    // if (attendance.inTime != null) {
    //   final firstWorkIn = attendance.workPeriods?.isNotEmpty == true
    //       ? attendance.workPeriods!.first.punchInTime
    //       : null;

    // if (firstWorkIn == null ||
    //     DateTime.parse(attendance.inTime.toString()) !=
    //         DateTime.parse(firstWorkIn.toString())) {
    //       punchInCount++;
    //       allEvents.add({
    //         'time': attendance.inTime,
    //         'buttonText': "Punch In",
    //         'displayText': "Punch In",
    //         'color': Colors.green.withOpacity(0.7),
    //         'status': "punch_in",
    //         'statusIndex': punchInCount,
    //       });
    //     }
    // }
 
    // Add all work periods
    if (attendance.workPeriods != null) {
      for (var i = 0; i < attendance.workPeriods!.length; i++) {
        final period = attendance.workPeriods![i];
 
        // Always include punch in
        if (period.punchInTime != null) {
          punchInCount++;
          allEvents.add({
            'time': period.punchInTime,
            'buttonText': "Punch In",
            'displayText': "Work Start",
            'color': const Color(0xFF1CE55A),
            'status': "punch_in",
            'statusIndex': punchInCount,
            'latitude': period.punchInLatitude,
            'longitude': period.punchInLongitude,
          });
        }
 
        // Only include punch out if punchOutTime exists in work periods - no fallback to attendance.outTime
        DateTime? effectivePunchOut = period.punchOutTime;
        
        // Remove fallback logic - only show punch_out_time from work_periods
        // try {
        //   if (effectivePunchOut == null && attendance.outTime != null && period.punchInTime != null) {
        //     final DateTime outT = DateTime.parse(attendance.outTime.toString());
        //     final DateTime inT = DateTime.parse(period.punchInTime.toString());
        //     if (!outT.isBefore(inT)) {
        //       effectivePunchOut = outT;
        //     }
        //   }
        // } catch (_) {}
 
        if (effectivePunchOut != null) {
          punchOutCount++;
          allEvents.add({
            'time': effectivePunchOut,
            'buttonText': "Punch Out",
            'displayText': "Work End",
            'color':const Color(0xFFE5801C),
            'status': "punch_out",
            'statusIndex': punchOutCount,
            'latitude': period.punchOutLatitude,
            'longitude': period.punchOutLongitude,
          });
        }
      }
    }
 
    // 3. Add all breaks with clear labels and indices
    if (attendance.breaks != null) {
      int breakStartCount = 0;
      int breakEndCount = 0;
 
      for (var i = 0; i < attendance.breaks!.length; i++) {
        final breakItem = attendance.breaks![i];
 
        if (breakItem.breakTime != null) {
          breakStartCount++;
          allEvents.add({
            'time': breakItem.breakTime,
            'buttonText': "Break",
            'displayText': "Break Start",
            'color': const Color(0xFFE5DD1C),
            'status': "break",
            'statusIndex': breakStartCount,
            'latitude': breakItem.breakLatitude,
            'longitude': breakItem.breakLongitude,
          });
        }
 
        if (breakItem.resumeTime != null) {
          breakEndCount++;
          allEvents.add({
            'time': breakItem.resumeTime,
            'buttonText': "Resume",
            'displayText': "Break End",
            'color': const Color(0xFF1CE55A),
            'status': "resume",
            'statusIndex': breakEndCount,
            'latitude': breakItem.resumeLatitude,
            'longitude': breakItem.resumeLongitude,
          });
        }
      }
    }
 
     // Remove top-level outTime from history logs - only show work periods punch_out_time
     // 4. Determine the single final "Out" only if it is chronologically last.
    //    - Prefer attendance.outTime; else use latest punch_out.
    //    - Only relabel as "Out" if no later event exists after that time.
    // if (attendance.outTime != null) {
  // try {
    // final candidateOutTime = DateTime.parse(attendance.outTime.toString());

    // // Find the latest event time among all events
    // DateTime? latestEventTime;
    // for (final e in allEvents) {
    //   try {
    //     final dt = DateTime.parse(e['time'].toString());
    //     if (latestEventTime == null || dt.isAfter(latestEventTime)) {
    //       latestEventTime = dt;
    //     }
    //   } catch (_) {}
    // }

    // // Always ensure a final "Out" is present if candidateOutTime is the latest
    // if (latestEventTime == null ||
    //     candidateOutTime.isAtSameMomentAs(latestEventTime) ||
    //     candidateOutTime.isAfter(latestEventTime)) {

    //   // Remove duplicate punch_out with same time
    //   allEvents.removeWhere((e) {
    //     if (e['status'] != "punch_out") return false;
    //     try {
    //       final dt = DateTime.parse(e['time'].toString());
    //         return dt.isAtSameMomentAs(candidateOutTime!);
    //     } catch (_) {
    //       return false;
    //     }
    //   });

    //     // Add the single final Out event (it will sort to the end naturally)
    //   allEvents.add({
    //     'time': attendance.outTime,
    //     'buttonText': "Punch Out",
    //     'displayText': "Final Check Out",
    //     'color': Colors.orange.withOpacity(0.7),
    //     'status': "Out",  
    //     'statusIndex': 1,
    //   });
    // }
  // } catch (_) {}
// }
 
    // Sort events by time, and if same time, prioritize the order
    allEvents.sort((a, b) {
      try {
        final DateTime timeA = DateTime.parse(a['time'].toString());
        final DateTime timeB = DateTime.parse(b['time'].toString());
        
        final timeComparison = timeA.compareTo(timeB);
        if (timeComparison != 0) {
          return timeComparison;
        }
        
        final statusA = a['status'].toString();
        final statusB = b['status'].toString();
        
        final priority = {
          'punch_in': 1,
          'break': 2,
          'resume': 3,
          'punch_out': 4,
        };
        
        final priorityA = priority[statusA] ?? 999;
        final priorityB = priority[statusB] ?? 999;
        
        return priorityA.compareTo(priorityB);
      } catch (e) {
        return 0;
      }
    });
 
    // Remove duplicate events
    // List<Map<String, dynamic>> uniqueEvents = [];
    // DateTime? lastDateTime;
    // String? lastType;
 
    // for (var event in allEvents) {
    //   try {
    //     final DateTime currentTime = DateTime.parse(event['time'].toString());
    //     final String currentType = event['status'].toString();
 
    //     // Skip if same event at same time
    //     if (lastDateTime != null &&
    //         lastType != null &&
    //         lastDateTime.isAtSameMomentAs(currentTime) &&
    //         lastType == currentType) {
    //       continue;
    //     }
 
    //     uniqueEvents.add(event);
    //     lastDateTime = currentTime;
    //     lastType = currentType;
    //   } catch (e) {
    //     // If parsing fails, just add the event
    //     uniqueEvents.add(event);
    //   }
    // }
 
    // Convert to HistoryLogModel list without numeric suffixes
    List<HistoryLogModel> logs = [];
    final firstPeriod = (attendance.workPeriods != null && attendance.workPeriods!.isNotEmpty) ? attendance.workPeriods!.first : null;
    final fallbackLat = attendance.remoteLatitude ?? firstPeriod?.punchInLatitude;
    final fallbackLng = attendance.remoteLongitude ?? firstPeriod?.punchInLongitude;

    for (var event in allEvents) {
      String locationName = "";
      
      final String status = (event['status'] ?? "").toString().toLowerCase();
      dynamic lat = event['latitude'];
      dynamic lng = event['longitude'];

      bool isInvalid(dynamic val) => val == null || val.toString().trim().isEmpty || val.toString() == "0" || val.toString() == "0.0";

      if (status != 'punch_out' && status != 'out') {
        if (isInvalid(lat) || isInvalid(lng)) {
          lat = fallbackLat;
          lng = fallbackLng;
        }
      }

      if (!isInvalid(lat) && !isInvalid(lng)) {
        locationName = dashboardController.getAddress(lat, lng);
      }
      
      logs.add(
        HistoryLogModel(
          buttonText: event['buttonText'],
          location: locationName,
          time: DateTimeConversion.formatIsoTime(event['time'].toString()),
          buttonColor: event['color'],
          onTap: () {},
          status: event['status'],
          attendanceId: attendance.id,
          rawTime: DateTime.tryParse(event['time'].toString()),
        ),
      );
    }
    return logs;
  }
}
