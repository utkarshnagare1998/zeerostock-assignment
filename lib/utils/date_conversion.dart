import 'package:intl/intl.dart';

class DateTimeConversion {
  DateTimeConversion._internal();

  static final DateTimeConversion _instance = DateTimeConversion._internal();

  factory DateTimeConversion() {
    return _instance;
  }
    static final  String dateFormat='yyyy-MM-dd';

  ///Format 2024-12-26
  static String formatShiftRangeDate(String dateTime) {
    DateTime parsedDate = DateTime.parse(dateTime);
    return DateFormat(dateFormat).format(parsedDate);
  }

// foramat 03:24 am
  String formatTimestamp(String? timestamp) {
    if (timestamp == null || timestamp.isEmpty) return "";
    try {
      DateTime dateTime = DateTime.parse(timestamp);
      String formattedTime = DateFormat('hh:mm a').format(dateTime);
      return formattedTime;
    } catch (e) {
      return "";
    }
  }
 static String formatDateSafe(String? dateTimeString) {
  if (dateTimeString == null || dateTimeString.isEmpty) {
    return 'N/A';
  }

  try {
    DateTime parsedDate = DateTime.parse(dateTimeString);
    return DateFormat(dateFormat).format(parsedDate);
  } catch (e) {
    return 'Invalid Date'; 
  }
}

// format string type
  String updateStatusMapping(String shift) {
    String status;
    switch (shift) {
      case "available":
        status = "Available";
        break;
      case "less-preferred":
        status = "Less Preferred";
        break;
      case "not-available":
        status = "Not Available";
        break;
      default:
        status = '--- : ---';
    }
    return status;
  }

  // Helper functions to format date and time
  static String formatDate(DateTime? dateTime) {
    if (dateTime == null) return "N/A";
    return "${dateTime.day.toString().padLeft(2, '0')} / ${dateTime.month.toString().padLeft(2, '0')} / ${dateTime.year}";
  }

  static String formatTime(DateTime? dateTime) {
    if (dateTime == null) return "N/A";
    return "${dateTime.hour.toString().padLeft(2, '0')}: ${dateTime.minute.toString().padLeft(2, '0')}";
  }
static String formatHeaderDate(DateTime date) {
  final day = DateFormat('d').format(date); 
  final month = DateFormat('MMMM').format(date);
  final year = date.year.toString();
  return '$day $month $year';
}
}
