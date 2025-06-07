
import 'package:flutter/material.dart';

import '../widgets/custom_calendar_widget.dart';

class CalendarHelper {
  static Future<DateTime?> showCustomCalendar({
    required BuildContext context,
    DateTime? initialDate,
    DateTime? firstDate,
    DateTime? lastDate,
    String title = 'Select Date',
  }) async {
    DateTime? selectedDate;
    
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => CustomCalendarWidget(
        initialDate: initialDate,
        firstDate: firstDate,
        lastDate: lastDate,
        title: title,
        onDateSelected: (date) {
          selectedDate = date;
        },
      ),
    );
    
    return selectedDate;
  }
}
