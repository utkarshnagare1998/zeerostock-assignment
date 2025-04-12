import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'dart:async';

import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../../utils/widgets/loader/show_loading_dialog.dart';
import '../repo/dashboard_repo.dart';
import 'calendar_controller.dart';

class DashboardController extends GetxController {
  final DashboardRepo dashboardRepo = DashboardRepo();
  final CalendarController calendarController = Get.find<CalendarController>();

  // Widget rebuild keys
  final String dashboardUiChangeKey = "leaveUi";
  final String calendarShimmerKey = 'calendarShimmerKey';
  final GetStorage storage = GetStorage();

  DateTime selectedDate = DateTime.now();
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
    Timer(const Duration(seconds: 2), () {
      isLoading = false;
      update([dashboardUiChangeKey]);
    });
  }

  /// -------------------------------
  /// Date & Attendance UI Management
  /// -------------------------------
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
  static const String isPunchInKey = "isPunchIn"; // Key for local storage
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

  /// -------------------------------
  /// Punch In/Out API Call
  /// -------------------------------
  Future<bool> puntchInOut(String mode, String action) async {
    try {
    final now = DateTime.now();
    
    // Format the time in ISO 8601 format, which looks like: "2025-04-12T06:59:41.290Z"
    final isoFormattedTime = now.toUtc().toIso8601String();

      Map<String, dynamic> data = {
        mode: isoFormattedTime,
        "client_id": GetStorage().read(LocalStorageKeyStrings.clientId),
        "action": action,
      };

      if (mode == "in_time") {
        data["location_type"] = "office";
      }

      showLoadingDialog();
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
      ToastServices.error("Error", e.toString());
      return false;
    } finally {
      hideLoadingDialog();
    }
  }
}
