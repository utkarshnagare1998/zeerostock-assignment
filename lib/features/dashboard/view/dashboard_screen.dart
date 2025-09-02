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

    final ProfileController profileController = Get.find<ProfileController>();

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
                                      ? _buildAttendanceLog(calendarController)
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
  Widget _buildAttendanceLog(CalendarController calendarController) {
    final attendance = calendarController.selectedDateAttendance;

    // Get total hours
    String getTotalHours() {
      if (attendance?.totalHours != null &&
          attendance!.totalHours!.isNotEmpty) {
        return attendance.totalHours!;
      }
      return "00:00 Hour";
    }

    return CustomAttendanceLogWidget(
      date:
          DateTimeConversion.formatHeaderDate(calendarController.selectedDate),
      inTime: formatDisplayTime(attendance?.inTime),
      outTime: formatDisplayTime(attendance?.outTime),
      totalTime: getTotalHours(),
      historyLogs: _buildHistoryLogs(calendarController),
    );
  }

  String formatDisplayTime(dynamic timeValue) {
    if (timeValue == null) return "N/A";
    try {
      DateTime dateTime;

      // Handle if already a DateTime or if it's a String
      if (timeValue is DateTime) {
        dateTime = timeValue.toLocal(); // Convert to local if not already
      } else {
        String timeString = timeValue.toString().trim();
        if (timeString.isEmpty) return "N/A";
        dateTime = DateTime.parse(timeString)
            .toLocal(); // Convert from UTC string to local
      }
      return DateFormat('h:mm a').format(dateTime); // Example: 1:45 PM
    } catch (e) {
      LoggerService.log("Error formatting time: $e");
      return "N/A";
    }
  }

  // Build history logs with proper indexing for each event type
  List<HistoryLogModel> _buildHistoryLogs(
      CalendarController calendarController) {
    final attendance = calendarController.selectedDateAttendance;

    if (attendance == null) {
      return [];
    }

    // For absent/holiday status
    if (attendance.status == "absent" ||
        attendance.status == "holiday" ||
        attendance.status == "present" ||
        attendance.status == "leave" ||
        attendance.status == "regularize") {
  final displayStatus = attendance.status == "regularize" ? "present" : attendance.status;

      return [
        HistoryLogModel(
          buttonText: displayStatus!.capitalizeFirst ?? displayStatus,
          location: "School",
          time: "All Day",
          buttonColor: displayStatus == "present"
              ? AppColors.parentBgColor
              : displayStatus == "leave"
                  ? AppColors.yellowColor
                  : displayStatus == "holiday"
                      ? Colors.purple
                      : Colors.red.withOpacity(0.7),
          onTap: () {},
          status: attendance.status ?? "",
        )
      ];
    }

    // Create a list of all events in chronological order
    List<Map<String, dynamic>> allEvents = [];

    // 1. First check-in (always show first)
    if (attendance.inTime != null) {
      allEvents.add({
        'time': attendance.inTime,
        'buttonText': "In",
        'displayText': "Initial Check In",
        'color': AppColors.parentBgColor,
        'status': "in",
        'statusIndex': 1, // Always index 1 for initial check in
      });
    }

    // 2. Add all work periods with clear labels and indices
    if (attendance.workPeriods != null) {
      // Track punch in and punch out counts separately
      int punchInCount = 0;
      int punchOutCount = 0;

      for (var i = 0; i < attendance.workPeriods!.length; i++) {
        final period = attendance.workPeriods![i];

        // Skip the first punch-in if it matches the initial check-in
        if (period.punchInTime != null &&
            period.punchInTime != attendance.inTime) {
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

        // Skip the last punch-out if it matches the final check-out
        if (period.punchOutTime != null &&
            period.punchOutTime != attendance.outTime) {
          punchOutCount++;
          allEvents.add({
            'time': period.punchOutTime,
            'buttonText': "Punch Out",
            'displayText': "Work Period ${i + 1} End",
            'color': Colors.orange.withOpacity(0.7),
            'status': "punch_out",
            'statusIndex': punchOutCount,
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

    // 4. Final check-out (always show last)
    if (attendance.outTime != null && attendance.status == "out") {
      allEvents.add({
        'time': attendance.outTime,
        'buttonText': "Out",
        'displayText': "Final Check Out",
        'color': AppColors.outButtonColor,
        'status': "out",
        'statusIndex': 1, // Always index 1 for final check out
      });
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
