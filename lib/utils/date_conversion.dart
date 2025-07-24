// import 'package:intl/intl.dart';

// class DateTimeConversion {
//   DateTimeConversion._internal();

//   static final DateTimeConversion _instance = DateTimeConversion._internal();

//   factory DateTimeConversion() => _instance;

//   static String _dateFormat = 'yyyy-MM-dd';

//   /// Setter to update date format dynamically
//   // static set dateFormat(String value) {
//   //   if (value.isNotEmpty) {
//   //     _dateFormat = value;
//   //   }
//   // }

//   static set dateFormat(String value) {
//   if (value.isNotEmpty) {
//     print('📅 DateTimeConversion.dateFormat set to: $value'); // Optional
//     _dateFormat = value;
//   }
// }


//   /// Getter for current date format
//   static String get dateFormat => _dateFormat;

//   /// Formats [dateStr] to the current date format. Returns '--' if parse fails.
//   static String formatDateString(String? dateStr) {
//     if (dateStr == null || dateStr.isEmpty) return '--';
//     try {
//       final date = DateTime.parse(dateStr);
//       return DateFormat(_dateFormat).format(date);
//     } catch (_) {
//       return '--';
//     }
//   }

//   static String dateformat(String? dateStr) {
//     if (dateStr == null || dateStr.isEmpty) return '--';
//     try {
//       final date = DateTime.parse(dateStr);
//       return DateFormat(_dateFormat).format(date);
//     } catch (_) {
//       return '--';
//     }
//   }

//    static String formatDateTime(DateTime? date) {
//   if (date == null) return '--';
//   try {
//     return DateFormat(_dateFormat).format(date);
//   } catch (_) {
//     return '--';
//   }
// }

 

//   static String formatDateStringProfile(String? dateStr) {
//     if (dateStr == null || dateStr.isEmpty) return '--';
//     try {
//       final date = DateTime.parse(dateStr)
//           .toLocal(); // optional: convert to local timezone
//       return DateFormat(_dateFormat).format(date);
//     } catch (_) {
//       return '--';
//     }
//   }

//   /// Formats ISO string to local time in 'h:mm a'.
//   static String formatIsoTime(String? isoTime) {
//     if (isoTime == null || isoTime.isEmpty) return "--";
//     try {
//       final dateTime = DateTime.parse(isoTime).toLocal();
//       return DateFormat('h:mm a').format(dateTime);
//     } catch (_) {
//       return "--";
//     }
//   }

//   static String formatIsoTimeParticipents(String? isoTime) {
//     if (isoTime == null || isoTime.isEmpty) return "--";
//     try {
//       final dateTime = DateTime.parse(isoTime).toLocal();
//       return DateFormat('h:mm a').format(dateTime);
//     } catch (_) {
//       return "--";
//     }
//   }

//   /// Maps availability shift status to display string.
//   static String mapShiftStatus(String shift) {
//     switch (shift) {
//       case "available":
//         return "Available";
//       case "less-preferred":
//         return "Less Preferred";
//       case "not-available":
//         return "Not Available";
//       default:
//         return "--- : ---";
//     }
//   }

//   /// Formats [date] to 'dd / MM / yyyy'.
//   static String formatDate(DateTime? date) {
//     if (date == null) return "--";
//     return "${date.day.toString().padLeft(2, '0')} / "
//         "${date.month.toString().padLeft(2, '0')} / "
//         "${date.year}";
//   }

//   /// Formats [time] to 'HH:MM'.
//   static String formatTime(DateTime? time) {
//     if (time == null) return "--";
//     return "${time.hour.toString().padLeft(2, '0')}:"
//         "${time.minute.toString().padLeft(2, '0')}";
//   }

//   static String formatHeaderDate(DateTime date) {
//     final day = DateFormat('d').format(date);
//     final month = DateFormat('MMMM').format(date);
//     final year = date.year.toString();
//     return '$day $month $year';
//   }

//   static String libraryformatDate(DateTime date) {
//     return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
//   }

//   static String librarytruncateId(String id) {
//     return id.length > 8 ? '${id.substring(0, 8)}...' : id;
//   }

// static String formatDateTimeString(String? dateStr) {
//   if (dateStr == null || dateStr.isEmpty) return "--";
//   try {
//     final dateTime = DateTime.parse(dateStr).toLocal();
//     final datePart = DateFormat(_dateFormat).format(dateTime);
//     final timePart = DateFormat('hh:mm a').format(dateTime);
//     return "$datePart $timePart";
//   } catch (_) {
//     return "--";
//   }
// }
// }



import 'package:intl/intl.dart';

class DateTimeConversion {
  DateTimeConversion._internal();
  static final DateTimeConversion _instance = DateTimeConversion._internal();
  factory DateTimeConversion() => _instance;

  static String _dateFormat = 'yyyy-MM-dd'; // Default format

  /// ✅ Setter to update date format dynamically from API
  static set dateFormat(String value) {
    if (value.isNotEmpty) {
      print('📅 DateTimeConversion.dateFormat set to: $value');
      _dateFormat = value;
    }
  }

  static String get dateFormat => _dateFormat;

  /// Reset to default format
  static void resetToDefault() {
    _dateFormat = 'yyyy-MM-dd';
  }

  static String formatDateString(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return '--';
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat(_dateFormat).format(date);
    } catch (e) {
      print('Error formatting date string: $e');
      return '--';
    }
  }

  static String formatDateTime(DateTime? date) {
    if (date == null) return '--';
    try {
      return DateFormat(_dateFormat).format(date);
    } catch (e) {
      print('Error formatting DateTime: $e');
      return '--';
    }
  }

  static String formatDateStringProfile(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return '--';
    try {
      final date = DateTime.parse(dateStr).toLocal();
      return DateFormat(_dateFormat).format(date);
    } catch (e) {
      print('Error formatting profile date: $e');
      return '--';
    }
  }

  static String formatIsoTime(String? isoTime) {
    if (isoTime == null || isoTime.isEmpty) return "--";
    try {
      final dateTime = DateTime.parse(isoTime).toLocal();
      return DateFormat('h:mm a').format(dateTime);
    } catch (e) {
      print('Error formatting ISO time: $e');
      return "--";
    }
  }

  static String formatDate(DateTime? date) {
    if (date == null) return "--";
    try {
      return DateFormat(_dateFormat).format(date);
    } catch (e) {
      print('Error formatting date: $e');
      return "--";
    }
  }

  static String formatTime(DateTime? time) {
    if (time == null) return "--";
    return "${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}";
  }

  static String formatHeaderDate(DateTime date) {
    try {
      final day = DateFormat('d').format(date);
      final month = DateFormat('MMMM').format(date);
      final year = date.year.toString();
      return '$year $month $day';
    } catch (e) {
      print('Error formatting header date: $e');
      return '--';
    }
  }

  static String libraryformatDate(DateTime date) {
    try {
      return DateFormat('$_dateFormat HH:mm').format(date);
    } catch (e) {
      print('Error formatting library date: $e');
      return '--';
    }
  }

  static String formatDateTimeString(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return "--";
    try {
      final dateTime = DateTime.parse(dateStr).toLocal();
      final datePart = DateFormat(_dateFormat).format(dateTime);
      final timePart = DateFormat('hh:mm a').format(dateTime);
      return "$datePart $timePart";
    } catch (e) {
      print('Error formatting date time string: $e');
      return "--";
    }
  }

  static String mapShiftStatus(String shift) {
    switch (shift.toLowerCase()) {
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

  static String librarytruncateId(String id) {
    return id.length > 8 ? '${id.substring(0, 8)}...' : id;
  }
}