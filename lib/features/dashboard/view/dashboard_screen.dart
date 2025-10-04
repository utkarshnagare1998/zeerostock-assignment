import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:office_book_app/features/configuration/controller/configuration_controller.dart';
import 'package:office_book_app/features/profile/controller/profile_controller.dart';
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

    final ProfileController profileController = Get.put(ProfileController());

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(seconds: 1), () async {
        ConfigurationController().getAllConfigurations();
        await bottomNavBarController.fetchBottomNavData();
        bottomNavBarController.updateBottomNavIndex(0);
        await calendarController.getAttendanceData();
        if (dashboardController.isActive == true) {
          dashboardController.toggleAttendanceView();
        }
        calendarController.update([calendarController.calendarWidgetKey]);
        Get.find<DashboardController>()
            .update([DashboardController.punchInKey]);
        await profileController.getAllProfileUserData();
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

    // Show single all-day card ONLY if no detailed records exist
    final bool hasWorkPeriods = attendance.workPeriods != null && attendance.workPeriods!.isNotEmpty;
    final bool hasBreaks = attendance.breaks != null && attendance.breaks!.isNotEmpty;
    if ((attendance.status == "A" ||
            attendance.status == "H" ||
            attendance.status == "L" ||
        attendance.status == "RR" ||  attendance.status == "CO") &&
        !hasWorkPeriods && !hasBreaks) {
      final displayStatus = attendance.status == "RR" ? "P" : attendance.status;

      final fullName = calendarController.shiftStatusMap[displayStatus] ?? displayStatus ?? '--';

      return [
        HistoryLogModel(
          buttonText: fullName,
          location: "School",
          time: "All Day",
          buttonColor: displayStatus == "P"
      ? const Color(0xFF3fe817)  // Late-Mark color
              : displayStatus == "L"
                  ? const Color(0xffFFC107)
                  : displayStatus == "H"
              ?const Color(0xff4fc3f7)
                      : displayStatus == "CO"
                          ? const Color(0xff7c4dff)
              : const Color(0xffDC3545),  // Fallback color for "absent" or others
          onTap: () {},
          status: attendance.status ?? "",
        )

      ];
    }

    // Create a list of all events in chronological order
    List<Map<String, dynamic>> allEvents = [];

    // Do not add the separate initial "In" row; rely solely on work_periods punch_in_time entries

    // 2. Add all work periods with clear labels and indices (do not skip first In or final Out)
    if (attendance.workPeriods != null) {
      // Track punch in and punch out counts separately
      int punchInCount = 0;
      int punchOutCount = 0;

// Add top-level inTime only if it's not already equal to first workPeriod punchInTime
if (attendance.inTime != null) {
  final firstWorkIn = attendance.workPeriods?.isNotEmpty == true
      ? attendance.workPeriods!.first.punchInTime
      : null;

  if (firstWorkIn == null ||
      DateTime.parse(attendance.inTime.toString()) !=
          DateTime.parse(firstWorkIn.toString())) {
    punchInCount++;
    allEvents.add({
      'time': attendance.inTime,
      'buttonText': "Punch In 1",
      'displayText': "Punch In $punchInCount",
      'color': Colors.green.withOpacity(0.7),
      'status': "in",
      'statusIndex': punchInCount,
    });
  }
}
      for (var i = 0; i < attendance.workPeriods!.length; i++) {
        final period = attendance.workPeriods![i];

        // Always include punch in
        if (period.punchInTime != null) {
          punchInCount++;
          allEvents.add({
            'time': period.punchInTime,
            'buttonText': "Punch In",
            'displayText': "Work Period ${i + 1} Start",
            'color': Colors.green.withOpacity(0.7),
            'status': "punch_in",
            'statusIndex': punchInCount,
          });
        }

        // Always include punch out.
        // Fallback: if punch_out_time is null but attendance.outTime exists and is after this period's punch_in_time,
        // use attendance.outTime as the effective punch out for this period.
        {
          DateTime? effectivePunchOut = period.punchOutTime;
          try {
      if (effectivePunchOut == null && attendance.outTime != null && period.punchInTime != null) {
        final DateTime outT = DateTime.parse(attendance.outTime.toString());
        final DateTime inT = DateTime.parse(period.punchInTime.toString());
              if (!outT.isBefore(inT)) {
                effectivePunchOut = outT;
              }
            }
          } catch (_) {}

          if (effectivePunchOut != null) {
            punchOutCount++;
            allEvents.add({
              'time': effectivePunchOut,
              'buttonText': "Punch Out",
              'displayText': "Work Period ${i + 1} End",
              'color': Colors.orange.withOpacity(0.7),
              'status': "punch_out",
              'statusIndex': punchOutCount,
            });
          }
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
            'displayText': "Break ${i + 1} Start",
            'color': const Color.fromARGB(255, 216, 21, 7),
            'status': "break",
            'statusIndex': breakStartCount,
          });
        }

        if (breakItem.resumeTime != null) {
          breakEndCount++;
          allEvents.add({
            'time': breakItem.resumeTime,
            'buttonText': "Resume",
            'displayText': "Break ${i + 1} End",
            'color': Colors.green,
            'status': "resume",
            'statusIndex': breakEndCount,
          });
        }
      }
    }

    // 4. Determine the single final "Out" only if it is chronologically last.
    //    - Prefer attendance.outTime; else use latest punch_out.
    //    - Only relabel as "Out" if no later event exists after that time.
    DateTime? candidateOutTime;
    try {
      if (attendance.outTime != null) {
        candidateOutTime = DateTime.parse(attendance.outTime.toString());
      }
    } catch (_) {}

    if (candidateOutTime == null) {
      DateTime? latestPunchOut;
      for (final e in allEvents) {
        if (e['status'] == "punch_out") {
          try {
            final dt = DateTime.parse(e['time'].toString());
            if (latestPunchOut == null || dt.isAfter(latestPunchOut)) {
              latestPunchOut = dt;
            }
          } catch (_) {}
        }
      }
      candidateOutTime = latestPunchOut;
    }

    if (candidateOutTime != null) {
      // Find the latest event time among all events
      DateTime? latestEventTime;
      for (final e in allEvents) {
        try {
          final dt = DateTime.parse(e['time'].toString());
          if (latestEventTime == null || dt.isAfter(latestEventTime)) {
            latestEventTime = dt;
          }
        } catch (_) {}
      }

      // Only if candidate out time is the latest event, relabel as a single final "Out"
      if (latestEventTime != null && latestEventTime.isAtSameMomentAs(candidateOutTime)) {
        // Remove any pre-existing final Out entries
        allEvents.removeWhere((e) => e['status'] == "Out");

        // Remove the punch_out that matches candidateOutTime to avoid duplicate
        allEvents.removeWhere((e) {
          if (e['status'] != "punch_out") return false;
          try {
            final dt = DateTime.parse(e['time'].toString());
            return dt.isAtSameMomentAs(candidateOutTime!);
          } catch (_) {
            return false;
          }
        });

        // Add the single final Out event (it will sort to the end naturally)
        allEvents.add({
          'time': candidateOutTime.toIso8601String(),
          'buttonText': "Out",
          'displayText': "Final Check Out",
          'color': AppColors.outButtonColor,
          'status': "Out",
          'statusIndex': 1,
        });
      }
    }

    // Sort events by time
    allEvents.sort((a, b) {
      try {
        final DateTime timeA = DateTime.parse(a['time'].toString());
        final DateTime timeB = DateTime.parse(b['time'].toString());
        return timeA.compareTo(timeB);
      } catch (e) {
        return 0;
      }
    });

    // Remove duplicate events
    List<Map<String, dynamic>> uniqueEvents = [];
    DateTime? lastDateTime;
    String? lastType;

    for (var event in allEvents) {
      try {
        final DateTime currentTime = DateTime.parse(event['time'].toString());
        final String currentType = event['status'].toString();

        // Skip if same event at same time
        if (lastDateTime != null &&
            lastType != null &&
            lastDateTime.isAtSameMomentAs(currentTime) &&
            lastType == currentType) {
          continue;
        }

        uniqueEvents.add(event);
        lastDateTime = currentTime;
        lastType = currentType;
      } catch (e) {
        // If parsing fails, just add the event
        uniqueEvents.add(event);
      }
    }

    // Convert to HistoryLogModel list
    List<HistoryLogModel> logs = [];
    for (var event in uniqueEvents) {
      // Create button text with index for display
      String displayButtonText = event['buttonText'];

      if (event['status'] == "punch_in") {
        displayButtonText = "Punch In ${event['statusIndex']}";
      } else if (event['status'] == "punch_out") {
        displayButtonText = "Punch Out ${event['statusIndex']}";
      } else if (event['status'] == "break") {
        displayButtonText = "Break ${event['statusIndex']}";
      } else if (event['status'] == "resume") {
        displayButtonText = "Resume ${event['statusIndex']}";
      }
      final isRemote = GetStorage().read(LocalStorageKeyStrings.isRemoteLocation) == true;

      final location = isRemote ? "Remote" : "Office";
      logs.add(
        HistoryLogModel(
          buttonText: displayButtonText,
          location: location,
          time: DateTimeConversion.formatIsoTime(event['time'].toString()),
          buttonColor: event['color'],
          onTap: () {},
          status: event['status'],
        ),
      );
    }
    return logs;
  }
}
