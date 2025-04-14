import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:office_book_app/features/dashboard/model/attendance_response_model.dart';
import 'package:office_book_app/features/dashboard/repo/dashboard_repo.dart';

import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../widget/month_year_picker_dialog_widget.dart';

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

  // For attendance data
  AttendenaceResponseModel? _attendenaceResponseData;
  AttendenaceResponseModel? get attendanceResponse =>
      _attendenaceResponseData;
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
  }

  DateTime _findFirstDateOfTheWeek(DateTime date) {
    return date.subtract(Duration(days: date.weekday % 7));
  }

  // Select a date
  void selectDate(DateTime date) {
    selectedDate = date;
    // debugPrint the attendance data for the selected date
    updateDateField();
    debugPrintAttendanceForDate(date);
    update([calendarWidgetKey]);
  }

  void updateDateField() {
    dateController.text = DateFormat('yyyy-MM-dd').format(selectedDate);
  }

  Attendance? _selectedDateAttendance;
  Attendance? get selectedDateAttendance => _selectedDateAttendance;

void debugPrintAttendanceForDate(DateTime date) {
  if (_attendenaceResponseData == null ||
      _attendenaceResponseData!.attendances == null) {
    debugPrint("No attendance data available");
    _selectedDateAttendance = null;
    update([calendarWidgetKey]);
    return;
  }

  String formattedDate = DateFormat('yyyy-MM-dd').format(date);
  _selectedDateAttendance = _attendenaceResponseData!.attendances!.firstWhere(
    (attendance) => attendance.dateInIsoFormat == formattedDate,
    orElse: () => Attendance(),
  );
  
  if (_selectedDateAttendance?.dateInIsoFormat != null) {
    debugPrint("=== Attendance for $formattedDate ===");
    debugPrint("ID: ${_selectedDateAttendance?.id ?? 'N/A'}");
    debugPrint("Status: ${_selectedDateAttendance?.status?.toString() ?? 'N/A'}");
    debugPrint("In Time: ${_selectedDateAttendance?.inTime?.toString() ?? 'N/A'}");
    debugPrint("Out Time: ${_selectedDateAttendance?.outTime?.toString() ?? 'N/A'}");
    debugPrint("Total Hours: ${_selectedDateAttendance?.totalHours ?? 'N/A'}");
    debugPrint("Total Break: ${_selectedDateAttendance?.totalBreak ?? 'N/A'}");
    debugPrint("Client ID: ${_selectedDateAttendance?.clientId ?? 'N/A'}");
    debugPrint("Created By: ${_selectedDateAttendance?.createdBy ?? 'N/A'}");
    debugPrint("Approver By: ${_selectedDateAttendance?.approverBy ?? 'N/A'}");
    debugPrint("Created At: ${_selectedDateAttendance?.createdAt?.toString() ?? 'N/A'}");
    debugPrint("Updated At: ${_selectedDateAttendance?.updatedAt?.toString() ?? 'N/A'}");
    
    // debugPrint breaks information if available
    if (_selectedDateAttendance?.breaks != null && (_selectedDateAttendance?.breaks?.isNotEmpty ?? false)) {
      debugPrint("Breaks:");
      for (var breakItem in _selectedDateAttendance!.breaks!) {
        debugPrint("  Break Time: ${breakItem.breakTime?.toString() ?? 'N/A'}");
        debugPrint("  Resume Time: ${breakItem.resumeTime?.toString() ?? 'N/A'}");
      }
    } else {
      debugPrint("No breaks recorded");
    }
    debugPrint("================================");
  } else {
    debugPrint("No attendance data for $formattedDate");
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

  // Format date for display
  String formatHeaderDate() {
    // Get the current month and year
    final month = DateFormat('MMMM').format(focusedDate);
    final year = focusedDate.year.toString();
    
    // When displaying the header, show day name, month day along with the current month and year
    return '${DateFormat('E, d').format(selectedDate)}, $month $year';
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

  // Get the status for a date from the API response
String getShiftStatus(DateTime date) {
  if (_attendenaceResponseData == null ||
      _attendenaceResponseData!.attendances == null) {
    return "unavailable"; // Default status if no data is available
  }

  String formattedDate = DateFormat('yyyy-MM-dd').format(date);

  var attendanceForDate = _attendenaceResponseData?.attendances?.firstWhere(
    (attendance) => attendance.dateInIsoFormat == formattedDate,
    orElse: () => Attendance(),
  );

  if (attendanceForDate?.status != null) {
    return attendanceForDate!.status.toString();
  }
  return "unavailable";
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

  final DashboardRepo dashboardRepo = DashboardRepo();

  // Function to fetch attendance data with the exact URL format
  Future<void> getAttendanceData() async {
    try {
      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());

      // Use the current API month and year for the request
      Map<String, dynamic> data = {
        "client_id": clientId,
        "month": currentApiMonth,
        "year": currentApiYear
      };

      log("Fetching attendance data for Month: $currentApiMonth, Year: $currentApiYear");
      
      _attendenaceResponseData =
          await dashboardRepo.getAttendanceData(data: data);

      debugPrint("attendance data: $_attendenaceResponseData");
      
      if (_attendenaceResponseData != null) {
        debugPrintAttendanceForDate(selectedDate);
        update([calendarWidgetKey]);
      }
    } catch (e) {
      ToastServices.error("Error", "Error Fetching Attendance Data");
      log("Error fetching attendance data: $e");
    }
  }

void resetToCurrentDate() {
  final now = DateTime.now();
  selectedDate = now;
  focusedDate = now;
  
  currentApiMonth = now.month.toString().padLeft(2, '0');
  currentApiYear = now.year.toString();
  
  _generateVisibleDates();
  
  debugPrintAttendanceForDate(now);
  
  update([calendarWidgetKey]);
}
}