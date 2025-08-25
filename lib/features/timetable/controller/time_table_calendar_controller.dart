import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:office_book_app/features/timetable/model/get_all_time_tebal_model.dart';
import 'package:office_book_app/features/timetable/service/get_all_time_tebal_repo.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import 'package:office_book_app/utils/networks/toast_services/toast_services.dart';

class TimetableController extends GetxController {
  final _timeTableRepo = TimeTableRepo();
  
  // Loading state
  bool isLoaddingCount = true;
  static const String timeTebalWidgetKey = 'timetable_count_widget_key';
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  bool showCalendar = false;

  TimeTableResponseModel? _timeTableResponseModel;
  TimeTableResponseModel? get timetebalResponceModel => _timeTableResponseModel;

  void toggleCalendar() {
    showCalendar = !showCalendar;
    update();
  }

  // User type (teacher or student)
  bool _isTeacher = false;
  bool get isTeacher => _isTeacher;

  // Calendar states
  DateTime _selectedDay = DateTime.now();
  DateTime _focusedDay = DateTime.now();

  DateTime get selectedDay => _selectedDay;
  DateTime get focusedDay => _focusedDay;

  // API-based timetable data
  Map<DateTime, List<Map<String, dynamic>>> _apiTimetable = {};

  @override
  void onInit() {
    super.onInit();
    initializeTimetable();
  }

  // Initialize timetable data
  void initializeTimetable() {
    _setLoading(true);
    getAllTimeTebal();
  }

  // Refresh timetable data
  Future<void> refreshTimetable() async {
    await getAllTimeTebal();
    update();
  }

  // Set loading state
  void _setLoading(bool value) {
    _isLoading = value;
    update();
  }

  // Set user type (teacher/student)
  void setUserType(bool isTeacher) {
    _isTeacher = isTeacher;
    update();
  }

  // Calendar day selection
  void onDaySelected(DateTime selectedDay, DateTime focusedDay) {
    _selectedDay = selectedDay;
    _focusedDay = focusedDay;
    update();
  }

  // Calendar page changed
  void onPageChanged(DateTime focusedDay) {
    _focusedDay = focusedDay;
    update();
  }

  // Get events for calendar display
  List<dynamic> getEventsForDay(DateTime day) {
    final normalizedDay = DateTime(day.year, day.month, day.day);
    return _apiTimetable[normalizedDay] ?? [];
  }

  // Get formatted selected date
  String getFormattedSelectedDate() {
    return DateFormat('EEEE, MMMM d, yyyy').format(_selectedDay);
  }

  // Get class count for selected day
  int getClassCountForSelectedDay() {
    final events = getEventsForDay(_selectedDay);
    return events.length;
  }

  // Get schedule for selected day with time status
  List<Map<String, dynamic>> getScheduleForSelectedDay() {
    final events = getEventsForDay(_selectedDay);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final selectedDate = DateTime(_selectedDay.year, _selectedDay.month, _selectedDay.day);

    return events.map<Map<String, dynamic>>((event) {
      final eventMap = Map<String, dynamic>.from(event as Map<String, dynamic>);

      // Add time status if it's today
      if (selectedDate.isAtSameMomentAs(today)) {
        final startTime = _parseTime(eventMap['startTime']);
        final endTime = _parseTime(eventMap['endTime']);
        final currentTime = TimeOfDay.fromDateTime(now);

        eventMap['isPast'] = _isTimeBefore(endTime, currentTime);
        eventMap['isCurrentTime'] = !eventMap['isPast'] && !_isTimeBefore(currentTime, startTime);
      } else {
        eventMap['isPast'] = selectedDate.isBefore(today);
        eventMap['isCurrentTime'] = false;
      }

      return eventMap;
    }).toList();
  }

  // Parse time string to TimeOfDay (24-hour format)
  TimeOfDay _parseTime(String timeString) {
    try {
      final parts = timeString.split(':');
      int hour = int.parse(parts[0]);
      int minute = int.parse(parts[1]);
      return TimeOfDay(hour: hour, minute: minute);
    } catch (e) {
      return const TimeOfDay(hour: 9, minute: 0);
    }
  }

  // Check if time1 is before time2
  bool _isTimeBefore(TimeOfDay time1, TimeOfDay time2) {
    if (time1.hour < time2.hour) return true;
    if (time1.hour > time2.hour) return false;
    return time1.minute < time2.minute;
  }

  // Convert API data to timetable format
  void _processApiData() {
    _apiTimetable.clear();
    
    if (_timeTableResponseModel?.timetables != null) {
      for (final timetable in _timeTableResponseModel!.timetables!) {
        if (timetable.date != null && timetable.lectures != null) {
          final normalizedDate = DateTime(
            timetable.date!.year,
            timetable.date!.month,
            timetable.date!.day,
          );

          final daySchedule = <Map<String, dynamic>>[];
          
          for (final lecture in timetable.lectures!) {
            daySchedule.add({
              'startTime': lecture.startTime ?? '00:00',
              'endTime': lecture.endTime ?? '00:00',
              'subject': lecture.subject?.name?.name ?? 'Unknown Subject',
              'teacher': '${lecture.teacher?.firstName?.name ?? ''} ${lecture.teacher?.lastName?.name ?? ''}',
              'course': timetable.courses?.courseName?.name ?? '',
              'class': timetable.classes?.className?.name ?? '',
              'division': timetable.division?.division ?? '',
              'lectureId': lecture.id,
              'title': lecture.title,
            });
          }

          _apiTimetable[normalizedDate] = daySchedule;
        }
      }
    }
  }

  // Get upcoming classes (next 3 classes)
  List<Map<String, dynamic>> getUpcomingClasses() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final upcomingClasses = <Map<String, dynamic>>[];

    // Check today's remaining classes
    final todaySchedule = getScheduleForSelectedDay();
    final currentTime = TimeOfDay.fromDateTime(now);

    for (final schedule in todaySchedule) {
      final startTime = _parseTime(schedule['startTime']);
      if (!_isTimeBefore(startTime, currentTime)) {
        upcomingClasses.add({
          ...schedule,
          'date': 'Today',
          'isToday': true,
        });
      }
    }

    // If we need more classes, check next few days
    if (upcomingClasses.length < 3) {
      for (int i = 1; i <= 7 && upcomingClasses.length < 3; i++) {
        final futureDate = today.add(Duration(days: i));
        final futureSchedule = getEventsForDay(futureDate);

        for (final schedule in futureSchedule) {
          if (upcomingClasses.length >= 3) break;
          upcomingClasses.add({
            ...schedule as Map<String, dynamic>,
            'date': DateFormat('MMM dd').format(futureDate),
            'isToday': false,
          });
        }
      }
    }

    return upcomingClasses.take(3).toList();
  }

  // Get weekly overview
  Map<String, int> getWeeklyOverview() {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final weeklyData = <String, int>{};

    for (int i = 0; i < 7; i++) {
      final date = startOfWeek.add(Duration(days: i));
      final dayName = DateFormat('E').format(date);
      final classCount = getEventsForDay(date).length;
      weeklyData[dayName] = classCount;
    }

    return weeklyData;
  }

  // Search classes by subject or teacher
  List<Map<String, dynamic>> searchClasses(String query) {
    final results = <Map<String, dynamic>>[];
    final searchQuery = query.toLowerCase();

    _apiTimetable.forEach((date, classes) {
      for (final classData in classes) {
        final subject = classData['subject']?.toString().toLowerCase() ?? '';
        final teacher = classData['teacher']?.toString().toLowerCase() ?? '';
        final course = classData['course']?.toString().toLowerCase() ?? '';
        final className = classData['class']?.toString().toLowerCase() ?? '';

        if (subject.contains(searchQuery) ||
            teacher.contains(searchQuery) ||
            course.contains(searchQuery) ||
            className.contains(searchQuery)) {
          results.add({
            ...classData,
            'date': DateFormat('MMM dd, yyyy').format(date),
            'searchDate': date,
          });
        }
      }
    });

    // Sort by date
    results.sort((a, b) {
      final dateA = a['searchDate'] as DateTime;
      final dateB = b['searchDate'] as DateTime;
      return dateA.compareTo(dateB);
    });

    return results;
  }

  // Get class statistics
  Map<String, dynamic> getClassStatistics() {
    int totalClasses = 0;
    final subjectCount = <String, int>{};
    final timeSlots = <String, int>{};
    final courseCount = <String, int>{};

    _apiTimetable.forEach((date, classes) {
      totalClasses += classes.length;

      for (final classData in classes) {
        final subject = classData['subject']?.toString() ?? 'Unknown';
        final startTime = classData['startTime']?.toString() ?? '';
        final course = classData['course']?.toString() ?? 'Unknown';

        // Count subjects
        subjectCount[subject] = (subjectCount[subject] ?? 0) + 1;

        // Count courses
        courseCount[course] = (courseCount[course] ?? 0) + 1;

        // Count time slots
        if (startTime.isNotEmpty) {
          final hour = startTime.split(':')[0];
          final timeSlot = '${hour}:00';
          timeSlots[timeSlot] = (timeSlots[timeSlot] ?? 0) + 1;
        }
      }
    });

    return {
      'totalClasses': totalClasses,
      'subjectCount': subjectCount,
      'timeSlots': timeSlots,
      'courseCount': courseCount,
      'averageClassesPerDay': totalClasses / (_apiTimetable.length > 0 ? _apiTimetable.length : 1),
    };
  }

  // Export timetable data
  Map<String, dynamic> exportTimetableData() {
    final exportData = <String, dynamic>{};

    _apiTimetable.forEach((date, classes) {
      final dateKey = DateFormat('yyyy-MM-dd').format(date);
      exportData[dateKey] = classes;
    });

    return {
      'userType': _isTeacher ? 'teacher' : 'student',
      'exportDate': DateTime.now().toIso8601String(),
      'timetable': exportData,
      'totalTimetables': _timeTableResponseModel?.timetables?.length ?? 0,
    };
  }

  // Get all available dates with classes
  List<DateTime> getAvailableDates() {
    return _apiTimetable.keys.toList()..sort();
  }

  // Get course and class information for selected day
  Map<String, dynamic> getCourseInfoForSelectedDay() {
    final events = getEventsForDay(_selectedDay);
    if (events.isEmpty) return {};

    final firstEvent = events.first as Map<String, dynamic>;
    return {
      'course': firstEvent['course'] ?? '',
      'class': firstEvent['class'] ?? '',
      'division': firstEvent['division'] ?? '',
    };
  }

  // Check if selected day has any classes
  bool hasClassesOnSelectedDay() {
    return getEventsForDay(_selectedDay).isNotEmpty;
  }

  // Get formatted time display
  String formatTimeDisplay(String startTime, String endTime) {
    try {
      final start = _parseTime(startTime);
      final end = _parseTime(endTime);
      
      final startFormatted = '${start.hour.toString().padLeft(2, '0')}:${start.minute.toString().padLeft(2, '0')}';
      final endFormatted = '${end.hour.toString().padLeft(2, '0')}:${end.minute.toString().padLeft(2, '0')}';
      
      return '$startFormatted - $endFormatted';
    } catch (e) {
      return '$startTime - $endTime';
    }
  }

  Timetable? timeTableList;

  Future<void> getAllTimeTebal() async {
    try {
      isLoaddingCount = true;
      _setLoading(true);
      update([timeTebalWidgetKey]);

      String? clientId = GetStorage().read(LocalStorageKeyStrings.clientId.toString());

      _timeTableResponseModel = await _timeTableRepo.getTimeTable(clientId: clientId);

      if (_timeTableResponseModel != null) {
        print("✅ API Response Success: ${_timeTableResponseModel?.timetables?.length} timetables found");
        
        // Process the API data to populate the timetable
        _processApiData();
        
        // Set the first timetable as timeTableList for backward compatibility
        if ((_timeTableResponseModel?.timetables ?? []).isNotEmpty) {
          timeTableList = _timeTableResponseModel!.timetables!.first;
        } else {
          timeTableList = null;
        }

        print("📅 Processed ${_apiTimetable.length} days of timetable data");
        
        // If we have data and no day is selected yet, select the first available day
        if (_apiTimetable.isNotEmpty) {
          final availableDates = getAvailableDates();
          if (availableDates.isNotEmpty) {
            // Find the nearest future date or today
            final today = DateTime.now();
            final todayNormalized = DateTime(today.year, today.month, today.day);
            
            DateTime? nearestDate;
            for (final date in availableDates) {
              if (date.isAtSameMomentAs(todayNormalized) || date.isAfter(todayNormalized)) {
                nearestDate = date;
                break;
              }
            }
            
            // If no future dates, use the last available date
            nearestDate ??= availableDates.last;
            
            _selectedDay = nearestDate;
            _focusedDay = nearestDate;
          }
        }
      } else {
        print("⚠️ API returned null response");
        ToastServices.error("Error", "No timetable data available");
      }

      isLoaddingCount = false;
      _setLoading(false);
      update([timeTebalWidgetKey]);
      update(); // Update the entire controller
      
    } catch (e) {
      ToastServices.error("Error", "Something went wrong. Please try after some time!");
      print("❌ Error in getAllTimeTebal: $e");
      
      isLoaddingCount = false;
      _setLoading(false);
      update([timeTebalWidgetKey]);
      update();
    }
  }

  // Helper method to get all unique subjects
  List<String> getAllSubjects() {
    final subjects = <String>{};
    _apiTimetable.forEach((date, classes) {
      for (final classData in classes) {
        final subject = classData['subject']?.toString();
        if (subject != null && subject.isNotEmpty) {
          subjects.add(subject);
        }
      }
    });
    return subjects.toList()..sort();
  }

  // Helper method to get all unique teachers
  List<String> getAllTeachers() {
    final teachers = <String>{};
    _apiTimetable.forEach((date, classes) {
      for (final classData in classes) {
        final teacher = classData['teacher']?.toString().trim();
        if (teacher != null && teacher.isNotEmpty) {
          teachers.add(teacher);
        }
      }
    });
    return teachers.toList()..sort();
  }

  // Get classes for a specific date range
  List<Map<String, dynamic>> getClassesInDateRange(DateTime startDate, DateTime endDate) {
    final classes = <Map<String, dynamic>>[];
    
    _apiTimetable.forEach((date, dayClasses) {
      if ((date.isAtSameMomentAs(startDate) || date.isAfter(startDate)) &&
          (date.isAtSameMomentAs(endDate) || date.isBefore(endDate))) {
        for (final classData in dayClasses) {
          classes.add({
            ...classData as Map<String, dynamic>,
            'date': DateFormat('MMM dd, yyyy').format(date),
            'dateTime': date,
          });
        }
      }
    });

    return classes;
  }

  // Debug method to print current timetable state
  void debugPrintTimetableState() {
    print("🐛 Debug Timetable State:");
    print("   - API Response Model: ${_timeTableResponseModel != null ? 'Loaded' : 'Null'}");
    print("   - Total API Timetables: ${_timeTableResponseModel?.timetables?.length ?? 0}");
    print("   - Processed Days: ${_apiTimetable.length}");
    print("   - Selected Day: $_selectedDay");
    print("   - Classes on Selected Day: ${getClassCountForSelectedDay()}");
    print("   - Is Loading: $_isLoading");
    print("   - Available Dates: ${getAvailableDates().map((d) => DateFormat('MMM dd').format(d)).join(', ')}");
  }
}