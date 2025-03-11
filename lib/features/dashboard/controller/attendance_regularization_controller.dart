import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';

class AttendanceRegularizationController extends GetxController {
  /// widget rebuild key
  final String timePickerWidgetKey = "timePicker";
  final String errorWidgetkey = 'error';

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
            timePickerTheme: TimePickerThemeData(
              backgroundColor: const Color(0xFF363845),
              hourMinuteTextColor: AppColors.backgroundColor,
              dialHandColor: const Color(0xFF98BE12),
              dialBackgroundColor: Colors.grey[700],
              dayPeriodColor: MaterialStateColor.resolveWith(
                (states) => states.contains(MaterialState.selected)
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
          // Compare hours and minutes to ensure end time is later than start time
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
      update([timePickerWidgetKey, errorWidgetkey]); // Update UI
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

  @override
  void onClose() {
    reasonController.dispose();
    super.onClose();
  }
}
