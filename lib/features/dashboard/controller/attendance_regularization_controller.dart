import 'dart:convert';
import 'dart:developer';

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
import '../../leave/repo/leave_repo.dart';
import '../../leave/controller/leave_controller.dart';
import 'shift_controller.dart';
import '../model/shift_response_model.dart';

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
  bool isRegularizeBottomSheetOpen = false;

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

  // Track if times were manually entered (not patched from logs)
  bool _isManuallyEnteredMainTimes = false;

  void validateFields() {
    final clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
    final managerData = profileController.profileUserDataResponse;
    final currentMapping = managerData?.user?.userMappings
      ?.firstWhereOrNull((manager) => manager.clientId == clientId);

    // Check for mapped manager first, then self-approval permission
    final String? mappedManagerId = GetStorage().read(LocalStorageKeyStrings.searchManagerId);
    final bool hasMappedManager = (mappedManagerId != null && mappedManagerId.trim().isNotEmpty);
    final bool hasApprover = hasMappedManager || hasSelfLeaveApproverPermission;

    errorMessage = "";
    
    if (startTime != null && endTime != null) {
      // ISSUE 2 FIX: Only show same time error if manually entered
      final shiftValidation = validateTimesAgainstShift(startTime!, endTime!, _isManuallyEnteredMainTimes);
      if (shiftValidation != null) {
        errorMessage = shiftValidation;
        isSaveButtonEnable = false;
        update([timePickerWidgetKey, errorWidgetkey]);
        return;
      }
    }

    bool isValid = startTime != null &&
        endTime != null &&
        reasonControllerr.text.isNotEmpty && hasApprover;
    
    isSaveButtonEnable = isValid;
    update([timePickerWidgetKey, errorWidgetkey]);
  }

  String? validateTimesAgainstShift(TimeOfDay start, TimeOfDay end, bool isManuallyEntered) {
    try {
      final ShiftController shiftController = Get.find<ShiftController>();
      final selectedShiftId = shiftController.selectedShiftForRegularization;
      
      if (selectedShiftId == null || selectedShiftId.isEmpty) {
        return 'Please select a shift';
      }
      
      final Shift? selectedShift = shiftController.availableShifts.firstWhereOrNull(
        (shift) => shift.id?.toString() == selectedShiftId,
      );
      
      if (selectedShift == null) {
        return 'Invalid shift selected';
      }
      
      final startMinutes = start.hour * 60 + start.minute;
      final endMinutes = end.hour * 60 + end.minute;
      
      final isOvernight = selectedShift.isOvernight ?? false;
      
      // ISSUE 2 FIX: Only show same time error if manually entered
      if (startMinutes == endMinutes && isManuallyEntered) {
        return 'Start time cannot be the same as end time';
      }
      
      final selectedDate = calencontroller.selectedDate;
      final now = DateTime.now();
      final isToday = selectedDate.year == now.year &&
                      selectedDate.month == now.month &&
                      selectedDate.day == now.day;
      
      if (!isOvernight && isToday) {
        final currentMinutes = now.hour * 60 + now.minute;
        
        if (startMinutes > currentMinutes) {
          return 'Start time cannot be in the future for today';
        }
        
        if (endMinutes > currentMinutes) {
          return 'End time cannot be in the future for today';
        }
      }
      
      if (isOvernight) {
        return null;
      } else {
        if (endMinutes <= startMinutes) {
          return 'End time must be after start time';
        }
      }
      
      return null; 
    } catch (e) {
      return null;
    }
  }
Future<TimeOfDay?> pickTime({
  required bool isStartTime,
  required BuildContext context,
}) async {
  // ISSUE 1 FIX: Track previous time to detect actual changes
  final previousTime = isStartTime ? startTime : endTime;
  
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
    // ISSUE 1 FIX: Only update and mark as manually entered if time actually changed
    final timeChanged = previousTime == null ||
        previousTime.hour != pickedTime.hour ||
        previousTime.minute != pickedTime.minute ||
        previousTime.period != pickedTime.period;
    
    if (timeChanged) {
      if (isStartTime) {
        startTime = pickedTime;
      } else {
        endTime = pickedTime;
      }
      _isManuallyEnteredMainTimes = true; // Mark as manually entered
      validateFields();
    } else {
      // Time didn't change, but still validate to ensure errors persist
      validateFields();
    }
    update([timePickerWidgetKey, errorWidgetkey]);
  }
  return pickedTime; 
}

  // Validation for submit
 bool validate() {
  if (startTime == null || endTime == null) {
    errorMessage = "Please select both start and end times";
    update([errorWidgetkey]);
    return false;
  }

  if (errorMessage.isNotEmpty) {
    update([errorWidgetkey]);
    return false;
  }
    final ShiftController shiftController = Get.find<ShiftController>();
    final selectedShiftId = shiftController.selectedShiftForRegularization;
    final Shift? selectedShift = shiftController.availableShifts.firstWhereOrNull(
      (shift) => shift.id?.toString() == selectedShiftId,
    );
    
    final isOvernight = selectedShift?.isOvernight ?? false;
    
    if (!isOvernight) {
      final startMinutes = startTime!.hour * 60 + startTime!.minute;
      final endMinutes = endTime!.hour * 60 + endTime!.minute;
      
      if (endMinutes <= startMinutes) {
        errorMessage = "End time should be after start time";
        update([errorWidgetkey]);
        return false;
      }
  }

  final regularizetion = calencontroller.regularizetionConfigration;
  final isRegularizationEnabled = (regularizetion?.configuration != null &&
    regularizetion?.configuration?.regularizationReasonRequired == true);

  if (isRegularizationEnabled && reasonControllerr.text.trim().isEmpty) {
    errorMessage = "Please enter a reason for regularization";
    update([errorWidgetkey]);
    return false;
  }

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

String formatTimeOfDayToUTC(TimeOfDay? time) {
  if (time == null) return '';
  final selectedDate = calencontroller.selectedDate; 
  final localDateTime = DateTime(
    selectedDate.year,
    selectedDate.month,
    selectedDate.day,
    time.hour,
    time.minute,
    0,
    0,
  );
  final utcDateTime = localDateTime.toUtc();
  
  return utcDateTime.toIso8601String();
}

  TimeOfDay? parseTimeString(String timeStr) {
    try {
      final parts = timeStr.split(':');
      if (parts.length == 2) {
        int hour = int.parse(parts[0]);
        int minute = int.parse(parts[1].split(' ')[0]);
        return TimeOfDay(hour: hour, minute: minute);
      }
    } catch (e) {
    }
    return null;
  }

  void resetForm() {
    reasonControllerr.clear();
    startTime = TimeOfDay.now();
    endTime = null;
    errorMessage = "";
    isRegularizeBottomSheetOpen = false;
    _isManuallyEnteredMainTimes = false; // Reset manually entered flag
    update([timePickerWidgetKey, errorWidgetkey]);
  }

void regularizationRequest(
  String date, {
  String? shiftId,
  List<Map<String, String>>? adjustmentTimes,
}) async {
  if (!validate()) {
    return;
  }

  if (shiftId == null || shiftId.isEmpty) {
    ToastServices.error("Error", "Please select a shift");
    return;
  }

  String? approverId;
  final String? mappedManagerId = GetStorage().read(LocalStorageKeyStrings.searchManagerId);
  
  if (mappedManagerId != null && mappedManagerId.trim().isNotEmpty) {
    approverId = mappedManagerId;
  } else if (hasSelfLeaveApproverPermission) {
    approverId = GetStorage().read(LocalStorageKeyStrings.loggedInUserId);
  } else {
    approverId = null;
  }

  String? clientId = GetStorage().read(LocalStorageKeyStrings.clientId);

  if (approverId == null || approverId.isEmpty) {
    LocalStorageKeyStrings.appNavKey.currentContext?.pop();
    ToastServices.error("Error", "No approver found. Please contact your administrator.");
    return;
  }

  if (clientId == null || clientId.isEmpty) {
    LocalStorageKeyStrings.appNavKey.currentContext?.pop();
    ToastServices.error("Error", "Client information missing. Please contact your administrator.");
    return;
  }

  final regularizetion = calencontroller.regularizetionConfigration;
  final attendanceAdjustmentEntry = (regularizetion?.configuration != null &&
      regularizetion!.configuration!.attendanceAdjustmentAllowed == true);

  Map<String, dynamic> payload = {
    "client_id": clientId,
    "approved_by": [approverId],
    "date": formatDateToISO(calencontroller.selectedDate),
    "reason": reasonControllerr.text.trim(),
    "shift_id": [shiftId],
    "type": "regularization",
    "status": "RR",
  };

  List<Map<String, String>> logsList = [];

  if (attendanceAdjustmentEntry) {
    if (adjustmentTimes != null && adjustmentTimes.isNotEmpty) {
      logsList = adjustmentTimes;
    } else if (startTime != null && endTime != null) {
      logsList.add({
        "in_time": formatTimeOfDayToUTC(startTime),
        "out_time": formatTimeOfDayToUTC(endTime),
      });
    }
  } else {
    if (startTime != null && endTime != null) {
      logsList.add({
        "in_time": formatTimeOfDayToUTC(startTime),
        "out_time": formatTimeOfDayToUTC(endTime),
      });
    }
  }

  if (logsList.isNotEmpty) {
    payload["logs"] = logsList;
    payload["in_time"] = logsList.first["in_time"]!;
    payload["out_time"] = logsList.last["out_time"]!;
  }


  showLoadingDialog();
  try {
    bool response = await dashboardRepo.regulationalRequest(data: payload);
    if (response) {
      LocalStorageKeyStrings.appNavKey.currentContext?.pop();
      ToastServices.success(AppStrings.successText, AppStrings.regularizationRequestText);
    } else {
      LocalStorageKeyStrings.appNavKey.currentContext?.pop();
      ToastServices.error("Error", "Something went wrong. Please try again later!");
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
    ToastServices.error("Error", "Something went wrong. Please try again later!");
  } finally {
    hideLoadingDialog();
  }
}

void updateRegularizationRequest({
  required String regularizationId,
  required String date,
  String? shiftId,
  List<Map<String, String>>? adjustmentTimes,
}) async {
  if (!validate()) {
    return;
  }

  if (shiftId == null || shiftId.isEmpty) {
    ToastServices.error("Error", "Please select a shift");
    return;
  }

  String? approverId;
  final String? mappedManagerId = GetStorage().read(LocalStorageKeyStrings.searchManagerId);
  
  if (mappedManagerId != null && mappedManagerId.trim().isNotEmpty) {
    approverId = mappedManagerId;
  } else if (hasSelfLeaveApproverPermission) {
    approverId = GetStorage().read(LocalStorageKeyStrings.loggedInUserId);
  } else {
    approverId = null;
  }

  String? clientId = GetStorage().read(LocalStorageKeyStrings.clientId);

  if (approverId == null || approverId.isEmpty) {
    LocalStorageKeyStrings.appNavKey.currentContext?.pop();
    ToastServices.error("Error", "No approver found. Please contact your administrator.");
    return;
  }

  if (clientId == null || clientId.isEmpty) {
    LocalStorageKeyStrings.appNavKey.currentContext?.pop();
    ToastServices.error("Error", "Client information missing. Please contact your administrator.");
    return;
  }

  final regularizetion = calencontroller.regularizetionConfigration;
  final attendanceAdjustmentEntry = (regularizetion?.configuration != null &&
      regularizetion!.configuration!.attendanceAdjustmentAllowed == true);

  Map<String, dynamic> payload = {
    "client_id": clientId,
    "approved_by": [approverId],
    "date": formatDateToISO(calencontroller.selectedDate),
    "reason": reasonControllerr.text.trim(),
    "shift_id": [shiftId],
  };

  List<Map<String, String>> logsList = [];

  if (attendanceAdjustmentEntry) {
    if (adjustmentTimes != null && adjustmentTimes.isNotEmpty) {
      logsList = adjustmentTimes;
    } else if (startTime != null && endTime != null) {
      logsList.add({
        "in_time": formatTimeOfDayToUTC(startTime),
        "out_time": formatTimeOfDayToUTC(endTime),
      });
    }
  } else {
    if (startTime != null && endTime != null) {
      logsList.add({
        "in_time": formatTimeOfDayToUTC(startTime),
        "out_time": formatTimeOfDayToUTC(endTime),
      });
    }
  }

  if (logsList.isEmpty) {
    ToastServices.error("Error", "No time logs found");
    return;
  }

  payload["logs"] = logsList;
  payload["in_time"] = logsList.first["in_time"]!;
  payload["out_time"] = logsList.last["out_time"]!;

  try {
    log("[RegularizationUpdate] ID=$regularizationId payload=${jsonEncode(payload)}");
  } catch (_) {}

  showLoadingDialog();
  try {
    final leaveRepo = LeaveRepo();
    bool response = await leaveRepo.updateRegularizationRequest(
      data: payload, 
      regularizationId: regularizationId
    );
    
    if (response) {
      LocalStorageKeyStrings.appNavKey.currentContext?.pop();
      ToastServices.success(AppStrings.successText, "Regularization request updated successfully");
      try {
        final leaveCtrl = Get.isRegistered<LeaveController>()
            ? Get.find<LeaveController>()
            : null;
        await leaveCtrl?.refreshRegularizationData();
      } catch (_) {}
    } else {
      LocalStorageKeyStrings.appNavKey.currentContext?.pop();
      ToastServices.error("Error", "Something went wrong. Please try again later!");
    }
  } on DioException catch (dioError) {
    LocalStorageKeyStrings.appNavKey.currentContext?.pop();
    final errorData = dioError.response?.data;
    try {
      log("[RegularizationUpdate][DioError] status=${dioError.response?.statusCode} data=$errorData");
    } catch (_) {}
    final errorMessage = errorData?['error'] ??
        errorData?['message'] ??
        dioError.message ??
        "Something went wrong. Please try again.";

    ToastServices.error("Error", errorMessage);
  } catch (e) {
    LocalStorageKeyStrings.appNavKey.currentContext?.pop();
    try {
      log("[RegularizationUpdate][Error] $e");
    } catch (_) {}
    ToastServices.error("Error", "Something went wrong. Please try again later!");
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