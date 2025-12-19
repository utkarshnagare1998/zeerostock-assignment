import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/features/profile/controller/profile_controller.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/logger_service.dart';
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
import 'package:collection/collection.dart';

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

  final RxList<AttendanceAdjustmentEntry> adjustmentEntries =
      <AttendanceAdjustmentEntry>[].obs;

  void _patchLastAdjustmentOutTime() {
    if (adjustmentEntries.isNotEmpty && controller.endTime != null) {
      final lastEntry = adjustmentEntries.last;
      if (lastEntry.outTime == null) {
        lastEntry.outTime = controller.endTime;
        lastEntry.outTimeError =
            validateAdjustmentTimes(adjustmentEntries.length - 1);
        adjustmentEntries.refresh();
        updateSaveButtonState();
      }
    }
  }

  String formatTimeOfDay(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }

  void validateAllEntriesOnLoad() {
    for (int i = 0; i < adjustmentEntries.length; i++) {
      final entry = adjustmentEntries[i];

      if (entry.inTime != null && entry.outTime != null) {
        entry.outTimeError = validateAdjustmentTimes(i);
      }
      else if (i == adjustmentEntries.length - 1) {
        if (entry.inTime != null && entry.outTime == null) {
          entry.outTimeError =
              'End time is required (must be  ${formatTimeOfDay(controller.endTime!)})';
        } else if (entry.inTime == null && entry.outTime != null) {
          entry.inTimeError = 'In time is required';
        } else if (entry.inTime == null && entry.outTime == null) {
          entry.inTimeError = 'In time is required';
          entry.outTimeError =
              'End time is required (must be  ${formatTimeOfDay(controller.endTime!)})';
        }
      }

      controller.update(['adjustment_entry_$i']);
    }
    adjustmentEntries.refresh();
    updateSaveButtonState();
  }

  void _syncMainTimesFromAdjustments() {
    if (adjustmentEntries.isEmpty) return;

    final TimeOfDay? firstIn = adjustmentEntries
        .firstWhereOrNull(
          (entry) => entry.inTime != null,
        )
        ?.inTime;

    if (firstIn != null) {
      controller.startTime = firstIn;
    }

    controller.update([controller.timePickerWidgetKey]);
  }

  void _syncFirstEntryWithStartTime() {
    if (adjustmentEntries.isEmpty || controller.startTime == null) return;

    final firstEntry = adjustmentEntries.first;

    firstEntry.inTime = controller.startTime;
    firstEntry.inTimeError = null;

    if (firstEntry.outTime != null) {
      firstEntry.outTimeError = validateAdjustmentTimes(0);
    }

    adjustmentEntries.refresh();
    controller.update(['adjustment_entry_0']);
  }

  void _syncLastEntryWithEndTime() {
    if (adjustmentEntries.isEmpty || controller.endTime == null) return;

    final lastIndex = adjustmentEntries.length - 1;
    final lastEntry = adjustmentEntries[lastIndex];

    lastEntry.outTime = controller.endTime;
    lastEntry.outTimeError = validateAdjustmentTimes(lastIndex);
    adjustmentEntries.refresh();
    controller.update(['adjustment_entry_$lastIndex']);
  }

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
      } else {
        _prefillAdjustmentEntriesFromAttendance();
      }
      _syncMainTimesFromAdjustments();
      validateAllEntriesOnLoad();
    });
  }

  String? validateInTimeWithOutTime(int index) {
    final entry = adjustmentEntries[index];
    if (entry.inTime != null && entry.outTime != null) {
      final inMinutes = entry.inTime!.hour * 60 + entry.inTime!.minute;
      final outMinutes = entry.outTime!.hour * 60 + entry.outTime!.minute;

      if (inMinutes >= outMinutes) {
        return 'Start must be before End time';
      }
    }
    return null;
  }

bool canAddAdjustmentAfter(int index) {
  final entry = adjustmentEntries[index];
  if (entry.inTime == null || entry.outTime == null) {
    return false;
  }

  if (index < adjustmentEntries.length - 1) {
    final nextEntry = adjustmentEntries[index + 1];
    if (nextEntry.inTime != null) {
      final outMinutes = entry.outTime!.hour * 60 + entry.outTime!.minute;
      final nextInMinutes = nextEntry.inTime!.hour * 60 + nextEntry.inTime!.minute;
      
      final isOvernight = _isOvernightShift();
      if (isOvernight) {
        if (outMinutes == nextInMinutes && entry.outTime!.period == nextEntry.inTime!.period) {
          return false;
        }
      } else {
        if (outMinutes == nextInMinutes) {
          return false;
        }
      }
    }
  }

  return true;
}
bool _isOvernightShift() {
  final selectedShiftId = shiftController.selectedShiftForRegularization;
  if (selectedShiftId == null || selectedShiftId.isEmpty) return false;

  final selectedShift = shiftController.availableShifts.firstWhereOrNull(
    (shift) => shift.id?.toString() == selectedShiftId,
  );
  return selectedShift?.isOvernight ?? false;
}

  Map<String, TimeOfDay?> getTimeConstraintsForNewEntry(int afterIndex) {
    TimeOfDay? minTime;
    TimeOfDay? maxTime;

    if (afterIndex >= 0 && afterIndex < adjustmentEntries.length) {
      minTime = adjustmentEntries[afterIndex].outTime;
    }

    if (afterIndex + 1 < adjustmentEntries.length) {
      maxTime = adjustmentEntries[afterIndex + 1].inTime;
    }

    return {'minTime': minTime, 'maxTime': maxTime};
  }
  void _prefillAdjustmentEntriesFromAttendance() {
    final attendance = calencontroller.selectedDateAttendance;
    if (attendance == null) return;

    adjustmentEntries.clear();
    TimeOfDay? apiEndTime;
    if (attendance.workPeriods != null && attendance.workPeriods!.isNotEmpty) {
      DateTime? lastPunchOut;
      for (final p in attendance.workPeriods!) {
        if (p.punchOutTime != null) {
          if (lastPunchOut == null || p.punchOutTime!.isAfter(lastPunchOut)) {
            lastPunchOut = p.punchOutTime;
          }
        }
      }
      if (lastPunchOut != null) {
        final local = lastPunchOut.toLocal();
        apiEndTime = TimeOfDay(hour: local.hour, minute: local.minute);
      }
    }

    final List<Map<String, dynamic>> allEvents = [];
    bool isSameTime(DateTime a, DateTime b) {
      return a.year == b.year &&
          a.month == b.month &&
          a.day == b.day &&
          a.hour == b.hour &&
          a.minute == b.minute;
    }

    if (attendance.workPeriods != null) {
      for (final p in attendance.workPeriods!) {
        if (p.punchInTime != null) {
          allEvents.add({
            'time': p.punchInTime,
            'status': 'punch_in',
          });
        }
        if (p.punchOutTime != null) {
          allEvents.add({
            'time': p.punchOutTime,
            'status': 'punch_out',
          });
        }
      }
    }
    if (attendance.inTime != null) {
      allEvents.add({
        'time': attendance.inTime,
        'status': 'in',
      });
    }
    if (attendance.outTime != null) {
      allEvents.add({
        'time': attendance.outTime,
        'status': 'out',
      });
    }

    if (attendance.breaks != null) {
      for (final b in attendance.breaks!) {
        if (b.breakTime != null) {
          allEvents.add({
            'time': b.breakTime,
            'status': 'break',
          });
        }
        if (b.resumeTime != null) {
          allEvents.add({
            'time': b.resumeTime,
            'status': 'resume',
          });
        }
      }
    }

    if (allEvents.isEmpty) {
      return;
    }

    const priority = {
      'in': 1,
      'punch_in': 2,
      'resume': 3,
      'break': 4,
      'punch_out': 5,
      'out': 6,
    };

    allEvents.sort((a, b) {
      try {
        final DateTime timeA = DateTime.parse(a['time'].toString());
        final DateTime timeB = DateTime.parse(b['time'].toString());

        final cmp = timeA.compareTo(timeB);
        if (cmp != 0) return cmp;

        final statusA = a['status'].toString();
        final statusB = b['status'].toString();
        final pA = priority[statusA] ?? 999;
        final pB = priority[statusB] ?? 999;
        return pA.compareTo(pB);
      } catch (_) {
        return 0;
      }
    });

    final List<Map<String, dynamic>> dedupEvents = [];

    for (final event in allEvents) {
      try {
        final DateTime currentTime =
            DateTime.parse(event['time'].toString()).toLocal();
        final String currentStatus = event['status'].toString();

        if (dedupEvents.isEmpty) {
          dedupEvents.add(event);
          continue;
        }

        final Map<String, dynamic> last = dedupEvents.last;
        final DateTime lastTime =
            DateTime.parse(last['time'].toString()).toLocal();
        final String lastStatus = last['status'].toString();

        if (isSameTime(currentTime, lastTime)) {
          if ((lastStatus == 'in' && currentStatus == 'punch_in') ||
              (lastStatus == 'punch_in' && currentStatus == 'in')) {
            last['status'] = 'punch_in';
            continue;
          }

          if ((lastStatus == 'out' && currentStatus == 'punch_out') ||
              (lastStatus == 'punch_out' && currentStatus == 'out')) {
            last['status'] = 'punch_out';
            continue;
          }

          if (lastStatus == currentStatus) {
            continue;
          }

          dedupEvents.add(event);
        } else {
          dedupEvents.add(event);
        }
      } catch (e) {
        continue;
      }
    }

    TimeOfDay? currentPunchIn;

    for (final e in dedupEvents) {
      try {
        final DateTime eventTime =
            DateTime.parse(e['time'].toString()).toLocal();
        final status = e['status'].toString();
        final timeOfDay =
            TimeOfDay(hour: eventTime.hour, minute: eventTime.minute);

        if (status == 'in' || status == 'punch_in' || status == 'resume') {
          if (currentPunchIn != null) {
            adjustmentEntries.add(
              AttendanceAdjustmentEntry(
                inTime: currentPunchIn,
                outTime: timeOfDay,
              ),
            );
          }
          currentPunchIn = timeOfDay;
        }
        else if (status == 'break' ||
            status == 'punch_out' ||
            status == 'out') {
          if (currentPunchIn != null) {
            adjustmentEntries.add(
              AttendanceAdjustmentEntry(
                inTime: currentPunchIn,
                outTime: timeOfDay,
              ),
            );
            currentPunchIn = null;
          }
        }
      } catch (e) {
        LoggerService.log('Error building adjustment entries: $e');
        continue;
      }
    }

    if (currentPunchIn != null) {
      final now = DateTime.now();
      final selectedDate = calencontroller.selectedDate;
      final isToday = selectedDate.year == now.year &&
          selectedDate.month == now.month &&
          selectedDate.day == now.day;

      TimeOfDay? endTime;
      if (isToday) {
        endTime = TimeOfDay(hour: now.hour, minute: now.minute);
      }

      if (currentPunchIn != null) {
        adjustmentEntries.add(
          AttendanceAdjustmentEntry(
            inTime: currentPunchIn,
            outTime: null,
          ),
        );
      }
    }
    if (adjustmentEntries.isNotEmpty) {
      controller.startTime = adjustmentEntries.first.inTime;
      controller.endTime = apiEndTime;
      controller.update([controller.timePickerWidgetKey]);
      adjustmentEntries.refresh();
      updateSaveButtonState();
      validateAllEntriesOnLoad();
    }

  }

  void _populateFormWithEditData() {
    final editData = widget.editData!;

    controller.reasonControllerr.text = editData.reason ?? '';
    adjustmentEntries.clear();
    if (editData.logs != null && editData.logs!.isNotEmpty) {

      for (var log in editData.logs!) {
        TimeOfDay? inTime;
        TimeOfDay? outTime;

        if (log.inTime != null && log.inTime!.isNotEmpty) {
          try {
            final parsedIn = DateTime.parse(log.inTime!);
            inTime = TimeOfDay(hour: parsedIn.hour, minute: parsedIn.minute);
          } catch (e) {
            try {
              inTime = _parseTimeString(
                  DateTimeConversion.formatTimeStringWithIST(log.inTime!));
            } catch (e2) {
            }
          }
        }

        if (log.outTime != null && log.outTime!.isNotEmpty) {
          try {
            final parsedOut = DateTime.parse(log.outTime!);
            outTime = TimeOfDay(hour: parsedOut.hour, minute: parsedOut.minute);
          } catch (e) {
            try {
              outTime = _parseTimeString(
                  DateTimeConversion.formatTimeStringWithIST(log.outTime!));
            } catch (e2) {
            }
          }
        }

        if (inTime != null || outTime != null) {
          adjustmentEntries.add(
            AttendanceAdjustmentEntry(
              inTime: inTime,
              outTime: outTime,
            ),
          );
        } else {
        }
      }
    }

    if (adjustmentEntries.isEmpty) {
      TimeOfDay? parsedIn;
      TimeOfDay? parsedOut;

      if (editData.inTime != null && editData.inTime!.isNotEmpty) {
        try {
          final parsed = DateTime.parse(editData.inTime!);
          parsedIn = TimeOfDay(hour: parsed.hour, minute: parsed.minute);
        } catch (e) {
          try {
            parsedIn = _parseTimeString(
                DateTimeConversion.formatTimeStringWithIST(editData.inTime!));
          } catch (e2) {
          }
        }
      }

      if (editData.outTime != null && editData.outTime!.isNotEmpty) {
        try {
          final parsed = DateTime.parse(editData.outTime!);
          parsedOut = TimeOfDay(hour: parsed.hour, minute: parsed.minute);
        } catch (e) {
          try {
            parsedOut = _parseTimeString(
                DateTimeConversion.formatTimeStringWithIST(editData.outTime!));
          } catch (e2) {
          }
        }
      }

      if (parsedIn != null || parsedOut != null) {
        adjustmentEntries.add(
          AttendanceAdjustmentEntry(
            inTime: parsedIn,
            outTime: parsedOut,
          ),
        );
      }
    }
    if (adjustmentEntries.isNotEmpty) {
      controller.startTime = adjustmentEntries.first.inTime;
      final lastOutTime = adjustmentEntries.last.outTime;
      if (lastOutTime != null) {
        controller.endTime = lastOutTime;
      } else {
        if (editData.outTime != null && editData.outTime!.isNotEmpty) {
          try {
            try {
              final parsed = DateTime.parse(editData.outTime!);
              controller.endTime =
                  TimeOfDay(hour: parsed.hour, minute: parsed.minute);
            } catch (e) {
              final parsedOut = _parseTimeString(
                  DateTimeConversion.formatTimeStringWithIST(
                      editData.outTime!));
              if (parsedOut != null) {
                controller.endTime = parsedOut;
              }
            }
          } catch (e) {
          }
        }
      }
    } else {
      if (editData.inTime != null && editData.inTime!.isNotEmpty) {
        try {
          try {
            final parsed = DateTime.parse(editData.inTime!);
            controller.startTime =
                TimeOfDay(hour: parsed.hour, minute: parsed.minute);
          } catch (e) {
            final parsedIn = _parseTimeString(
                DateTimeConversion.formatTimeStringWithIST(editData.inTime!));
            controller.startTime = parsedIn ?? controller.startTime;
          }
        } catch (e) {
        }
      }
      if (editData.outTime != null && editData.outTime!.isNotEmpty) {
        try {
          try {
            final parsed = DateTime.parse(editData.outTime!);
            controller.endTime =
                TimeOfDay(hour: parsed.hour, minute: parsed.minute);
          } catch (e) {
            final parsedOut = _parseTimeString(
                DateTimeConversion.formatTimeStringWithIST(editData.outTime!));
            controller.endTime = parsedOut ?? controller.endTime;
          }
        } catch (e) {
        }
      }
    }

    if (editData.shiftId != null && editData.shiftId!.isNotEmpty) {
      final shiftExists = shiftController.availableShifts
          .any((shift) => shift.id?.toString() == editData.shiftId);

      if (shiftExists) {
        shiftController.updateShiftForRegularization(editData.shiftId);
      } else {
        shiftController.updateShiftForRegularization(null);
      }
    }

    adjustmentEntries.refresh();
    controller.update([controller.timePickerWidgetKey]);
    updateSaveButtonState();
    validateAllEntriesOnLoad();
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
    final attendanceAdjustmentEntry = (regularizetion?.configuration != null &&
        regularizetion!.configuration!.attendanceAdjustmentAllowed == true);

    final reasonFilled = !isRegularizationEnabled ||
        controller.reasonControllerr.text.trim().isNotEmpty;
    final shiftSelected =
        shiftController.selectedShiftForRegularization != null &&
            shiftController.selectedShiftForRegularization!.isNotEmpty;

    final noTimeError = controller.errorMessage.isEmpty;

    bool allAdjustmentsValid = true;

    if (attendanceAdjustmentEntry) {
      if (adjustmentEntries.isNotEmpty) {
        for (var entry in adjustmentEntries) {
          if (entry.inTime == null || entry.outTime == null) {
            allAdjustmentsValid = false;
            break;
          }
          if ((entry.inTimeError != null && entry.inTimeError!.isNotEmpty) ||
              (entry.outTimeError != null && entry.outTimeError!.isNotEmpty)) {
            allAdjustmentsValid = false;
            break;
          }
        }
      } else {
        allAdjustmentsValid =
            (controller.startTime != null && controller.endTime != null);
      }
    } else {
      allAdjustmentsValid =
          (controller.startTime != null && controller.endTime != null);
    }

    return reasonFilled && shiftSelected && allAdjustmentsValid && noTimeError;
  }

  void clearErrors() {
    for (int i = 0; i < adjustmentEntries.length; i++) {
      final entry = adjustmentEntries[i];

      if (entry.inTime != null && entry.outTime != null) {
        final error = validateAdjustmentTimes(i);
        entry.outTimeError = error;
      } else {
        entry.inTimeError = null;
        entry.outTimeError = null;
      }

      controller.update(['adjustment_entry_$i']);
    }
  }

  void updateSaveButtonState() {
    controller.isSaveButtonEnable = isSaveButtonEnabled;
    controller.update([controller.timePickerWidgetKey]);
  }
  void addAdjustmentEntry() {
  adjustmentEntries.add(AttendanceAdjustmentEntry());
  adjustmentEntries.refresh();
  
  _syncFirstEntryWithStartTime();
  
  _syncLastEntryWithEndTime();
  
  updateSaveButtonState();
}

void addAdjustmentEntryAfter(int index) {
  final constraints = getTimeConstraintsForNewEntry(index);
  final newEntry = AttendanceAdjustmentEntry(
    inTime: constraints['minTime'],
    outTime: null,
  );
  adjustmentEntries.insert(index + 1, newEntry);
  adjustmentEntries.refresh();

  _syncFirstEntryWithStartTime();
  _syncLastEntryWithEndTime();
    validateAllEntriesOnLoad();
  
  updateSaveButtonState();
}

  void removeAdjustmentEntry(int index) {
    adjustmentEntries.removeAt(index);
    adjustmentEntries.refresh();
    _syncMainTimesFromAdjustments();
    updateSaveButtonState();
  }

String? validateAdjustmentTimes(int index) {
  final entry = adjustmentEntries[index];
  if (entry.inTime == null || entry.outTime == null) {
    return null; 
  }
  final inMinutes = entry.inTime!.hour * 60 + entry.inTime!.minute;
  final outMinutes = entry.outTime!.hour * 60 + entry.outTime!.minute;

  final selectedShiftId = shiftController.selectedShiftForRegularization;
  if (selectedShiftId == null || selectedShiftId.isEmpty) {
    return null;
  }

  final selectedShift = shiftController.availableShifts.firstWhereOrNull(
    (shift) => shift.id?.toString() == selectedShiftId,
  );

  if (selectedShift == null) {
    return null;
  }

  final isOvernight = selectedShift.isOvernight ?? false;
  final selectedDate = calencontroller.selectedDate;
  final now = DateTime.now();
  final isToday = selectedDate.year == now.year &&
      selectedDate.month == now.month &&
      selectedDate.day == now.day;

  bool isValidOvernightTransition(TimeOfDay inTime, TimeOfDay outTime) {
    return inTime.period == DayPeriod.pm && outTime.period == DayPeriod.am;
  }
  if (isOvernight) {
    if (isValidOvernightTransition(entry.inTime!, entry.outTime!)) {
    } else if (entry.inTime!.period == entry.outTime!.period) {
      if (outMinutes <= inMinutes) {
        return 'End time must be after Start time';
      }
    } else {
      return 'End time must be after Start time';
    }
  } else {
    if (outMinutes <= inMinutes) {
      return 'End time must be after Start time';
    }
  }

  if (isToday) {
    final currentMinutes = now.hour * 60 + now.minute;

    if (!isOvernight) {
      if (inMinutes > currentMinutes) {
        return 'Start time cannot be in the future for today';
      }
      if (outMinutes > currentMinutes) {
        return 'End time cannot be in the future for today';
      }
    } else {
      if (entry.inTime!.period == DayPeriod.pm &&
          TimeOfDay.now().period == DayPeriod.pm &&
          inMinutes > currentMinutes) {
        return 'Start time cannot be in the future for today';
      }
    }
  }
if (index > 0) {
  final prevEntry = adjustmentEntries[index - 1];
  if (prevEntry.outTime != null) {
    final prevOutMinutes = prevEntry.outTime!.hour * 60 + prevEntry.outTime!.minute;

    if (isOvernight) {
      final timesMatch = (inMinutes == prevOutMinutes && 
                         entry.inTime!.period == prevEntry.outTime!.period);
      
      if (!timesMatch) {
        if (isValidOvernightTransition(prevEntry.outTime!, entry.inTime!)) {
          if (inMinutes != prevOutMinutes) {
            return 'Start time must be equal to ${formatTimeOfDay(prevEntry.outTime!)}';
          }
        } else {
          return 'Start time must be equal to ${formatTimeOfDay(prevEntry.outTime!)}';
        }
      }
    } else {
      if (inMinutes < prevOutMinutes) {
        return 'Start time must be equal to or after previous end time';
      }
    }
  }
}

  if (index < adjustmentEntries.length - 1) {
    final nextEntry = adjustmentEntries[index + 1];
    if (nextEntry.inTime != null) {
      final nextInMinutes = nextEntry.inTime!.hour * 60 + nextEntry.inTime!.minute;

      if (isOvernight) {
        if (isValidOvernightTransition(entry.outTime!, nextEntry.inTime!)) {
        } else if (entry.outTime!.period == nextEntry.inTime!.period) {
          if (outMinutes > nextInMinutes) {
            return 'End time must be equal to or before next start time';
          }
        } else {
          return 'End time must be equal to or before next start time';
        }
      } else {
        if (outMinutes > nextInMinutes) {
          return 'End time must be equal to or before next start time';
        }
      }
    }
  }

  if (index == adjustmentEntries.length - 1 && controller.endTime != null) {
    final endMinutes = controller.endTime!.hour * 60 + controller.endTime!.minute;

    if (isOvernight) {
      if (entry.outTime!.period == controller.endTime!.period) {
        if (outMinutes != endMinutes) {
          return 'End time must be same as ${formatTimeOfDay(controller.endTime!)}';
        }
      } else {
        return 'End time must be same as ${formatTimeOfDay(controller.endTime!)}';
      }
    } else {
      if (outMinutes != endMinutes) {
        return 'End time must be same as ${formatTimeOfDay(controller.endTime!)}';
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
                      return Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          'Total Duration: $totalHours',
                          style: AppTextStyle.mediumNormalText.copyWith(
                            color: AppColors.parentBgColor,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
                10.height,
                if (attendanceAdjustmentEntry) ...[
                  Obx(() {
                    return Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Text(
                              'Attendance Adjustment',
                              style: AppTextStyle.mediumNormalText.copyWith(
                                color: AppColors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            10.width,
                            InkWell(
                              onTap: () => addAdjustmentEntry(),
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  color: Colors.green,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.add,
                                  color: Colors.white,
                                  size: 16,
                                ),
                              ),
                            ),
                          ],
                        ),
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
                ],
                15.height,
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
                                        final List<Map<String, String>>
                                            logPayload = [];

                                        for (final entry in adjustmentEntries) {
                                          if (entry.inTime != null &&
                                              entry.outTime != null) {
                                            logPayload.add({
                                              'in_time': controller
                                                  .formatTimeOfDayToUTC(
                                                      entry.inTime),
                                              'out_time': controller
                                                  .formatTimeOfDayToUTC(
                                                      entry.outTime),
                                            });
                                          }
                                        }

                                        if (logPayload.isNotEmpty) {
                                          controller.startTime =
                                              adjustmentEntries.first.inTime;
                                          controller.endTime =
                                              adjustmentEntries.last.outTime;
                                        }

                                        if (widget.isEditMode &&
                                            widget.editData != null) {
                                          controller
                                              .updateRegularizationRequest(
                                            regularizationId:
                                                widget.editData!.id!,
                                            date: DateTimeConversion
                                                .formatHeaderDate(
                                              calencontroller.selectedDate,
                                            ),
                                            shiftId: shiftController
                                                .getSelectedShiftId(),
                                            adjustmentTimes: logPayload,
                                          );
                                        } else {
                                          controller.regularizationRequest(
                                            DateTimeConversion.formatHeaderDate(
                                              calencontroller.selectedDate,
                                            ),
                                            shiftId: shiftController
                                                .getSelectedShiftId(),
                                            adjustmentTimes: logPayload,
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
    return GetBuilder<AttendanceRegularizationController>(
        id: 'adjustment_entry_$index',
        builder: (ctrl) {
          if (index >= adjustmentEntries.length) {
            return const SizedBox.shrink();
          }

          final entry = adjustmentEntries[index];
          final canAddAfter = canAddAdjustmentAfter(index);

          return Container(
          margin: EdgeInsets.only(bottom: index == adjustmentEntries.length - 1 ? 0 : 10), 
            decoration: BoxDecoration(
              color: AppColors.bottomBarBackColor,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildAdjustmentTimePicker(index, true, context),
                    _buildAdjustmentTimePicker(index, false, context),
                    5.width,
                    Padding(
                      padding: const EdgeInsets.only(top: 11),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Opacity(
                            opacity: canAddAfter ? 1.0 : 0.4,
                            child: InkWell(
                              onTap: canAddAfter
                                  ? () => addAdjustmentEntryAfter(index)
                                  : null,
                              borderRadius: BorderRadius.circular(20),
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color:
                                      canAddAfter ? Colors.green : Colors.grey,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.add,
                                  color: Colors.white,
                                  size: 16,
                                ),
                              ),
                            ),
                          ),
                          8.width,
                          InkWell(
                            onTap: () => removeAdjustmentEntry(index),
                            borderRadius: BorderRadius.circular(20),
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
                    ),
                  ],
                ),
              ],
            ),
          );
        });
  }

  Widget _buildAdjustmentTimePicker(
      int index, bool isInTime, BuildContext context) {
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

    bool _isOvernightShift() {
      final selectedShiftId = shiftController.selectedShiftForRegularization;
      if (selectedShiftId == null || selectedShiftId.isEmpty) return false;

      final selectedShift = shiftController.availableShifts.firstWhereOrNull(
        (shift) => shift.id?.toString() == selectedShiftId,
      );
      return selectedShift?.isOvernight ?? false;
    }

    return GetBuilder<AttendanceRegularizationController>(
      id: 'adjustment_entry_$index',
      builder: (ctrl) {
        if (index >= adjustmentEntries.length) {
          return const SizedBox.shrink();
        }

        final entry = adjustmentEntries[index];
        final isLastEntry = index == adjustmentEntries.length - 1;

        final showRequiredError = isLastEntry &&
            ((isInTime && entry.inTime == null) ||
                (!isInTime && entry.outTime == null));

        return Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () async {
                  final currentTime = isInTime
                      ? (entry.inTime ?? TimeOfDay.now())
                      : (entry.outTime ?? TimeOfDay.now());

                  final TimeOfDay? picked = await showTimePicker(
                    context: context,
                    initialTime: currentTime,
                    builder: (BuildContext context, Widget? child) {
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

                  if (picked != null) {
                    final isOvernight = _isOvernightShift();

                    if (isInTime && index == 0 ) {
                      if (controller.startTime == null) {
                        adjustmentEntries[index].inTime = picked;
                        adjustmentEntries[index].inTimeError = null;
                        controller.startTime = picked;
                        controller.update([controller.timePickerWidgetKey]);
                      } else {
                        final startMinutes = controller.startTime!.hour * 60 +
                            controller.startTime!.minute;
                        final pickedMinutes = picked.hour * 60 + picked.minute;

                        if (pickedMinutes != startMinutes) {
                          adjustmentEntries[index].inTime = picked;
                          adjustmentEntries[index].inTimeError =
                              'Start time must be same as ${formatTimeOfDay(controller.startTime!)}';

                          for (int i = 0; i < adjustmentEntries.length; i++) {
                            if (adjustmentEntries[i].inTime != null &&
                                adjustmentEntries[i].outTime != null) {
                              adjustmentEntries[i].outTimeError =
                                  validateAdjustmentTimes(i);
                            }
                            controller.update(['adjustment_entry_$i']);
                          }

                          updateSaveButtonState();
                          return;
                        } else {
                          adjustmentEntries[index].inTimeError = null;
                          adjustmentEntries[index].inTime = picked;
                        }
                      }
                      if (adjustmentEntries[index].outTime != null) {
                        final inMinutes = picked.hour * 60 + picked.minute;
                        final outMinutes =
                            adjustmentEntries[index].outTime!.hour * 60 +
                                adjustmentEntries[index].outTime!.minute;

                        final isOvernight = _isOvernightShift();

                        if (!isOvernight && inMinutes >= outMinutes) {
                          adjustmentEntries[index].inTimeError =
                              'Start must be before End time';
                          controller.update(['adjustment_entry_$index']);
                          adjustmentEntries.refresh();
                          updateSaveButtonState();
                          return;
                        }
                      }
                    }

                    if (!isInTime && index == adjustmentEntries.length - 1) {
                      if (controller.endTime == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Please select end time first'),
                            backgroundColor: Colors.red,
                            duration: Duration(seconds: 2),
                          ),
                        );
                        return;
                      }

                      final endMinutes = controller.endTime!.hour * 60 +
                          controller.endTime!.minute;
                      final pickedMinutes = picked.hour * 60 + picked.minute;

                      if (pickedMinutes != endMinutes) {
                        adjustmentEntries[index].outTime = picked;
                        adjustmentEntries[index].outTimeError =
                            'End time must be equal to ${formatTimeOfDay(controller.endTime!)}';

                        for (int i = 0; i < adjustmentEntries.length; i++) {
                          if (adjustmentEntries[i].inTime != null &&
                              adjustmentEntries[i].outTime != null) {
                            adjustmentEntries[i].outTimeError =
                                validateAdjustmentTimes(i);
                          }
                          controller.update(['adjustment_entry_$i']);
                        }
                        updateSaveButtonState();
                        return;
                      } else {
                        adjustmentEntries[index].outTimeError = null;
                        adjustmentEntries[index].outTime = picked;
                      }
                    }

                    if (isInTime && index > 0) {
                      final prevEntry = adjustmentEntries[index - 1];
                      if (prevEntry.outTime != null) {
                        final prevOutMinutes = prevEntry.outTime!.hour * 60 +
                            prevEntry.outTime!.minute;
                        final pickedMinutes = picked.hour * 60 + picked.minute;

                        if (!isOvernight && pickedMinutes < prevOutMinutes) {
                          adjustmentEntries[index].inTime = picked;
                          adjustmentEntries[index].inTimeError =
                              'Start must be equal to or after ${formatTimeOfDay(prevEntry.outTime!)}';
                          if (index < adjustmentEntries.length - 1) {
                            final nextEntry = adjustmentEntries[index + 1];
                            if (nextEntry.inTime != null) {
                              adjustmentEntries[index - 1].outTimeError =
                                  'End time must be equal to or before ${formatTimeOfDay(nextEntry.inTime!)}';
                            }
                          }

                          if (adjustmentEntries[index].outTime != null) {
                            adjustmentEntries[index].outTimeError =
                                validateAdjustmentTimes(index);
                          }

                          controller.update(['adjustment_entry_$index']);
                          controller.update(['adjustment_entry_${index - 1}']);
                          updateSaveButtonState();
                          return;
                        } else {
                          adjustmentEntries[index].inTimeError = null;
                          adjustmentEntries[index - 1].outTimeError =
                              validateAdjustmentTimes(index - 1);
                          controller.update(['adjustment_entry_${index - 1}']);
                        }
                      }

                      if (index < adjustmentEntries.length - 1) {
                        final nextEntry = adjustmentEntries[index + 1];
                        if (nextEntry.inTime != null) {
                          final nextInMinutes = nextEntry.inTime!.hour * 60 +
                              nextEntry.inTime!.minute;
                          final pickedMinutes =
                              picked.hour * 60 + picked.minute;

                          if (!isOvernight && pickedMinutes > nextInMinutes) {
                            adjustmentEntries[index].inTime = picked;
                            adjustmentEntries[index].inTimeError =
                                'Start must be before ${formatTimeOfDay(nextEntry.inTime!)}';
                            controller.update(['adjustment_entry_$index']);
                            updateSaveButtonState();
                            return;
                          }
                        }
                      }
                    }

                    if (!isInTime && index < adjustmentEntries.length - 1) {
                      final nextEntry = adjustmentEntries[index + 1];
                      if (nextEntry.inTime != null) {
                        final nextInMinutes = nextEntry.inTime!.hour * 60 +
                            nextEntry.inTime!.minute;
                        final pickedMinutes = picked.hour * 60 + picked.minute;

                        if (!isOvernight && pickedMinutes > nextInMinutes) {
                          adjustmentEntries[index].outTime = picked;
                          adjustmentEntries[index].outTimeError =
                              'End time must be equal to or before ${formatTimeOfDay(nextEntry.inTime!)}';

                          adjustmentEntries[index + 1].inTimeError =
                              'Start time must be equal to or after ${formatTimeOfDay(picked)}';

                          controller.update(['adjustment_entry_$index']);
                          controller.update(['adjustment_entry_${index + 1}']);
                          updateSaveButtonState();
                          return;
                        } else {
                          if (isOvernight || pickedMinutes <= nextInMinutes) {
                            adjustmentEntries[index].outTimeError = null;
                            adjustmentEntries[index + 1].inTimeError = null;
                            controller
                                .update(['adjustment_entry_${index + 1}']);
                          }
                        }
                      }
                    }

                    if (!isInTime && _isSelectedDateToday()) {
                      final currentMinutes = _getCurrentTimeOfDay().hour * 60 +
                          _getCurrentTimeOfDay().minute;
                      final pickedMinutes = picked.hour * 60 + picked.minute;

                      if (pickedMinutes > currentMinutes) {
                        adjustmentEntries[index].outTime =
                            _getCurrentTimeOfDay();
                      } else {
                        adjustmentEntries[index].outTime = picked;
                      }
                    } else {
                      if (isInTime) {
                        adjustmentEntries[index].inTime = picked;
                        adjustmentEntries[index].inTimeError = null;

                        if (index == 0) {
                          controller.startTime = picked;
                          controller.update([controller.timePickerWidgetKey]);
                        }
                      } else {
                        adjustmentEntries[index].outTime = picked;

                        if (adjustmentEntries[index].inTime != null) {
                          final inMinutes =
                              adjustmentEntries[index].inTime!.hour * 60 +
                                  adjustmentEntries[index].inTime!.minute;
                          final outMinutes = picked.hour * 60 + picked.minute;

                          final isLastEntry =
                              index == adjustmentEntries.length - 1;

                          if (!isOvernight &&
                              !isLastEntry &&
                              outMinutes <= inMinutes) {
                            adjustmentEntries[index].outTimeError =
                                'End time must be after Start time';
                          } else {
                            adjustmentEntries[index].outTimeError = null;
                          }
                        }

                        if (index == adjustmentEntries.length - 1) {
                          controller.endTime = picked;
                          controller.update([controller.timePickerWidgetKey]);
                        }
                      }
                    }

                    if (!isInTime) {
                      final validationError = validateAdjustmentTimes(index);
                      if (validationError != null &&
                          validationError.isNotEmpty) {
                        if (adjustmentEntries[index].outTimeError == null ||
                            !adjustmentEntries[index].outTimeError!.contains(
                                'End time must be after Start time')) {
                          adjustmentEntries[index].outTimeError =
                              validationError;
                        }
                      }
                    } else {
                      if (adjustmentEntries[index].outTime != null) {
                        final validationError = validateAdjustmentTimes(index);
                        if (validationError != null &&
                            validationError.isNotEmpty) {
                          adjustmentEntries[index].outTimeError =
                              validationError;
                        }
                      }
                    }

                    if (isInTime) {
                      if (index > 0 &&
                          adjustmentEntries[index - 1].outTime != null) {
                        adjustmentEntries[index - 1].outTimeError =
                            validateAdjustmentTimes(index - 1);
                        controller.update(['adjustment_entry_${index - 1}']);
                      }
                    } else {
                      if (index < adjustmentEntries.length - 1) {
                        if (adjustmentEntries[index + 1].outTime != null) {
                          adjustmentEntries[index + 1].outTimeError =
                              validateAdjustmentTimes(index + 1);
                          controller.update(['adjustment_entry_${index + 1}']);
                        }
                      }
                    }
                    for (int i = 0; i < adjustmentEntries.length; i++) {
                      if (i == index) continue; 

                      if (adjustmentEntries[i].inTime != null &&
                          adjustmentEntries[i].outTime != null) {
                        final validationError = validateAdjustmentTimes(i);
                        adjustmentEntries[i].outTimeError = validationError;
                        controller.update(['adjustment_entry_$i']);
                      }
                    }

                    controller.update(['adjustment_entry_$index']);
                    adjustmentEntries.refresh();
                    updateSaveButtonState();
                  }
                },
                child: Padding(
                  padding: EdgeInsets.only(right: isInTime ? 5 : 0),
                  child: Container(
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
                ),
              ),
              if ((isInTime && entry.inTimeError != null) ||
                  (!isInTime && entry.outTimeError != null) ||
                  showRequiredError)
                Padding(
                  padding: const EdgeInsets.only(top: 6, right: 5),
                  child: Text(
                    isInTime
                        ? (entry.inTimeError ??
                            (showRequiredError ? 'Start time is required' : ''))
                        : (entry.outTimeError ??
                            (showRequiredError ? 'End time is required' : '')),
                    style: AppTextStyle.mediumHeader.copyWith(
                      color: Colors.redAccent,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.visible,
                  ),
                ),
            ],
          ),
        );
      },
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
                  if (isStartTime) {
                    controller.startTime = pickedTime;
                    _syncFirstEntryWithStartTime();
                  } else {
                    final selectedDate = calencontroller.selectedDate;
                    final now = DateTime.now();
                    final isToday = selectedDate.year == now.year &&
                        selectedDate.month == now.month &&
                        selectedDate.day == now.day;

      final currentTime = TimeOfDay(hour: now.hour, minute: now.minute);
      final pickedMinutes = pickedTime.hour * 60 + pickedTime.minute;
      final currentMinutes = currentTime.hour * 60 + currentTime.minute;

                    final TimeOfDay finalEndTime;
                    if (isToday && pickedMinutes > currentMinutes) {
                      finalEndTime = currentTime;
                    } else {
                      finalEndTime = pickedTime;
                    }

                    controller.endTime = finalEndTime;
                    _syncLastEntryWithEndTime();
                  }
                  for (int i = 0; i < adjustmentEntries.length; i++) {
                    if (adjustmentEntries[i].inTime != null &&
                        adjustmentEntries[i].outTime != null) {
                      adjustmentEntries[i].outTimeError =
                          validateAdjustmentTimes(i);
                      controller.update(['adjustment_entry_$i']);
                    }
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