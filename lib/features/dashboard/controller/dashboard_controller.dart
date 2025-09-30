import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/features/dashboard/model/attendance_response_model.dart';
import 'dart:async';

import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/date_conversion.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../../utils/widgets/loader/show_loading_dialog.dart';
import '../../bottom_nav_bar/bottom_nav_bar_controller.dart';
import '../model/attendance_response_model.dart';
import '../repo/dashboard_repo.dart';
import 'calendar_controller.dart';
import 'package:location/location.dart';

class DashboardController extends GetxController {
  final IDashboardRepo dashboardRepo = DashboardRepo();
  final CalendarController calendarController = Get.find<CalendarController>();

  // Widget rebuild keys
  final String dashboardUiChangeKey = "leaveUi";
  final String calendarShimmerKey = 'calendarShimmerKey';
  final GetStorage storage = GetStorage();
  DateTime selectedDate = DateTime.now();
  List<WorkPeriod>? workPeriods;
  bool isActive = false;
  bool isLoading = true;

  Map<String, String> attendanceStatus = {
    "2023-03-02": "present",
    "2023-03-05": "absent",
    "2023-03-10": "leave",
    "2023-03-15": "pending",
  };

  @override
  void onInit() {
    isPunchIn = storage.read(isPunchInKey) ?? false;
    isOnBreak = storage.read(isOnBreakKey) ?? false;
    super.onInit();
    update([BottomNavBarController().bottomBarWidgetKey]);
    Timer(const Duration(seconds: 2), () {
      isLoading = false;
      update([dashboardUiChangeKey]);
    });
  }

  void updateDate(DateTime newDate) {
    selectedDate = DateTime(newDate.year, newDate.month, 1);
    update([calendarShimmerKey]);
  }

  void toggleAttendanceView() {
    isActive = !isActive;
    calendarController.resetToCurrentDate();
    update([dashboardUiChangeKey]);
  }

  void showLoading() {
    isLoading = true;
    update([dashboardUiChangeKey]);
    Timer(const Duration(seconds: 2), () {
      isLoading = false;
      update([dashboardUiChangeKey]);
    });
  }

  /// -------------------------------
  /// Punch In, Break, and Punch Out
  /// -------------------------------
  static const String punchInKey = "punchInKey";
  static const String isPunchInKey = "isPunchIn";
  static const String isOnBreakKey = "isOnBreak";

  bool isPunchIn = false;
  bool isOnBreak = false;

  void punchIn() {
    storage.write(isPunchInKey, true);
    isPunchIn = true;
    storage.write(isOnBreakKey, false);
    isOnBreak = false;
    update([punchInKey]);
  }

  void toggleBreak() {
    isOnBreak = !isOnBreak;
    storage.write(isOnBreakKey, isOnBreak);
    update([punchInKey]);
  }

  void punchOut() {
    storage.write(isOnBreakKey, false);
    storage.write(isPunchInKey, false);
    isPunchIn = false;
    isOnBreak = false;
    update([punchInKey]);
  }

// Add this to your DashboardController class
  final Location location = Location();

  Future<LocationData?> _getCurrentLocation() async {
    bool _serviceEnabled;
    PermissionStatus _permissionGranted;

    // Check if location service is enabled
    _serviceEnabled = await location.serviceEnabled();
    if (!_serviceEnabled) {
      _serviceEnabled = await location.requestService();
      if (!_serviceEnabled) {
        ToastServices.error("Error", "Location services are disabled.");
        return null;
      }
    }

    // Check location permission
    _permissionGranted = await location.hasPermission();
    if (_permissionGranted == PermissionStatus.denied) {
      _permissionGranted = await location.requestPermission();
      if (_permissionGranted != PermissionStatus.granted) {
        ToastServices.error("Error", "Location permissions are denied.");
        return null;
      }
    }

    // Get location
    try {
      return await location.getLocation();
    } catch (e) {
      ToastServices.error("Error", "Failed to get location: ${e.toString()}");
      return null;
    }
  }

  /// -------------------------------
  /// Punch In/Out API Call
  /// -------------------------------
  Future<bool> puntchInOut(String mode, String action) async {
    try {
      showLoadingDialog();

      String? shiftId = GetStorage().read(LocalStorageKeyStrings.shiftId);
      final DateTime nowUtc = DateTime.now().toUtc();
      final String isoFormattedTime = nowUtc.toIso8601String();
      final String hhmmss = DateFormat('HH:mm:ss').format(nowUtc);
      final String isoDate = DateFormat('yyyy-MM-dd').format(nowUtc);
      Map<String, dynamic> data = {
        // mode: isoFormattedTime,
        "client_id": GetStorage().read(LocalStorageKeyStrings.clientId),
        "action": action,
        "date_in_iso_format": isoDate,
      };

      // Add shift_id only if it's not null or empty
      if (shiftId != null && shiftId.isNotEmpty) {
        data["shift_id"] = shiftId;
      }

    final bool isRemote = GetStorage().read(LocalStorageKeyStrings.isRemoteLocation) == true;
      LocationData? locationData;

      if (!isRemote) {
        locationData = await _getCurrentLocation();
        if (locationData != null) {
          data["latitude"] = locationData.latitude?.toString();
          data["longitude"] = locationData.longitude?.toString();
        }
      }

      switch (action.toLowerCase().trim()) {
        case 'punch_in':
          data["location_type"] = isRemote ? "remote" : "office";
          data["in_time"] = hhmmss;
          break;
        case 'break':
          data["break_time"] = hhmmss;
          break;
        case 'resumed':
          data["resume_time"] = hhmmss;
          break;
        case 'punch_out':
          data["out_time"] = hhmmss;
          break;
        default:
          if (mode == "in_time") {
            data["location_type"] = isRemote ? "remote" : "office";
            data["in_time"] = hhmmss;
          }
          break;
      }
      final response = await dashboardRepo.puntchInOut(data: data);
      if (response['success'] == true) {
        ToastServices.success("Success", response['message'].toString());
        await calendarController.getAttendanceData();
        return true;
      } else {
        ToastServices.error("Error", response['message'].toString());
        return false;
      }
    } catch (e) {
      ToastServices.error(
          "Error", "Oops! Something went wrong. Please try again.");
      return false;
    } finally {
      hideLoadingDialog();
      update([punchInKey]);
    }
  }

  Future<bool> punchOutPreviousShift() async {
    try {
      showLoadingDialog();

      String? shiftId = GetStorage().read(LocalStorageKeyStrings.shiftId);

      final DateTime yesterday =
          DateTime.now().subtract(const Duration(days: 1));
      final String isoPunchInDate = DateFormat('yyyy-MM-dd').format(yesterday);

    final String outTime = DateFormat('HH:mm:ss').format(DateTime.now().toUtc());

      final bool isRemote =
          GetStorage().read(LocalStorageKeyStrings.isRemoteLocation) == true;
      LocationData? locationData;

      if (!isRemote) {
        locationData = await _getCurrentLocation();
      }

      Map<String, dynamic> data = {
        "client_id": GetStorage().read(LocalStorageKeyStrings.clientId),
        "action": "punch_out",
        "date_in_iso_format": isoPunchInDate,
        "out_time": outTime,
        "status": "O"
      };

      if (shiftId != null && shiftId.isNotEmpty) {
        data["shift_id"] = shiftId;
      }

      if (locationData != null) {
        data["latitude"] = locationData.latitude?.toString();
        data["longitude"] = locationData.longitude?.toString();
      }

      final response = await dashboardRepo.puntchInOut(data: data);

      if (response['success'] == true) {
        ToastServices.success("Success", response['message'].toString());

        final String yesterdayMonth =
            yesterday.month.toString().padLeft(2, '0');
        final String yesterdayYear = yesterday.year.toString();
        await calendarController.fetchAttendanceForMonth(
            yesterdayMonth, yesterdayYear);

        calendarController.refreshAttendanceForDate(yesterday);

        final yesterdayAttendance =
            calendarController.getAttendanceForDate(yesterday);
        if (yesterdayAttendance != null) {
          bool hasServerPunchOutData = false;
          
          if (yesterdayAttendance.outTime != null) {
            hasServerPunchOutData = true;
          } else if (yesterdayAttendance.workPeriods != null) {
            for (var period in yesterdayAttendance.workPeriods!) {
              if (period.punchOutTime != null) {
                hasServerPunchOutData = true;
                break;
              }
            }
          }
          
          if (hasServerPunchOutData) {
            fixWorkPeriodOutTime(yesterdayAttendance, outTime);
          }
        }

        return true;
      } else {
        ToastServices.error("Error", response['message'].toString());
        return false;
      }
    } catch (e) {
    ToastServices.error("Error", "Oops! Something went wrong. Please try again.");
      return false;
    } finally {
      hideLoadingDialog();
      update([punchInKey]);
    }
  }

  void fixWorkPeriodOutTime(Attendance attendance, String outTimeString) {
    if (attendance.workPeriods == null || attendance.workPeriods!.isEmpty) {
      return;
    }

    final lastPeriod = attendance.workPeriods!.last;
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    final outTimeParts = outTimeString.split(':');
    final combinedUtc = DateTime.utc(
      yesterday.year,
      yesterday.month,
      yesterday.day,
      int.parse(outTimeParts[0]),
      int.parse(outTimeParts[1]),
      int.parse(outTimeParts[2]),
    );

    lastPeriod.punchOutTime = combinedUtc;
    lastPeriod.isOpen = false; 
    
    DateTime? latestPunchOutTime;
    for (var period in attendance.workPeriods!) {
      if (period.punchOutTime != null) {
        if (latestPunchOutTime == null || period.punchOutTime!.isAfter(latestPunchOutTime)) {
          latestPunchOutTime = period.punchOutTime;
        }
      }
    }
    attendance.outTime = latestPunchOutTime;
    attendance.status = "O"; 
  }

  void setPunchInState(bool isPunchedIn) {
    isPunchIn = isPunchedIn;
    update([punchInKey]);
  }

  void setBreakState(bool onBreak) {
    isOnBreak = onBreak;
    update([punchInKey]);
  }

  DateTime? getEffectiveInTime(Attendance? attendance) {
  if (attendance == null) return null;
  if (attendance.inTime != null) return attendance.inTime;
  if (attendance.workPeriods != null && attendance.workPeriods!.isNotEmpty) {
    return attendance.workPeriods!.first.punchInTime;
  }
  return null;
}

DateTime? getEffectiveOutTime(Attendance? attendance) {
  if (attendance == null) return null;
  
  if (attendance.workPeriods != null && attendance.workPeriods!.isNotEmpty) {
    DateTime? latestPunchOutTime;
    for (var period in attendance.workPeriods!) {
      if (period.punchOutTime != null) {
        if (latestPunchOutTime == null || period.punchOutTime!.isAfter(latestPunchOutTime)) {
          latestPunchOutTime = period.punchOutTime;
        }
      }
    }
    // Fallback: if no punchOutTime found in work periods, use attendance.outTime (e.g., regularised records)
    return latestPunchOutTime ?? attendance.outTime;
  }
  
  return attendance.outTime;
}

}
