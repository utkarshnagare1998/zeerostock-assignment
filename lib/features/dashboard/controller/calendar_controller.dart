import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import '../model/shift_response_model.dart';
import './shift_controller.dart';
import '../model/attendance_regularizetion_configration_model.dart';
import '../../../utils/logger_service.dart';

import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../model/attendance_response_model.dart';
import '../repo/dashboard_repo.dart';
import '../widget/month_year_picker_dialog_widget.dart';
import 'dashboard_controller.dart';

class CalendarController extends GetxController {
  // Keys for rebuilding specific widgets
  final String calendarWidgetKey = "calendarWidget";
  final TextEditingController dateController = TextEditingController();

  // Current date
  late DateTime selectedDate;
  late DateTime focusedDate;
  late List<DateTime> visibleDates;

  // Track the current month and year for API calls
  late String currentApiMonth;
  late String currentApiYear;

  // For navigation
  late PageController pageController;

  Map<String, AttendenaceResponseModel> _attendanceDataCache = {};
  AttendenaceResponseModel? get attendanceResponse => _getCurrentMonthAttendance();

  // Public getter for attendance data cache
  AttendenaceResponseModel? getAttendanceDataForMonth(String monthKey) {
    return _attendanceDataCache[monthKey];
  }

  List<dynamic> attendances = [];

  @override
  void onInit() {
    super.onInit();
    final now = DateTime.now();
    selectedDate = now;
    focusedDate = now;

    // Initialize the current API month and year
    currentApiMonth = now.month.toString().padLeft(2, '0');
    currentApiYear = now.year.toString();

    pageController = PageController(initialPage: 0);
    _generateVisibleDates();
    getAttendanceData();
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }

  void _generateVisibleDates() {
    final DateTime startOfWeek = _findFirstDateOfTheWeek(focusedDate);
    visibleDates =
        List.generate(7, (index) => startOfWeek.add(Duration(days: index)));

    // Check if month has changed and update API call if needed
    _checkAndUpdateMonthData();

    update([calendarWidgetKey]);
  }

  /// updating attendance (like punch-out)
  void refreshAttendanceForDate(DateTime date) {
    _selectedDateAttendance = getAttendanceForDate(date);
    update([calendarWidgetKey]);
  }

  AttendenaceResponseModel? _getCurrentMonthAttendance() {
    String key = "${currentApiYear}-${currentApiMonth}";
    return _attendanceDataCache[key];
  }

  // Check if the month or year has changed and update data if needed
  void _checkAndUpdateMonthData() {
    String newMonth = focusedDate.month.toString().padLeft(2, '0');
    String newYear = focusedDate.year.toString();

    // If month or year has changed, fetch new data
    if (newMonth != currentApiMonth || newYear != currentApiYear) {
      currentApiMonth = newMonth;
      currentApiYear = newYear;
      getAttendanceData();
    }
    _checkAndFetchAdjacentMonthsData();
  }

  void _checkAndFetchAdjacentMonthsData() {
    Set<String> monthsNeeded = {};

    for (DateTime date in visibleDates) {
      String monthKey = "${date.year}-${date.month.toString().padLeft(2, '0')}";
      monthsNeeded.add(monthKey);
    }

    for (String monthKey in monthsNeeded) {
      if (!_attendanceDataCache.containsKey(monthKey)) {
        List<String> parts = monthKey.split('-');
        String year = parts[0];
        String month = parts[1];
        fetchAttendanceForMonth(month, year);
      }
    }
  }

  DateTime _findFirstDateOfTheWeek(DateTime date) {
    return date.subtract(Duration(days: date.weekday % 7));
  }

  // Select a date
  Future<void> selectDate(DateTime date) async {
    selectedDate = date;
    updateDateField();
    
    debugPrintAttendanceForDate(date);
    
    final String month = date.month.toString().padLeft(2, '0');
    final String year = date.year.toString();
    final String monthKey = "$year-$month";
    final String dayOnly = DateFormat('dd').format(date);
    
    // final AttendenaceResponseModel? cachedData = _attendanceDataCache[monthKey];
    // if (cachedData != null && cachedData.attendances != null) {
    //   final String formattedDate = DateFormat('yyyy-MM-dd').format(date);
    //   final bool hasDateData = cachedData.attendances!.any(
    //     (att) => att.dateInIsoFormat == formattedDate
    //   );
      
    //   if (hasDateData) {
    //     log("Using cached attendance data for selected date: $formattedDate");
    //     await fetchRegularizetionConfigration();
    //     update([calendarWidgetKey]);
    //     return;
    //   }
    // }
    
    log("No cached data found for date $dayOnly, making API call");
    await fetchAttendanceForMonth(month, year, date: dayOnly);
    await fetchRegularizetionConfigration();

    update([calendarWidgetKey]);
  }

  void updateDateField() {
    dateController.text = DateFormat('yyyy-MM-dd').format(selectedDate);
  }

  Attendance? _selectedDateAttendance;
  Attendance? get selectedDateAttendance => _selectedDateAttendance;

   RegularizetionConfigrationResponseModel? _regularizetionConfigration;

  RegularizetionConfigrationResponseModel? get regularizetionConfigration => _regularizetionConfigration;


  void debugPrintAttendanceForDate(DateTime date) {
    String monthKey = "${date.year}-${date.month.toString().padLeft(2, '0')}";
    AttendenaceResponseModel? monthAttendance = _attendanceDataCache[monthKey];
    if (monthAttendance == null || monthAttendance.attendances == null) {
      LoggerService.log("No attendance data available for ${date.toString()}");
      _selectedDateAttendance = null;
      update([calendarWidgetKey]);
      return;
    }

    String formattedDate = DateFormat('yyyy-MM-dd').format(date);
    try {
      _selectedDateAttendance = monthAttendance.attendances!.firstWhere(
        (attendance) => attendance.dateInIsoFormat == formattedDate,
      );
    } catch (_) {
      _selectedDateAttendance = null;
    }

    if (_selectedDateAttendance?.dateInIsoFormat != null) {
      LoggerService.log("=== Attendance for $formattedDate ===");
      LoggerService.log("ID: ${_selectedDateAttendance?.id ?? 'N/A'}");
      LoggerService.log("Status: ${_selectedDateAttendance?.status?.toString() ?? 'N/A'}");
      LoggerService.log("Shift ID: ${_selectedDateAttendance?.shiftId ?? 'N/A'}");
      LoggerService.log("In Time: ${_selectedDateAttendance?.inTime?.toString() ?? 'N/A'}");
      LoggerService.log("Out Time: ${_selectedDateAttendance?.outTime?.toString() ?? 'N/A'}");
      LoggerService.log("Total Hours: ${_selectedDateAttendance?.totalHours ?? 'N/A'}");
      LoggerService.log("Total Break: ${_selectedDateAttendance?.totalBreak ?? 'N/A'}");
      LoggerService.log("Client ID: ${_selectedDateAttendance?.clientId ?? 'N/A'}");
      LoggerService.log("Created By: ${_selectedDateAttendance?.createdBy ?? 'N/A'}");
      LoggerService.log("Approver By: ${_selectedDateAttendance?.approverBy ?? 'N/A'}");
      LoggerService.log("Created At: ${_selectedDateAttendance?.createdAt?.toString() ?? 'N/A'}");
      LoggerService.log("Updated At: ${_selectedDateAttendance?.updatedAt?.toString() ?? 'N/A'}");

      // debugPrint breaks information if available
      if (_selectedDateAttendance?.breaks != null && (_selectedDateAttendance?.breaks?.isNotEmpty ?? false)) {
        LoggerService.log("Breaks:");
        for (var breakItem in _selectedDateAttendance!.breaks!) {
          LoggerService.log("  Break Time: ${breakItem.breakTime?.toString() ?? 'N/A'}");
          LoggerService.log("  Resume Time: ${breakItem.resumeTime?.toString() ?? 'N/A'}");
        }
      } else {
        LoggerService.log("No breaks recorded");
      }
      LoggerService.log("================================");
    } else {
      LoggerService.log("No attendance data for $formattedDate");
    }

    update([calendarWidgetKey]);
  }
  // Navigate to previous week
  void previousWeek() {
    focusedDate = focusedDate.subtract(const Duration(days: 7));
    _generateVisibleDates();
  }

  // Navigate to next week
  void nextWeek() {
    focusedDate = focusedDate.add(const Duration(days: 7));
    _generateVisibleDates();
  }

  // Check if a date is today
  bool isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  // Check if a date is selected
  bool isSelected(DateTime date) {
    return date.year == selectedDate.year &&
        date.month == selectedDate.month &&
        date.day == selectedDate.day;
  }

  final Map<String, String> shiftStatusMap = {
    "L": "Leave",
    "H": "Holiday",
    "HFD": "Half Day",
    "PL": "Paid Leave",
    "UL": "Unpaid Leave",
    "A": "Absent",
    "P": "Present",
    "W": "Working",
    "WO": "Weekly Off",
    "out": "Out",
    "O": "Out",
    "RR": "Present",
    "CO": "Comp Off",
    "OB": "On Break",
    "R": "Resumed",
    "pending": "Pending",
    "working":"Working",
    // Individual half-day statuses
    "HR": "Half Regularise",
    "HUL": "Half Unpaid Leave",
    "HPL": "Half Paid Leave",
    "HCO": "Half Comp Off",
    "HP": "Half Day Present",
    // Combined half-day statuses (updated format)
    "HPLHR": "Paid Leave + Regularization",
    "HRHPL": "Regularization + Paid Leave",
    "HULHR": "Unpaid Leave + Regularization",
    "HRHUL": "Regularization + Unpaid Leave",
    "HULHPL": "Unpaid Leave + Paid Leave",
    "HPLHUL": "Paid Leave + Unpaid Leave",
    "FH": "First Half Leave",
    "SH": "Second Half Leave",
    "ODD": "Outdoor Duty",
  };

  String getShiftStatus(DateTime date) {
    String monthKey = "${date.year}-${date.month.toString().padLeft(2, '0')}";
    AttendenaceResponseModel? monthAttendance = _attendanceDataCache[monthKey];

    if (monthAttendance == null || monthAttendance.attendances == null) {
      return "unavailable"; // Default status if no data is available
    }

    String formattedDate = DateFormat('yyyy-MM-dd').format(date);

    var attendanceForDate = monthAttendance.attendances?.firstWhere(
      (attendance) => attendance.dateInIsoFormat == formattedDate,
      orElse: () => Attendance(),
    );

    if (attendanceForDate?.status != null) {
      return attendanceForDate!.status.toString();
    }
    return "unavailable";
  }

  Attendance? getAttendanceForDate(DateTime date) {
    String monthKey = "${date.year}-${date.month.toString().padLeft(2, '0')}";
    AttendenaceResponseModel? monthAttendance = _attendanceDataCache[monthKey];

    if (monthAttendance == null || monthAttendance.attendances == null) {
      return null;
    }

    String formattedDate = DateFormat('yyyy-MM-dd').format(date);

    try {
      return monthAttendance.attendances!.firstWhere(
        (attendance) => attendance.dateInIsoFormat == formattedDate,
      );
    } catch (e) {
      return null;
    }
  }
  // Handle page changed event from PageView
  void onPageChanged(int page) {
    int currentPage = pageController.page?.round() ?? 0;
    if (page > currentPage) {
      // Moving forward
      nextWeek();
    } else {
      // Moving backward
      previousWeek();
    }
  }

  // Show month picker
  Future<void> showMonthYearPicker(BuildContext context) async {
    final DateTime? picked = await showDialog<DateTime>(
      context: context,
      builder: (BuildContext context) {
        return MonthYearPickerDialog(
          initialDate: selectedDate,
        );
      },
    );

    if (picked != null) {
      // Update to the selected month/year while keeping the same day
      focusedDate = DateTime(
        picked.year,
        picked.month,
        focusedDate.day > DateTime(picked.year, picked.month + 1, 0).day
            ? DateTime(picked.year, picked.month + 1, 0)
                .day // Last day of the month
            : focusedDate.day,
      );
      selectedDate = focusedDate;
      _generateVisibleDates();
    }
  }

  /// this is for calendar moth and year widget controller

  final String monthYearPickerKey = "monthYearPicker";

  late DateTime selectedDates;
  late int currentYear;
  late int currentMonth;

  final List<String> months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December'
  ];

  void init(DateTime initialDate) {
    selectedDate = initialDate;
    currentYear = selectedDate.year;
    currentMonth = selectedDate.month;
  }

  void decrementYear() {
    currentYear--;
    update([monthYearPickerKey]);
  }

  void incrementYear() {
    currentYear++;
    update([monthYearPickerKey]);
  }

  void selectMonth(int month) {
    currentMonth = month;

    // When month is manually selected from picker, update immediately
    final DateTime newDate = DateTime(currentYear, currentMonth, 1);

    // Update the focused date
    focusedDate = newDate;

    // Generate visible dates and check if API call is needed
    _generateVisibleDates();

    update([monthYearPickerKey]);
  }

  DateTime getSelectedDate() {
    return DateTime(currentYear, currentMonth, 1);
  }

  final IDashboardRepo dashboardRepo = DashboardRepo();

  Future<void> getAttendanceData() async {
    await fetchAttendanceForMonth(currentApiMonth, currentApiYear);
  }

  Future<void> fetchAttendanceForMonth(
      String month, String year, {String? date}) async {
    try {
      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());

      String? shiftId = GetStorage().read(LocalStorageKeyStrings.shiftId);
      if (shiftId == null || (shiftId is String && shiftId.trim().isEmpty)) {
        try {
          final ShiftController? shiftController = Get.find<ShiftController>();
          final List<Shift> shifts = shiftController!.availableShifts;
          String? derivedId = shifts.firstWhereOrNull((s) => s.isCurrent == true)?.id?.toString();
          derivedId ??= (shifts.length == 1 ? shifts.first.id?.toString() : null);
          if (derivedId != null && derivedId.isNotEmpty) {
            shiftId = derivedId;
            GetStorage().write(LocalStorageKeyStrings.shiftId.toString(), derivedId);
          }
        } catch (e) {
          log("ShiftController not available: $e");
        }
      }

      Map<String, dynamic> data = {
        "client_id":clientId,
        "month": month,
        "year": year,
        "date":date
      };

      if (shiftId != null && shiftId.isNotEmpty) {
        data["shift_id"] = shiftId;
        log("Adding shift_id to attendance API request: $shiftId");
      } else {
        log("No shift_id available for attendance API request");
      }

      AttendenaceResponseModel? attendanceData;

      if (date != null && date.isNotEmpty) {
        String dayOnly;
        final parsed = DateTime.tryParse(date);
        if (parsed != null) {
          dayOnly = DateFormat('dd').format(parsed);
        } else {
          dayOnly = date.length == 2
              ? date
              : date.padLeft(2, '0').substring(date.padLeft(2, '0').length - 2);
        }

        attendanceData = await dashboardRepo.getAttendanceLogsByDate(
          clientId: clientId ?? "",
          month: month,
          year: year,
          date: dayOnly,
        );
      } else {
        attendanceData = await dashboardRepo.getAttendanceData(
          data: data,
        );
      }

      if (attendanceData != null) {
        String cacheKey = "$year-$month";
        if (date != null && date.isNotEmpty) {
          final existing = _attendanceDataCache[cacheKey];
          if (existing != null && existing.attendances != null) {
            final List<Attendance> merged = List.from(existing.attendances!);
            for (final newAtt in attendanceData.attendances ?? <Attendance>[]) {
              final existingAtt = merged.firstWhere(
                (a) => a.dateInIsoFormat == newAtt.dateInIsoFormat,
                orElse: () => Attendance(),
              );
              
              if (existingAtt.dateInIsoFormat != null) {
                log("MERGING attendance for date ${newAtt.dateInIsoFormat}:");
                log("  Existing - Status: ${existingAtt.status}, ShiftId: ${existingAtt.shiftId}");
                log("  New      - Status: ${newAtt.status}, ShiftId: ${newAtt.shiftId}");
                
                if (existingAtt.status != newAtt.status || existingAtt.shiftId != newAtt.shiftId) {
                  log("  WARNING: Inconsistent data detected for same date!");
                  log("  This will cause UI inconsistency between calendar view and detail view");
                  
                  String? correctShiftId = GetStorage().read(LocalStorageKeyStrings.shiftId);
                  if (correctShiftId != null && correctShiftId.isNotEmpty) {
                    if (existingAtt.shiftId == correctShiftId && newAtt.shiftId != correctShiftId) {
                      log("  Keeping existing data as it matches current shift_id");
                      continue; 
                    } else if (newAtt.shiftId == correctShiftId && existingAtt.shiftId != correctShiftId) {
                      log("  Using new data as it matches current shift_id");
                    } else {
                      log("  Neither record matches current shift_id, using existing");
                      continue; 
                    }
                  }
                }
              }
              
              merged.removeWhere((a) => a.dateInIsoFormat == newAtt.dateInIsoFormat);
              merged.add(newAtt);
            }
            existing.attendances = merged;
            _attendanceDataCache[cacheKey] = existing;
          } else {
            _attendanceDataCache[cacheKey] = attendanceData;
          }
        } else {
          _attendanceDataCache[cacheKey] = attendanceData;
        }

        debugPrint("Cached attendance data for: $cacheKey");

        // If this is for the currently selected date, update the UI
        if (selectedDate.year.toString() == year &&
            selectedDate.month.toString().padLeft(2, '0') == month) {
          debugPrintAttendanceForDate(selectedDate);
        }

        update([calendarWidgetKey]);
        
        if (Get.isRegistered<DashboardController>()) {
          final dashCtrl = Get.find<DashboardController>();
          dashCtrl.update([
            DashboardController.punchInKey,
            dashCtrl.dashboardUiChangeKey
          ]);
        }
      }
    } catch (e) {
      ToastServices.error("Error", "Error Fetching Attendance Data");
      LoggerService.log("Error fetching attendance data for $month/$year: $e");
    }
  }
  void previousMonth() {
    focusedDate = DateTime(focusedDate.year, focusedDate.month - 1, 1);
    update([calendarWidgetKey]);
  }

  void nextMonth() {
    focusedDate = DateTime(focusedDate.year, focusedDate.month + 1, 1);
    update([calendarWidgetKey]);
  }
  void resetToCurrentDate() {
    final now = DateTime.now();
    selectedDate = now;
    focusedDate = now;

    currentApiMonth = now.month.toString().padLeft(2, '0');
    currentApiYear = now.year.toString();

    _generateVisibleDates();

    final String monthKey = "${now.year}-${currentApiMonth}";
    final String todayKey = DateFormat('yyyy-MM-dd').format(now);
    final monthData = _attendanceDataCache[monthKey];
    final bool hasToday = monthData?.attendances
            ?.any((a) => a.dateInIsoFormat == todayKey) ==
            true;
    if (!hasToday) {
      fetchAttendanceForMonth(currentApiMonth, currentApiYear, date: todayKey)
          .then((_) {
        debugPrintAttendanceForDate(now);
        update([calendarWidgetKey]);
      });
    } else {
      debugPrintAttendanceForDate(now);
      update([calendarWidgetKey]);
    }
  }
  void clearAttendanceCache() {
    _attendanceDataCache.clear();
  }
  List<String> getCachedMonths() {
    return _attendanceDataCache.keys.toList();
  }

  /// Returns a human-readable status. Falls back to parsing combined half-day codes
  /// like HPLHR, HRHPL, HULHR, HRHUL, HULHPL, HPLHUL.
  String getReadableStatus(String raw) {
    if (raw.isEmpty) return '--';
    final String upper = raw.toUpperCase();
    if (shiftStatusMap.containsKey(upper)) return shiftStatusMap[upper] ?? '--';

    final halves = _splitCombinedHalves(upper);
    if (halves == null) return '--';

    String mapHalf(String code) {
      switch (code) {
        case 'HPL':
          return 'Paid Leave';
        case 'HUL':
          return 'Unpaid Leave';
        case 'HR':
          return 'Regularization';
        case 'HCO':
          return 'Comp Off';
        case 'HP':
          return 'Present';
        default:
          return code;
      }
    }

    final first = mapHalf(halves.item1);
    final second = mapHalf(halves.item2);
    return '$first + $second';
  }

  /// Splits a combined half-day status into two codes.
  /// Returns a pair like ('HPL','HR') or ('HR','HUL'), etc.
  _HalfPair? _splitCombinedHalves(String code) {
    // Try first half with 3-letter prefix
    if (code.startsWith('HPL') || code.startsWith('HUL')) {
      final first = code.substring(0, 3);
      final rest = code.substring(3);
      if (rest == 'HR' || rest == 'HPL' || rest == 'HUL' || rest == 'HCO' || rest == 'HP') {
        return _HalfPair(first, rest);
      }
    }
    // Try first half with 2-letter prefix (HR, HCO, HP)
    if (code.startsWith('HR') || code.startsWith('HCO') || code.startsWith('HP')) {
      String first;
      String rest;
      if (code.startsWith('HR')) {
        first = 'HR';
        rest = code.substring(2);
      } else if (code.startsWith('HCO')) {
        first = 'HCO';
        rest = code.substring(3);
      } else {
        first = 'HP';
        rest = code.substring(2);
      }
      if (rest == 'HR' || rest == 'HPL' || rest == 'HUL' || rest == 'HCO' || rest == 'HP') {
        return _HalfPair(first, rest);
      }
    }
    return null;
  }

  Color statusColorList(String statusLabel) {
  switch (statusLabel) {
    case 'Present':
      return const Color(0xff3fe817);
    case 'Absent':
      return const Color(0xffDC3545);
    case 'Late Mark':
      return const Color(0xffff8c00);
    case 'Holiday':
      return const Color(0xff4fc3f7);
    case 'Leave':
      return const Color(0xffFFC107);
    case 'regularize_pending':
      return const Color(0xff6dffde);
    case 'Comp Off':
      return const Color(0xff7c4dff);
    case 'Weekly Off':
      return const Color(0xffD4C4A8);
       case 'Outdoor Duty':
      return const Color(0xffd96a8c);
    default:
      return Colors.grey; 
  }
}

 


Color getColorForStatus(String status, {bool isLate = false}) {
  final normalizedStatus = status.toLowerCase();
 if (normalizedStatus == 'hr') {
    return const Color(0xff3fe817);
  }
  if (isLate) {
    switch (normalizedStatus) {
      case 'wo':
        return const Color(0xffffa1ad); 
      case 'w':
        return const Color(0xFFB85AFF);
      case 'regularize_pending':
      case 'comp_off_pending':
        return const Color(0xff6dffde);
      case 'co':
        return const Color(0xff7c4dff);
      case 'ul':
        return const Color(0xffFFC107); 
         case 'pl':
        return const Color(0xffFFC107); 
        case 'ob':
        return const Color(0xffFFC107); 
        case 'a':
        return const Color(0xffDC3545); 
      default:
        return const Color(0xffff8c00); // Late Mark default
    }
  }

  switch (normalizedStatus) {
    case 'pl':
    case 'l':
    case 'hpl':
    case 'hul':
      return const Color(0xffFFC107); // Leave
    case 'a':
      return const Color(0xffDC3545); // Absent
    case 'late-mark':
      return const Color(0xffff8c00); // Late Mark
    case 'wo':
      return const Color(0xffffa1ad); 
      case 'w':
      return const Color(0xFFB85AFF);
    case 'p':
    case 'rr':
      return const Color(0xff3fe817); // Present
    case 'regularize_pending':
    case 'comp_off_pending':
      return const Color(0xff6dffde); // Pending
    case 'hfd':
    case 'fh':
    case 'sh':
      return const Color(0xffff8c00);   // Half Day
       case 'ul':
      return const Color(0xffFFC107);
      case 'ob':
      return const Color(0xffFFC107);
    case 'h':
      return const Color(0xff4fc3f7); // Holiday
    case 'co':
      return const Color(0xff7c4dff); // Comp Off
    case 'odd':
      return const Color(0xffd96a8c); // Outdoor Duty
    default:
      return Colors.white; // Default / Unknown status
  }
}
   Future<void> fetchRegularizetionConfigration() async {
    try {
      String? userId = GetStorage().read(LocalStorageKeyStrings.loggedInUserId.toString());
      Map<String, dynamic> data = {"user_id": userId};

      final response = await dashboardRepo.getRegularizetionconfigration();

      if (response != null) {
        _regularizetionConfigration = response;
        debugPrint("Enabled: ${response.configuration?.regularizationRequestEnabled}");
        update(); 
      }
    } catch (e) {
    }
  }

 }

class _HalfPair {
  final String item1;
  final String item2;
  _HalfPair(this.item1, this.item2);
}
