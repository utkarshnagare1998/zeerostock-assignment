import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:office_book_app/features/dashboard/repo/dashboard_repo.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import 'package:go_router/go_router.dart';
import 'package:office_book_app/utils/widgets/loader/show_loading_dialog.dart';

import '../../../utils/constants/app_strings.dart';
import '../../../utils/networks/toast_services/toast_services.dart';

class AttendanceRegularizationController extends GetxController {
  /// widget rebuild key
  final String timePickerWidgetKey = "timePicker";
  final String errorWidgetkey = 'error';

  final DashboardRepo dashboardRepo = DashboardRepo();
  final TextEditingController reasonController = TextEditingController();

  TimeOfDay? startTime;
  TimeOfDay? endTime;
  String errorMessage = "";

  @override
  void onInit() {
    super.onInit();
    final now = TimeOfDay.now();
    startTime = now;
    update([timePickerWidgetKey]);
  }

  Future<void> pickTime(
      {required bool isStartTime, required BuildContext context}) async {
    TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: isStartTime
          ? (startTime ?? TimeOfDay.now())
          : (endTime ?? TimeOfDay.now()),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            primaryColor: AppColors.parentBgColor,
            colorScheme: ColorScheme.dark(
              primary: AppColors.parentBgColor,
              onPrimary: Colors.white,
              surface: Colors.grey[800]!,
              onSurface: Colors.white,
            ),
            timePickerTheme: TimePickerThemeData(
              backgroundColor: const Color(0xFF363845),
              hourMinuteTextColor: AppColors.backgroundColor,
              dialHandColor: AppColors.parentBgColor,
              dialBackgroundColor: Colors.grey[700],
              dayPeriodColor: WidgetStateColor.resolveWith(
                (states) => states.contains(WidgetState.selected)
                    ? AppColors.parentBgColor
                    : AppColors.bottomBarBackColor,
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedTime != null) {
      if (isStartTime) {
        startTime = pickedTime;

        if (endTime != null) {
          if (endTime!.hour < pickedTime.hour ||
              (endTime!.hour == pickedTime.hour &&
                  endTime!.minute <= pickedTime.minute)) {
            endTime = null;
          }
        }
        errorMessage = "";
      } else {
        if (startTime != null) {
          if (pickedTime.hour > startTime!.hour ||
              (pickedTime.hour == startTime!.hour &&
                  pickedTime.minute > startTime!.minute)) {
            endTime = pickedTime;
            errorMessage = "";
          } else {
            errorMessage = "End time must be later than Start time";
          }
        } else {
          endTime = pickedTime;
          errorMessage = "Please select start time first";
        }
      }
      update([timePickerWidgetKey, errorWidgetkey]);
    }
  }

  // Validation for submit
  bool validate() {
    if (startTime == null || endTime == null) {
      errorMessage = "Please select both start and end times";
      update([errorWidgetkey]);
      return false;
    }

    if (reasonController.text.trim().isEmpty) {
      errorMessage = "Please enter a reason for regularization";
      update([errorWidgetkey]);
      return false;
    }

    errorMessage = "";
    update([errorWidgetkey]);
    return true;
  }

  // Format date to ISO string
  String formatDateToISO(DateTime date) {
    return DateFormat("yyyy-MM-dd'T00:00:00.000Z'").format(date);
  }

  // Helper method to format TimeOfDay to string (HH:MM)
  String formatTimeOfDay(TimeOfDay? time) {
    if (time == null) return '';

    String hour = time.hour.toString().padLeft(2, '0');
    String minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  // Reset all form values
  void resetForm() {
    reasonController.clear();
    startTime = TimeOfDay.now();
    endTime = null;
    errorMessage = "";
    update([timePickerWidgetKey, errorWidgetkey]);
  }
void regularizationRequest(String date) async {
  if (!validate()) {
    return;
  }
  
  String formattedDate = date;
  if (!date.contains("T00:00:00.000Z")) {
    try {
      DateTime parsedDate = DateTime.parse(date);
      formattedDate = DateFormat("yyyy-MM-dd'T00:00:00.000Z'").format(parsedDate);
    } catch (e) {
      debugPrint("Date parsing error: $e");
    }
  }

  // Debug information about storage
  debugPrint("All storage keys: ${GetStorage().getKeys()}");
  
  // Get the search manager ID directly
  String? searchManagerId = GetStorage().read(LocalStorageKeyStrings.searchManager);
  debugPrint("Search Manager ID from storage: $searchManagerId");
  
  // Get client ID
  String? clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
  debugPrint("Client ID from storage: $clientId");
  
  // Check if we have valid IDs
  if (searchManagerId == null || searchManagerId.isEmpty) {
    debugPrint("No search manager ID found in storage");
        LocalStorageKeyStrings.appNavKey.currentContext?.pop();
    ToastServices.error("Error", "No approver found. Please contact your administrator.");
    return;
  }
  
  if (clientId == null || clientId.isEmpty) {
    debugPrint("No client ID found in storage");
    LocalStorageKeyStrings.appNavKey.currentContext?.pop();
    ToastServices.error("Error", "Client information missing. Please contact your administrator.");
    return;
  }
  
  Map<String, dynamic> payload = {
    "client_id": clientId,
    "approver_by": [searchManagerId],
    "in_time": formatTimeOfDay(startTime),
    "out_time": formatTimeOfDay(endTime),
    "date": formattedDate,
    "reason": reasonController.text.trim(),
  };
  
  debugPrint("Regularization payload: $payload");
  
  showLoadingDialog();
  try {
    bool response = await dashboardRepo.regulationalRequest(data: payload);
    if (response) {
      resetForm();
      LocalStorageKeyStrings.appNavKey.currentContext?.pop();
      ToastServices.success(AppStrings.successText, AppStrings.regularizationRequestText);
    } else {
      LocalStorageKeyStrings.appNavKey.currentContext?.pop();
      ToastServices.error("Error", "Something went wrong. Please try again later!");
    }
  } catch (e) {
    debugPrint("Regularization request error: $e");
          LocalStorageKeyStrings.appNavKey.currentContext?.pop();
    ToastServices.error("Error", "Something went wrong. Please try again later!");
  } finally {
    hideLoadingDialog();
  }
}
  @override
  void onClose() {
    reasonController.dispose();
    super.onClose();
  }
}
