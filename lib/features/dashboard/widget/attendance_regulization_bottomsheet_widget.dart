import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/features/profile/controller/profile_controller.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/navigation/app_routes.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_strings.dart';
import '../../../utils/constants/button_strings.dart';
import '../../../utils/date_conversion.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/buttons/primary_elevated_button.dart';
import '../../../utils/widgets/text_form_fields/title_text_form_field.dart';
import '../../profile/model/profile_user_model.dart';
import '../controller/attendance_regularization_controller.dart';
import '../controller/calendar_controller.dart';
import '../controller/shift_controller.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import '../../bottom_nav_bar/bottom_nav_bar_controller.dart';
import '../../leave/model/regularization_response_model.dart';

class AttendanceAdjustmentEntry {
  TimeOfDay? inTime;
  TimeOfDay? outTime;
  String? inTimeError;
  String? outTimeError;

  AttendanceAdjustmentEntry({
    this.inTime,
    this.outTime,
    this.inTimeError,
    this.outTimeError,
  });
}

class AttendanceRegularizationBottomSheet extends StatefulWidget {
  final RegularizationData? editData;
  final bool isEditMode;

  const AttendanceRegularizationBottomSheet({
    super.key,
    this.editData,
    this.isEditMode = false,
  });

  @override
  State<AttendanceRegularizationBottomSheet> createState() =>
      _AttendanceRegularizationBottomSheetState();
}

class _AttendanceRegularizationBottomSheetState
    extends State<AttendanceRegularizationBottomSheet> {
  final AttendanceRegularizationController controller =
      Get.find<AttendanceRegularizationController>();
  final CalendarController calencontroller = Get.find<CalendarController>();
  final ShiftController shiftController = Get.put(ShiftController());

  final String adjustmentEntriesKey = 'adjustmentEntries';

    final RxList<AttendanceAdjustmentEntry> adjustmentEntries = <AttendanceAdjustmentEntry>[].obs;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (shiftController.availableShifts.isEmpty) {
        await shiftController.fetchShifts();
      }
      
      shiftController.initializeShiftForRegularization();    
      if (widget.isEditMode && widget.editData != null) {
        _populateFormWithEditData();
      }
    });
  }

  void _populateFormWithEditData() {
    final editData = widget.editData!;

    controller.reasonControllerr.text = editData.reason ?? '';

    if (editData.inTime != null && editData.inTime!.isNotEmpty) {
        final parsedIn = _parseTimeString(DateTimeConversion.formatTimeStringWithIST(editData.inTime!));
      controller.startTime = parsedIn ?? controller.startTime;
    }
    if (editData.outTime != null && editData.outTime!.isNotEmpty) {
        final parsedOut = _parseTimeString(DateTimeConversion.formatTimeStringWithIST(editData.outTime!));
      controller.endTime = parsedOut ?? controller.endTime;
    }

    if (editData.shiftId != null && editData.shiftId!.isNotEmpty) {
      final shiftExists = shiftController.availableShifts.any(
        (shift) => shift.id?.toString() == editData.shiftId
      );
      
      if (shiftExists) {
        shiftController.updateShiftForRegularization(editData.shiftId);
      } else {
        shiftController.updateShiftForRegularization(null);
      }
    }

    controller.update([controller.timePickerWidgetKey]);
  }

  TimeOfDay? _parseTimeString(String timeStr) {
    try {
      final parts = timeStr.split(' ');
      if (parts.length >= 1) {
        final timePart = parts[0];
        final timeComponents = timePart.split(':');
        if (timeComponents.length == 2) {
          int hour = int.parse(timeComponents[0]);
          int minute = int.parse(timeComponents[1]);

          if (parts.length > 1) {
            final period = parts[1].toUpperCase();
            if (period == 'PM' && hour < 12) {
              hour += 12;
            } else if (period == 'AM' && hour == 12) {
              hour = 0;
            }
          }

          return TimeOfDay(hour: hour, minute: minute);
        }
      }
      } catch (e) {
      }
    return null;
  }

  String calculateTotalHours() {
    if (controller.startTime != null && controller.endTime != null) {
        final startMinutes = controller.startTime!.hour * 60 + controller.startTime!.minute;
        final endMinutes = controller.endTime!.hour * 60 + controller.endTime!.minute; 
      int totalMinutes = endMinutes - startMinutes;
      if (totalMinutes < 0) {
        totalMinutes += 24 * 60;
      }
      final hours = totalMinutes ~/ 60;
      final minutes = totalMinutes % 60;
      if (minutes == 0) {
        return '$hours h';
      } else {
        return '$hours h $minutes m';
      }
    }
    return '';
  }
  bool get isSaveButtonEnabled {
  final regularizetion = calencontroller.regularizetionConfigration;
  final isRegularizationEnabled = (regularizetion?.configuration != null &&
      regularizetion!.configuration!.regularizationReasonRequired == true);
  final reasonFilled = !isRegularizationEnabled || controller.reasonControllerr.text.trim().isNotEmpty;
  final startTimeSet = controller.startTime != null;
  final endTimeSet = controller.endTime != null;
  final shiftSelected = shiftController.selectedShiftForRegularization != null &&
        shiftController.selectedShiftForRegularization!.isNotEmpty;
  
  final noTimeError = controller.errorMessage.isEmpty;

  bool allAdjustmentsValid = true;
  if (adjustmentEntries.isNotEmpty) {
    for (var entry in adjustmentEntries) {
      if (entry.inTime == null || entry.outTime == null) {
        allAdjustmentsValid = false;
        break;
      }
      if (entry.outTimeError != null && entry.outTimeError!.isNotEmpty) {
        allAdjustmentsValid = false;
        break;
      }
    }
  }

  return reasonFilled && startTimeSet && endTimeSet && shiftSelected && allAdjustmentsValid && noTimeError;
}

  void updateSaveButtonState() {
    controller.isSaveButtonEnable = isSaveButtonEnabled;
    controller.update([controller.timePickerWidgetKey]);
  }

  void addAdjustmentEntry() {
    adjustmentEntries.add(AttendanceAdjustmentEntry());
    updateSaveButtonState();
  }

  void removeAdjustmentEntry(int index) {
    adjustmentEntries.removeAt(index);
    updateSaveButtonState();
  }

  String? validateAdjustmentTimes(int index) {
    final entry = adjustmentEntries[index];
    if (entry.inTime != null && entry.outTime != null) {
      final inMinutes = entry.inTime!.hour * 60 + entry.inTime!.minute;
      final outMinutes = entry.outTime!.hour * 60 + entry.outTime!.minute;

      final selectedShiftId = shiftController.selectedShiftForRegularization;
      if (selectedShiftId == null || selectedShiftId.isEmpty) {
        return 'Please select a shift first';
      }
      
      final selectedShift = shiftController.availableShifts.firstWhereOrNull(
        (shift) => shift.id?.toString() == selectedShiftId,
      );
      
      if (selectedShift == null) {
        return 'Invalid shift selected';
      }
      
      final isOvernight = selectedShift.isOvernight ?? false;
      
      if (inMinutes == outMinutes) {
        return 'In time cannot be the same as out time';
      }
      
      final selectedDate = calencontroller.selectedDate;
      final now = DateTime.now();
      final isToday = selectedDate.year == now.year &&
                      selectedDate.month == now.month &&
                      selectedDate.day == now.day;
      
      if (!isOvernight && isToday) {
        final currentMinutes = now.hour * 60 + now.minute;
        
        if (inMinutes > currentMinutes) {
          return 'In time cannot be in the future for today';
        }
        
        if (outMinutes > currentMinutes) {
          return 'Out time cannot be in the future for today';
        }
      }
      
      if (isOvernight) {
        return null;
      } else {
        if (outMinutes <= inMinutes) {
          return 'Out time must be after in time';
        }
      }
    }
    return null;
  }
  @override
  Widget build(BuildContext context) {
    final attendance = calencontroller.selectedDateAttendance;
    final regularizetion = calencontroller.regularizetionConfigration;
    final isRegularizationEnabled = (regularizetion?.configuration != null &&
        regularizetion!.configuration!.regularizationReasonRequired == true);

    final attendanceAdjustmentEntry = (regularizetion?.configuration != null &&
        regularizetion!.configuration!.attendanceAdjustmentAllowed == true);

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: SafeArea(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: AppColors.bottomBarBackColor,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
               Text(
                   widget.isEditMode
                  ? AppStrings.editAttendanceRegularizationText
                 : AppStrings.attendanceRegularizationText,
                 style: AppTextStyle.mediumNormalText.copyWith(
              fontSize: 24,
              fontWeight: FontWeight.bold,
                     color: AppColors.white,
                     ),
                   ),
                8.height,
                Text(
                    DateTimeConversion.formatDateTime(calencontroller.selectedDate),
                  style: AppTextStyle.mediumNormalText.copyWith(
                      fontWeight: FontWeight.bold, color: AppColors.white),
                ),
                8.height,
                _buildShiftDropdown(),
                8.height,
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildTimePicker(AppStrings.startTimeText, true, context),
                    _buildTimePicker(AppStrings.endTimeText, false, context),
                  ],
                ),
                  
                GetBuilder<AttendanceRegularizationController>(
                  id: controller.timePickerWidgetKey,
                  builder: (controller) {
                    final totalHours = calculateTotalHours();
                    if (totalHours.isNotEmpty) {
                      return Text(
                        'Total Duration: $totalHours',
                        style: AppTextStyle.mediumNormalText.copyWith(
                          color: AppColors.parentBgColor,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
                
                Obx(() {
                  if (adjustmentEntries.isEmpty) return const SizedBox.shrink();
                  return Column(
                    children: [
                      10.height,
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: adjustmentEntries.length,
                        itemBuilder: (context, index) {
                          return _buildAdjustmentEntry(index, context);
                        },
                      ),
                    ],
                  );
                }),
            
                //  15.height,
            
                GetBuilder<AttendanceRegularizationController>(
                  id: controller.errorWidgetkey,
                  builder: (controller) => TitleTextFormField(
                    isRegularizationEnabled: isRegularizationEnabled,
                    isStarTitleRequired: true,
                    title: AppStrings.reasonForRegularizationText,
                    hintText: AppStrings.enterReasonText,
                    borderColor: AppColors.textGreyColor,
                    maxLines: 3,
                    controller: controller.reasonControllerr,
                    onChanged: (_) => updateSaveButtonState(),
                    validator: (value) {
                        if (isRegularizationEnabled) {
        if (value == null || value.isEmpty) {
          return AppStrings.pleaseenterAReasonText;
        }
      }
      return null; 
                    },
                  ),
                ),
                10.height,
                GetBuilder<ProfileController>(
                  id: ProfileController.profileUserDataWidgetKey,
                  builder: (controller) {
                    UserMapping? getCurrentUserMapping(
                        String clientId, List<UserMapping> userMappings) {
                      if (userMappings.isEmpty) return null;
                      try {
                        return userMappings.firstWhere(
                          (mapping) => mapping.clientId == clientId,
                        );
                      } catch (e) {
                        return userMappings.first;
                      }
                    }

                    String clientId =
                        GetStorage().read(LocalStorageKeyStrings.clientId);
                    final data = controller.profileUserDataResponse;
                    final currentMapping = getCurrentUserMapping(
                        clientId, data?.user?.userMappings ?? []);
                    final BottomNavBarController bottomNavController =
                        Get.find<BottomNavBarController>();
                      final bool hasSelfApproval =
                          bottomNavController.hasPermissionAction(
                              'MP', 'self_leave_approver');

                    String managerDisplay = 'Manager Not Assigned';
                    if (currentMapping?.managers != null) {
                      managerDisplay =
                          "${currentMapping!.managers!.firstName?.toString() ?? ''} ${currentMapping.managers!.lastName ?? ''}"
                              .trim();
                      if (managerDisplay.isEmpty) {
                        managerDisplay = 'Manager Not Assigned';
                      }
                    } else if (hasSelfApproval) {
                        managerDisplay = GetStorage()
                                .read(LocalStorageKeyStrings.userName) ??
                              'Manager Not Assigned';
                    }

                    return TitleTextFormField(
                      readOnly: true,
                      title: currentMapping?.managers != null
                          ? 'Manager Name'
                            : (hasSelfApproval ? 'Self Approval' : 'Manager Name'),
                      hintText: managerDisplay,
                      borderColor: AppColors.textGreyColor,
                      hintTextColor: (currentMapping?.managers != null)
                          ? AppColors.white
                          : (hasSelfApproval
                              ? AppColors.parentBgColor
                              : AppColors.white),
                    );
                  },
                ),
                15.height,
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    InkWell(
                      onTap: () {
                        LocalStorageKeyStrings.appNavKey.currentContext
                            ?.push(AppRoutes.leaveApplyScreen);
                      },
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          color: AppColors.parentBgColor,
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black12,
                              blurRadius: 4,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Text(
                          AppStrings.applyIeaveInsteadText,
                          style: AppTextStyle.mediumHeader.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    SafeArea(
                      bottom: true,
                      top: false,
                      left: false,
                      right: false,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          PrimaryElevatedButton(
                              label: "Cancel",
                              borderColor: Colors.red,
                              fontSize: 12,
                              textColor: Colors.red,
                              borderRadius: 8,
                              onPressed: () async {
                                Navigator.pop(context);
                              }                           
                            ),
                          10.width,
                          GetBuilder<AttendanceRegularizationController>(
                            id: controller.timePickerWidgetKey,
                            builder: (controller) => PrimaryElevatedButton(
                              label: ButtonStrings.saveText,
                              borderColor: isSaveButtonEnabled
                                  ? Colors.green
                                  : AppColors.textGreyColor.withOpacity(0.7),
                              buttonColor: isSaveButtonEnabled
                                  ? Colors.green
                                  : AppColors.textGreyColor.withOpacity(0.5),
                              fontSize: 12,
                              textColor: AppColors.white,
                              borderRadius: 8,
                              onPressed: isSaveButtonEnabled
                                  ? () {
                                      if (controller.validate()) {
                                          List<Map<String, String>> adjustmentTimes = [];
                                        for (var entry in adjustmentEntries) {
                                            if (entry.inTime != null && entry.outTime != null) {
                                            adjustmentTimes.add({
                                                'inTime': entry.inTime!.format(context),
                                                'outTime': entry.outTime!.format(context),
                                            });
                                          }
                                        }

                                          if (widget.isEditMode && widget.editData != null) {
                                            controller.updateRegularizationRequest(
                                              regularizationId: widget.editData!.id!,
                                              date: DateTimeConversion.formatHeaderDate(
                                                  calencontroller.selectedDate),
                                              shiftId: shiftController.getSelectedShiftId(),
                                            adjustmentTimes: adjustmentTimes,
                                          );
                                        } else {
                                          controller.regularizationRequest(
                                            DateTimeConversion.formatHeaderDate(
                                                calencontroller.selectedDate),
                                              shiftId: shiftController.getSelectedShiftId(),
                                            adjustmentTimes: adjustmentTimes,
                                          );
                                        }
                                      }
                                    }
                                  : null,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                20.height,
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAdjustmentEntry(int index, BuildContext context) {
    return Obx(() {
      final entry = adjustmentEntries[index];
      return Container(
          margin: EdgeInsets.only(bottom: index == adjustmentEntries.length - 1 ? 0 : 10), 
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.bottomBarBackColor,
          border: Border.all(color: AppColors.textGreyColor.withOpacity(0.5)),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Adjustment ${index + 1}',
                  style: AppTextStyle.mediumNormalText.copyWith(
                    color: AppColors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                InkWell(
                  onTap: () => removeAdjustmentEntry(index),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.remove,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                ),
              ],
            ),
            8.height,
            Row(
              children: [
                _buildAdjustmentTimePicker('In Time', index, true, context),
                _buildAdjustmentTimePicker('Out Time', index, false, context),
              ],
            ),
          ],
        ),
      );
    });
  }

  Widget _buildAdjustmentTimePicker(
      String label, int index, bool isInTime, BuildContext context) {
    bool _isSelectedDateToday() {
      final selectedDate = calencontroller.selectedDate;
      final today = DateTime.now();
      return selectedDate.year == today.year &&
          selectedDate.month == today.month &&
          selectedDate.day == today.day;
    }

    TimeOfDay _getCurrentTimeOfDay() {
      final now = DateTime.now();
      return TimeOfDay(hour: now.hour, minute: now.minute);
    }

    bool _isEndTimeAfterCurrentTime(TimeOfDay endTime) {
      final currentTime = _getCurrentTimeOfDay();
      final endMinutes = endTime.hour * 60 + endTime.minute;
      final currentMinutes = currentTime.hour * 60 + currentTime.minute;
      return endMinutes > currentMinutes;
    }

    return Expanded(
      child: Padding(
        padding: EdgeInsets.only(
            right: isInTime ? 8.0 : 0, left: isInTime ? 0 : 8.0),
        child: Obx(() {
          final entry = adjustmentEntries[index];
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: AppTextStyle.largeHeader
                      .copyWith(fontSize: 14, color: Colors.white)),
              10.height,
              GestureDetector(
                onTap: () async {
                  final TimeOfDay? picked = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay.now(),
                    builder: (BuildContext context, Widget? child) {
                      return Theme(
                        data: ThemeData.dark().copyWith(
                          colorScheme: const ColorScheme.dark(
                            primary: AppColors.parentBgColor,
                            surface: AppColors.bottomBarBackColor,
                          ),
                        ),
                        child: child!,
                      );
                    },
                  );

                  if (picked != null) {
                    if (!isInTime && _isSelectedDateToday()) {
                      if (_isEndTimeAfterCurrentTime(picked)) {
                        final currentTime = _getCurrentTimeOfDay();
                        adjustmentEntries[index].outTime = currentTime;
                      } else {
                        adjustmentEntries[index].outTime = picked;
                      }
                    } else {
                      if (isInTime) {
                        adjustmentEntries[index].inTime = picked;
                      } else {
                        adjustmentEntries[index].outTime = picked;
                      }
                    }
                    adjustmentEntries[index].outTimeError =
                        validateAdjustmentTimes(index);
                    adjustmentEntries.refresh();
                    updateSaveButtonState();
                  }
                },
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          vertical: 10, horizontal: 12),
                      decoration: BoxDecoration(
                        color: AppColors.bottomBarBackColor,
                        border: Border.all(color: AppColors.textGreyColor),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            isInTime
                                ? (entry.inTime != null
                                      ? entry.inTime!.format(context).split(" ")[0]
                                    : "--:--")
                                : (entry.outTime != null
                                      ? entry.outTime!.format(context).split(" ")[0]
                                    : "--:--"),
                              style: AppTextStyle.mediumNormalText.copyWith(
                                  fontSize: 16, color: AppColors.white),
                          ),
                          Row(
                            children: [
                              Text(
                                AppStrings.amText,
                                style: AppTextStyle.mediumNormalText.copyWith(
                                    color: (isInTime ? entry.inTime : entry.outTime) !=
                                              null &&
                                          (isInTime
                                                      ? entry.inTime!
                                                      : entry.outTime!)
                                                  .period ==
                                              DayPeriod.am
                                      ? AppColors.parentBgColor
                                      : Colors.grey,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const Text("|",
                                  style: TextStyle(color: Colors.grey)),
                              Text(
                                AppStrings.pmText,
                                style: AppTextStyle.mediumNormalText.copyWith(
                                    color: (isInTime ? entry.inTime : entry.outTime) !=
                                              null &&
                                          (isInTime
                                                      ? entry.inTime!
                                                      : entry.outTime!)
                                                  .period ==
                                              DayPeriod.pm
                                      ? AppColors.parentBgColor
                                      : Colors.grey,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (!isInTime && entry.outTimeError != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          entry.outTimeError!,
                          style: AppTextStyle.mediumHeader.copyWith(
                            color: Colors.redAccent,
                            fontSize: 11,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

 Widget _buildShiftDropdown() {
  return GetBuilder<ShiftController>(
    id: ShiftController.shiftDropdownKey,
    builder: (shiftCtrl) {
      if (shiftCtrl.isShiftsLoading) {
        return const Center(
          child: CircularProgressIndicator(color: AppColors.parentBgColor),
        );
      }

      if (shiftCtrl.selectedShiftForRegularization == null &&
          shiftCtrl.availableShifts.isNotEmpty) {
        final currentShift = shiftCtrl.availableShifts
            .firstWhereOrNull((shift) => shift.isCurrent == true);

        if (currentShift != null) {
          shiftCtrl.selectedShiftForRegularization =
              currentShift.id?.toString();
          shiftCtrl.update([ShiftController.shiftDropdownKey]);
        } else if (shiftCtrl.availableShifts.length == 1) {
          final singleShift = shiftCtrl.availableShifts.first;
          shiftCtrl.selectedShiftForRegularization =
              singleShift.id?.toString();
          shiftCtrl.update([ShiftController.shiftDropdownKey]);
        }
      }

      final isDropdownDisabled = shiftCtrl.availableShifts.length == 1 &&
          shiftCtrl.selectedShiftForRegularization != null;

      String? shiftTiming;

      final selectedShift = shiftCtrl.availableShifts.firstWhereOrNull(
          (shift) => shift.id?.toString() == shiftCtrl.selectedShiftForRegularization,
      );

      if (selectedShift != null &&
          selectedShift.inTime != null &&
          selectedShift.outTime != null) {
        try {
          final selectedDate = DateTime.now();

          final startUtc = DateFormat("HH:mm:ss").parse(selectedShift.inTime!, true);
          final endUtc = DateFormat("HH:mm:ss").parse(selectedShift.outTime!, true);

          final startLocal = startUtc.toLocal();
          final endLocal = endUtc.toLocal();

          final formattedStart = DateFormat('hh:mm a').format(
            DateTime(selectedDate.year, selectedDate.month, selectedDate.day,
                startLocal.hour, startLocal.minute),
          );
          final formattedEnd = DateFormat('hh:mm a').format(
            DateTime(selectedDate.year, selectedDate.month, selectedDate.day,
                endLocal.hour, endLocal.minute),
          );

          shiftTiming = "$formattedStart - $formattedEnd";
        } catch (e) {
          debugPrint("Shift time parse error: $e");
        }
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Select Shift',
                style: AppTextStyle.largeHeader.copyWith(
                  fontSize: 14,
                  color: Colors.white,
                ),
              ),
              4.width,
              Text('*',
                    style: AppTextStyle.largeHeader.copyWith(color: Colors.red, fontSize: 16)),
            ],
          ),
          10.height,
          InkWell(
            onTap: isDropdownDisabled ? null : () {
              showModalBottomSheet(
                context: context,
                backgroundColor: Colors.transparent,
                isScrollControlled: true,
                builder: (BuildContext context) {
                  return Container(
                    decoration: BoxDecoration(
                      color: AppColors.bottomBarBackColor,
                      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        16.height,
                        Text(
                          'Select Shift',
                          style: AppTextStyle.mediumNormalText.copyWith(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.white,
                          ),
                        ),
                        Divider(color: AppColors.textGreyColor),
                        ListView.builder(
                          shrinkWrap: true,
                          itemCount: shiftCtrl.availableShifts.length,
                          itemBuilder: (context, index) {
                            final shift = shiftCtrl.availableShifts[index];
                            final isSelected = shift.id?.toString() == 
                                shiftCtrl.selectedShiftForRegularization;
                            return InkWell(
                              onTap: () {
                                shiftCtrl.selectedShiftForRegularization = 
                                    shift.id?.toString();
                                shiftCtrl.update([ShiftController.shiftDropdownKey]);
                                controller.validateFields();
                                for (int i = 0; i < adjustmentEntries.length; i++) {
                                  adjustmentEntries[i].outTimeError = 
                                      validateAdjustmentTimes(i);
                                }
                                adjustmentEntries.refresh();
                                updateSaveButtonState();
                                Navigator.pop(context);
                              },
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 16),
                                decoration: BoxDecoration(
                                  color: isSelected 
                                      ? AppColors.parentBgColor.withOpacity(0.2)
                                      : Colors.transparent,
                                  border: Border(
                                    bottom: BorderSide(
                                      color: AppColors.textGreyColor.withOpacity(0.3),
                                      width: 0.5,
                                    ),
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      shift.shiftType ?? 'Unknown',
                                      style: AppTextStyle.mediumNormalText.copyWith(
                                        color: isSelected 
                                            ? AppColors.parentBgColor
                                            : AppColors.white,
                                        fontWeight: isSelected 
                                            ? FontWeight.bold 
                                            : FontWeight.normal,
                                      ),
                                    ),
                                    if (isSelected)
                                      Icon(
                                        Icons.check,
                                        color: AppColors.parentBgColor,
                                        size: 20,
                                      ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                        20.height,
                      ],
                    ),
                  );
                },
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              decoration: BoxDecoration(
                color: AppColors.bottomBarBackColor,
                border: Border.all(color: AppColors.textGreyColor),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    shiftCtrl.selectedShiftForRegularization != null &&
                            shiftCtrl.availableShifts.any((shift) => 
                              shift.id?.toString() == shiftCtrl.selectedShiftForRegularization)
                        ? shiftCtrl.availableShifts
                            .firstWhere((shift) => 
                              shift.id?.toString() == shiftCtrl.selectedShiftForRegularization)
                            .shiftType ?? 'Unknown'
                        : 'Select Shift',
                    style: AppTextStyle.mediumNormalText.copyWith(
                      color: shiftCtrl.selectedShiftForRegularization != null
                          ? AppColors.white
                          : AppColors.textGreyColor,
                    ),
                  ),
                  Icon(
                    Icons.arrow_drop_down,
                    color: isDropdownDisabled
                        ? AppColors.textGreyColor.withOpacity(0.4)
                        : AppColors.white,
                  ),
                ],
              ),
            ),
          ),
          if (shiftTiming != null) ...[
            8.height,
            Text(
              "Shift Timing: $shiftTiming",
              style: AppTextStyle.mediumNormalText.copyWith(
                color: AppColors.parentBgColor,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      );
    },
  );
}
  Widget _buildTimePicker(
      String label, bool isStartTime, BuildContext context) {
    bool _isSelectedDateToday() {
      final selectedDate = calencontroller.selectedDate;
      final today = DateTime.now();
      return selectedDate.year == today.year &&
          selectedDate.month == today.month &&
          selectedDate.day == today.day;
    }

    TimeOfDay _getCurrentTimeOfDay() {
      final now = DateTime.now();
      return TimeOfDay(hour: now.hour, minute: now.minute);
    }

    bool _isEndTimeAfterCurrentTime(TimeOfDay endTime) {
      final currentTime = _getCurrentTimeOfDay();
      final endMinutes = endTime.hour * 60 + endTime.minute;
      final currentMinutes = currentTime.hour * 60 + currentTime.minute;
      return endMinutes > currentMinutes;
    }

    return Expanded(
      child: Padding(
        padding: EdgeInsets.only(
              right: isStartTime ? 8.0 : 0, left: isStartTime ? 0 : 8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                  Text(
                    label,
                    style: AppTextStyle.largeHeader.copyWith(
                      fontSize: 14,
                      color: Colors.white,
                    ),
                  ),
                4.width,
                  Text(
                    '*',
                    style: AppTextStyle.largeHeader.copyWith(
                      color: Colors.red,
                      fontSize: 16,
                    ),
                  ),
              ],
            ),
            10.height,
            GestureDetector(
              onTap: () async {
  final pickedTime = await controller.pickTime(
    isStartTime: isStartTime,
    context: context,
  );

  if (pickedTime != null) {
    if (!isStartTime) {
      final selectedDate = calencontroller.selectedDate;
      final now = DateTime.now();
      final isToday = selectedDate.year == now.year &&
          selectedDate.month == now.month &&
          selectedDate.day == now.day;

      final currentTime = TimeOfDay(hour: now.hour, minute: now.minute);
      final pickedMinutes = pickedTime.hour * 60 + pickedTime.minute;
      final currentMinutes = currentTime.hour * 60 + currentTime.minute;

      if (isToday && pickedMinutes > currentMinutes) {
        controller.endTime = currentTime;
      } else {
        controller.endTime = pickedTime;
      }
    } else {
      controller.startTime = pickedTime;
    }

    controller.validateFields();
    controller.update([controller.timePickerWidgetKey]);
    updateSaveButtonState();
  }
},
              child: GetBuilder<AttendanceRegularizationController>(
                id: controller.timePickerWidgetKey,
                builder: (controller) {
                  final selectedTime =
                      isStartTime ? controller.startTime : controller.endTime;
                  final errorMessage =
                      !isStartTime ? controller.errorMessage : '';
                  return Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            vertical: 10, horizontal: 12),
                        decoration: BoxDecoration(
                          color: AppColors.bottomBarBackColor,
                          border: Border.all(color: AppColors.textGreyColor),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              selectedTime != null
                                  ? selectedTime.format(context).split(" ")[0]
                                  : "--:--",
                              style: AppTextStyle.mediumNormalText.copyWith(
                                    fontSize: 16, color: AppColors.white),
                            ),
                            Row(
                              children: [
                                  Text(
                                    AppStrings.amText,
                                    style: AppTextStyle.mediumNormalText.copyWith(
                                      color: selectedTime != null &&
                                              selectedTime.period == DayPeriod.am
                                          ? AppColors.parentBgColor
                                          : Colors.grey,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                const Text("|",
                                    style: TextStyle(color: Colors.grey)),
                                  Text(
                                    AppStrings.pmText,
                                    style: AppTextStyle.mediumNormalText.copyWith(
                                      color: selectedTime != null &&
                                              selectedTime.period == DayPeriod.pm
                                          ? AppColors.parentBgColor
                                          : Colors.grey,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                       SizedBox(
                height: 18,  
                child: Text(
                  errorMessage.isNotEmpty ? errorMessage : "",
                     softWrap: true,
                   overflow: TextOverflow.visible,
                   maxLines: 2,
                       style: AppTextStyle.mediumHeader.copyWith(
                   color: errorMessage.isNotEmpty
                     ? Colors.redAccent
                       : Colors.transparent,
                       fontSize: 13,
                  ),
                     ),
                    ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}