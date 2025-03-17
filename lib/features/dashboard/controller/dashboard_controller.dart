import 'package:get/state_manager.dart';
import 'dart:async';

class DashboardController extends GetxController {
  // widget rebuild key
  final String dashboardUiChangeKey = "leaveUi";
  final String calendarShimmerKey='calendarShimmerKey';
  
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
    super.onInit();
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
}