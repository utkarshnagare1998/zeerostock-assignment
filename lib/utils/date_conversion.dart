import 'package:intl/intl.dart';

class DateTimeConversion {
  DateTimeConversion._internal();

  static final DateTimeConversion _instance = DateTimeConversion._internal();

  factory DateTimeConversion() {
    return _instance;
  }

  /// Format 08:00 AM
  static String parseShiftTime(String inputDate) {
    try {
      DateTime parsedDate = DateTime.parse(inputDate);
      DateTime localDate = parsedDate.toLocal();
      String formattedTime = DateFormat('hh:mm a').format(localDate);
      return formattedTime;
    } catch (e) {
      throw FormatException("Invalid DateTime format: $inputDate");
    }
  }

  ///Format 12th Jun
  static String parseShiftDay(String inputDateTime) {
    try {
      DateTime dateTime = DateTime.parse(inputDateTime);
      String formattedDate = DateFormat('d EEE').format(dateTime);
      return formattedDate;
    } on Exception {
      throw FormatException("Invalid DateTime format: $inputDateTime");
    }
  }

  ///Format Tue 12, November
  static String formatShiftSelectedDate(DateTime inputDateTime) {
    try {
      final DateFormat formatter = DateFormat('EEE d, MMMM');
      return formatter.format(inputDateTime);
    } on Exception {
      throw FormatException("Invalid DateTime format: $inputDateTime");
    }
  }

  /// Format 12/07/2024, 03:40 PM Shift Logs
  static String formatShiftLogsDate(String isoDate) {
    try {
      DateTime parsedDate = DateTime.parse(isoDate);
      String formattedDate =
          DateFormat('MM/dd/yyyy, hh:mm a').format(parsedDate.toLocal());
      return formattedDate;
    } on Exception {
      throw FormatException("Invalid DateTime format: $isoDate");
    }
  }

  ///Format 2024-12-26
  static String formatShiftRangeDate(String dateTime) {
    DateTime parsedDate = DateTime.parse(dateTime);
    return DateFormat('yyyy-MM-dd').format(parsedDate);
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
    return DateFormat('dd-MM-yyyy').format(parsedDate);
  } catch (e) {
    print('Date parsing error: $e');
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

  /// New method to format date to "day month" (e.g., "23 Mon")
  static String formatFilteredDate(String isoDate) {
    try {
      DateTime parsedDate = DateTime.parse(isoDate).toLocal();
      String formattedDate = DateFormat('d EEE').format(parsedDate);
      return formattedDate;
    } catch (e) {
      throw FormatException("Invalid DateTime format: $isoDate");
    }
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
}
