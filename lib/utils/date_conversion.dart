import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'logger_service.dart';

class DateTimeConversion {
  DateTimeConversion._internal();

  static final DateTimeConversion _instance = DateTimeConversion._internal();

  factory DateTimeConversion() => _instance;

  static const String _defaultDateFormat = 'yyyy-MM-dd';

  /// Formats [dateStr] to 'yyyy-MM-dd'. Returns 'Invalid Date' if parse fails.
  static String formatDateString(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return 'N/A';
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat(_defaultDateFormat).format(date);
    } catch (_) {
      return 'Invalid Date';
    }
  }

  /// Formats [timestamp] to time in 'hh:mm a' (e.g., 03:24 AM).
  static String formatTimeFromString(String? timestamp) {
    if (timestamp == null || timestamp.isEmpty) return "N/A";
    try {
      final dateTime = DateTime.parse(timestamp);
      return DateFormat('hh:mm a').format(dateTime);
    } catch (_) {
      return "N/A";
    }
  }

  /// Converts a dynamic [time] (String/DateTime) to local time in 'h:mm a'.
  static String formatDisplayTime(dynamic time) {
    if (time == null) return "N/A";
    try {
      final dateTime = time is DateTime
          ? time.toLocal()
          : DateTime.parse(time.toString()).toLocal();
      return DateFormat('h:mm a').format(dateTime);
    } catch (e) {
      LoggerService.log("Time formatting error: $e");
      return "N/A";
    }
  }

  /// Formats ISO string to local time in 'h:mm a'.
  static String formatIsoTime(String? isoTime) {
    if (isoTime == null || isoTime.isEmpty) return "N/A";
    try {
      final dateTime = DateTime.parse(isoTime).toLocal();
      return DateFormat('h:mm a').format(dateTime);
    } catch (_) {
      return "N/A";
    }
  }

  /// Maps availability shift status to display string.
  static String mapShiftStatus(String shift) {
    switch (shift) {
      case "available":
        return "Available";
      case "less-preferred":
        return "Less Preferred";
      case "not-available":
        return "Not Available";
      default:
        return "--- : ---";
    }
  }

  /// Formats [date] to 'dd / MM / yyyy'.
  static String formatDate(DateTime? date) {
    if (date == null) return "N/A";
    return "${date.day.toString().padLeft(2, '0')} / "
        "${date.month.toString().padLeft(2, '0')} / "
        "${date.year}";
  }

  /// Formats [time] to 'HH:MM'.
  static String formatTime(DateTime? time) {
    if (time == null) return "N/A";
    return "${time.hour.toString().padLeft(2, '0')}:"
        "${time.minute.toString().padLeft(2, '0')}";
  }
static String formatHeaderDate(DateTime date) {
  final day = DateFormat('d').format(date); 
  final month = DateFormat('MMMM').format(date);
  final year = date.year.toString();
  return '$day $month $year';
}
}
