import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import 'package:office_book_app/features/profile/controller/profile_controller.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/constants/app_strings.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../../utils/widgets/loader/show_loading_dialog.dart';
import '../repo/dashboard_repo.dart';
import 'calendar_controller.dart';
import '../../bottom_nav_bar/bottom_nav_bar_controller.dart';

class AttendanceRegularizationController extends GetxController {
  /// widget rebuild key
  final String timePickerWidgetKey = "timePicker";
  final String errorWidgetkey = 'error';

  final IDashboardRepo dashboardRepo = DashboardRepo();
  final TextEditingController reasonControllerr = TextEditingController();
  final CalendarController calencontroller = Get.find<CalendarController>();
  final ProfileController profileController = Get.find<ProfileController>();

  TimeOfDay? startTime;
  TimeOfDay? endTime;
  String errorMessage = "";
  bool isSaveButtonEnable = false;

  bool get hasSelfLeaveApproverPermission {
    final BottomNavBarController bottomNavController =
        Get.find<BottomNavBarController>();
    return bottomNavController.hasPermissionAction('MP', 'self_leave_approver');
  }

  @override
  void onInit() {
    super.onInit();
    final now = TimeOfDay.now();
    startTime = now;
    reasonControllerr.addListener(validateFields);
    update([timePickerWidgetKey]);
  }

  void validateFields() {
    final clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
    final managerData = profileController.profileUserDataResponse;
    final currentMapping = managerData?.user?.userMappings
      ?.firstWhereOrNull((manager) => manager.clientId == clientId);

    // Check for mapped manager first, then self-approval permission
    final String? mappedManagerId = GetStorage().read(LocalStorageKeyStrings.searchManagerId);
    final bool hasMappedManager = (mappedManagerId != null && mappedManagerId.trim().isNotEmpty);
    final bool hasApprover = hasMappedManager || hasSelfLeaveApproverPermission;

    bool isValid = startTime != null &&
        endTime != null &&
        reasonControllerr.text.isNotEmpty && hasApprover;
    isSaveButtonEnable = isValid;
    update([timePickerWidgetKey, errorWidgetkey]);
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
          final pickedDateTime =
              DateTime(2000, 1, 1, pickedTime.hour, pickedTime.minute);
          final endDateTime =
              DateTime(2000, 1, 1, endTime!.hour, endTime!.minute);

          // If end time is on the next day (i.e., before start time), consider it valid
          if (endDateTime.isBefore(pickedDateTime) ||
              endDateTime.isAtSameMomentAs(pickedDateTime)) {
            endTime = null;
          }
        }
        errorMessage = "";
      } else {
        if (startTime != null) {
          final startDateTime =
              DateTime(2000, 1, 1, startTime!.hour, startTime!.minute);
          var endDateTime =
              DateTime(2000, 1, 1, pickedTime.hour, pickedTime.minute);

          if (endDateTime.isBefore(startDateTime)) {
            if (pickedTime.period == DayPeriod.am &&
                startTime!.period == DayPeriod.pm) {
              endDateTime = endDateTime.add(const Duration(days: 1));
            } else {
              errorMessage = "End time must be later than Start time";
              endTime = null;
              update([timePickerWidgetKey, errorWidgetkey]);
              return;
            }
          }

          if (endDateTime.isAfter(startDateTime)) {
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

      validateFields();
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

    if (reasonControllerr.text.trim().isEmpty) {
      errorMessage = "Please enter a reason for regularization";
      update([errorWidgetkey]);
      return false;
    }

    // Check for mapped manager first, then self-approval permission
    final String? mappedManagerId = GetStorage().read(LocalStorageKeyStrings.searchManagerId);
    final bool hasMappedManager = (mappedManagerId != null && mappedManagerId.trim().isNotEmpty);
    
    if (!hasMappedManager && !hasSelfLeaveApproverPermission) {
      errorMessage = 'Manager Not Assigned';
      return false;
    }

    errorMessage = "";
    update([errorWidgetkey]);
    return true;
  }

  // Format date to ISO string
  String formatDateToISO(DateTime date) {
    return DateFormat("yyyy-MM-dd").format(date);
  }

  // Helper method to format TimeOfDay to string (HH:MM)
  String formatTimeOfDayToUTC(TimeOfDay? time) {
    if (time == null) return '';

    final now = DateTime.now();
    final localDateTime = DateTime(
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );

    final utcDateTime = localDateTime.toUtc();

    String hour = utcDateTime.hour.toString().padLeft(2, '0');
    String minute = utcDateTime.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  // Reset all form values
  void resetForm() {
    reasonControllerr.clear();
    startTime = TimeOfDay.now();
    endTime = null;
    errorMessage = "";
    update([timePickerWidgetKey, errorWidgetkey]);
  }

  void regularizationRequest(String date) async {
    if (!validate()) {
      return;
    }

    // ignore: unused_local_variable
    String formattedDate = date;
    if (!date.contains("T00:00:00.000Z")) {
      try {
        DateTime parsedDate = DateTime.parse(date);
        formattedDate =
            DateFormat("yyyy-MM-dd'T00:00:00.000Z'").format(parsedDate);
        // ignore: empty_catches
      } catch (e) {}
    }

    // Get approver ID - Priority: mapped manager, fallback: self-approval
    String? approverId;
    final String? mappedManagerId = GetStorage().read(LocalStorageKeyStrings.searchManagerId);
    
    if (mappedManagerId != null && mappedManagerId.trim().isNotEmpty) {
      approverId = mappedManagerId; // ✅ Use mapped manager if available
    } else if (hasSelfLeaveApproverPermission) {
      approverId = GetStorage().read(LocalStorageKeyStrings.loggedInUserId); // ✅ Fallback to self-approval only if no manager
    } else {
      approverId = null; // ✅ No approver available
    }

    // Get client ID
    String? clientId = GetStorage().read(LocalStorageKeyStrings.clientId);

    // Check if we have valid IDs
    if (approverId == null || approverId.isEmpty) {
      LocalStorageKeyStrings.appNavKey.currentContext?.pop();
      ToastServices.error(
          "Error", "No approver found. Please contact your administrator.");
      return;
    }

    if (clientId == null || clientId.isEmpty) {
      LocalStorageKeyStrings.appNavKey.currentContext?.pop();
      ToastServices.error("Error",
          "Client information missing. Please contact your administrator.");
      return;
    }

    Map<String, dynamic> payload = {
      "client_id": clientId,
      "approved_by": [approverId],
      "in_time": formatTimeOfDayToUTC(startTime),
      "out_time": formatTimeOfDayToUTC(endTime),
      "date": formatDateToISO(calencontroller.selectedDate),
      "reason": reasonControllerr.text.trim(),
    };

    showLoadingDialog();
    try {
      bool response = await dashboardRepo.regulationalRequest(data: payload);
      if (response) {
        resetForm();
        LocalStorageKeyStrings.appNavKey.currentContext?.pop();
        ToastServices.success(
            AppStrings.successText, AppStrings.regularizationRequestText);
      } else {
        LocalStorageKeyStrings.appNavKey.currentContext?.pop();
        ToastServices.error(
            "Error", "Something went wrong. Please try again later!");
      }
    } on DioException catch (dioError) {
      LocalStorageKeyStrings.appNavKey.currentContext?.pop();
      final errorData = dioError.response?.data;
      final errorMessage = errorData?['error'] ??
          errorData?['message'] ??
          dioError.message ??
          "Something went wrong. Please try again.";

      ToastServices.error("Error", errorMessage);
    } catch (e) {
      LocalStorageKeyStrings.appNavKey.currentContext?.pop();
      ToastServices.error(
          "Error", "Something went wrong. Please try again later!");
    } finally {
      hideLoadingDialog();
    }
  }

  @override
  void onClose() {
    reasonControllerr.dispose();
    super.onClose();
  }
}
