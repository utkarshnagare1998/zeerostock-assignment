import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../widget/month_year_picker_dialog_widget.dart';

class CalendarController extends GetxController {
  // Keys for rebuilding specific widgets
  final String calendarWidgetKey = "calendarWidget";

  // Current date
  late DateTime selectedDate;
  late DateTime focusedDate;
  late List<DateTime> visibleDates;

  // For navigation
  late PageController pageController;

  @override
  void onInit() {
    super.onInit();
    final now = DateTime.now();
    selectedDate = now;
    focusedDate = now;
    pageController = PageController(initialPage: 0);
    _generateVisibleDates();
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
    update([calendarWidgetKey]);
  }

  DateTime _findFirstDateOfTheWeek(DateTime date) {
    return date.subtract(Duration(days: date.weekday % 7));
  }

  // Select a date
  void selectDate(DateTime date) {
    selectedDate = date;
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
    return DateFormat('E, MMMM d').format(selectedDate);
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

  // Get the shift status for a date (available, my shift, less pref, N/A, open)
  String getShiftStatus(DateTime date) {
    // This would typically come from your API or database
    // For demo purposes, we'll return a fixed status based on the day of the week
    switch (date.weekday) {
      case 1: // Monday
        return "available";
      case 2: // Tuesday
        return "my_shift";
      case 3: // Wednesday
        return "available";
      case 4: // Thursday
        return "less_pref";
      case 5: // Friday
        return "n/a";
      case 6: // Saturday
        return "open";
      case 7: // Sunday
        return "available";
      default:
        return "available";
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
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December'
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
    update([monthYearPickerKey]);
  }
  
  DateTime getSelectedDate() {
    return DateTime(currentYear, currentMonth, 1);
  }
 
}
