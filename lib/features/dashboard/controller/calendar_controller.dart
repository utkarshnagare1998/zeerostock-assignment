import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class CalendarController extends GetxController {
  // Keys for rebuilding specific widgets
  final String calendarWidgetKey = "calendarWidget";
  
  // Current date
  late DateTime selectedDate;
  late DateTime focusedDate;
  late List<DateTime> visibleDates;
  
  // For navigation
  PageController pageController = PageController();
  
  @override
  void onInit() {
    super.onInit();
    final now = DateTime.now();
    selectedDate = now;
    focusedDate = now;
    _generateVisibleDates();
  }
  
  // Generate the visible dates for the current week
  void _generateVisibleDates() {
    final DateTime startOfWeek = _findFirstDateOfTheWeek(focusedDate);
    visibleDates = List.generate(
      7, 
      (index) => startOfWeek.add(Duration(days: index))
    );
    update([calendarWidgetKey]);
  }
  
  // Find the first date of the week containing the given date
  DateTime _findFirstDateOfTheWeek(DateTime date) {
    // Assuming Monday is the first day of the week
    return date.subtract(Duration(days: date.weekday - 1));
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
    pageController.previousPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }
  
  // Navigate to next week
  void nextWeek() {
    focusedDate = focusedDate.add(const Duration(days: 7));
    _generateVisibleDates();
    pageController.nextPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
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
}