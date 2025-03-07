import 'package:get/state_manager.dart';

class DashboardController extends GetxController {
  // widget rebuild key
   final String dashboardUiChangeKey = "leaveUi";

  DateTime selectedDate = DateTime.now();

  Map<String, String> attendanceStatus = {
    "2023-03-02": "present",
    "2023-03-05": "absent",
    "2023-03-10": "leave",
    "2023-03-15": "pending",
  };


  void updateDate(DateTime newDate) {
    selectedDate = DateTime(newDate.year, newDate.month, 1);
    update(['calendar']);
  }

  bool isActive = false;

  void toggleAttendanceView() {
    isActive = !isActive;
    update([dashboardUiChangeKey]);
  }

}
