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

  // widget rebuild key
  final String dashboardUiChangeKey = "leaveUi";
  final String calendarShimmerKey = 'calendarShimmerKey';

  final CalendarController calendarController=Get.find<CalendarController>();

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

  void puntchInOut(String mode, String action) async {
    try {
      final now = DateTime.now();
      final formattedTime =
          "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}";
      Map<String, dynamic> data = {
        mode.toString(): formattedTime,
        "client_id": GetStorage().read(LocalStorageKeyStrings.clientId),
        "action": action.toString()
      };
      showLoadingDialog();
      final response = await dashboardRepo.puntchInOut(data: data);
      if (response['success'] == true) {
        ToastServices.success("Success", response['message'].toString());
        await calendarController.getAttendanceData();
      } else {
        ToastServices.error("Error", response['message'].toString());
      }
    } catch (e) {
      return ToastServices.error("Error", e.toString());
    } finally {
      hideLoadingDialog();
    }
  }
}
