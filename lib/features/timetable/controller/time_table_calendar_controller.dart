import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class TimetableController extends GetxController {
  // Loading state
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  bool showCalendar = false;
  void toggleCalendar() {
    showCalendar = !showCalendar;
    update(); // UI refresh karega
  }

  // User type (teacher or student)
  bool _isTeacher = false;
  bool get isTeacher => _isTeacher;

  // Calendar states
  DateTime _selectedDay = DateTime.now();
  DateTime _focusedDay = DateTime.now();
  
  DateTime get selectedDay => _selectedDay;
  DateTime get focusedDay => _focusedDay;

  // Sample timetable data - Replace with your API calls
  Map<DateTime, List<Map<String, dynamic>>> _studentTimetable = {};
  Map<DateTime, List<Map<String, dynamic>>> _teacherTimetable = {};

  @override
  void onInit() {
    super.onInit();
    _generateSampleData();
  }

  // Initialize timetable data
  void initializeTimetable() {
    _setLoading(true);
    // Simulate API call
    Future.delayed(const Duration(seconds: 1), () {
      _generateSampleData();
      _setLoading(false);
    });
  }

  // Refresh timetable data
  Future<void> refreshTimetable() async {
    await Future.delayed(const Duration(seconds: 1));
    _generateSampleData();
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
    final timetable = _isTeacher ? _teacherTimetable : _studentTimetable;
    return timetable[DateTime(day.year, day.month, day.day)] ?? [];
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
      final eventMap = event as Map<String, dynamic>;
      
      // Add time status if it's today
      if (selectedDate.isAtSameMomentAs(today)) {
        final startTime = _parseTime(eventMap['startTime']);
        final endTime = _parseTime(eventMap['endTime']);
        final currentTime = TimeOfDay.fromDateTime(now);
        
        eventMap['isPast'] = _isTimeBefore(endTime, currentTime);
        eventMap['isCurrentTime'] = !eventMap['isPast'] && 
            !_isTimeBefore(currentTime, startTime);
      } else {
        eventMap['isPast'] = selectedDate.isBefore(today);
        eventMap['isCurrentTime'] = false;
      }
      
      return eventMap;
    }).toList();
  }

  // Parse time string to TimeOfDay
  TimeOfDay _parseTime(String timeString) {
    try {
      final parts = timeString.split(':');
      int hour = int.parse(parts[0]);
      int minute = int.parse(parts[1].split(' ')[0]);
      
      if (timeString.toLowerCase().contains('pm') && hour != 12) {
        hour += 12;
      } else if (timeString.toLowerCase().contains('am') && hour == 12) {
        hour = 0;
      }
      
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

  // Generate sample timetable data
  void _generateSampleData() {
    final now = DateTime.now();
    _studentTimetable.clear();
    _teacherTimetable.clear();
     showCalendar = false;

    // Generate data for current week and next week
    for (int i = -7; i <= 14; i++) {
      final date = now.add(Duration(days: i));
      final normalizedDate = DateTime(date.year, date.month, date.day);
      
      // Skip weekends
      if (date.weekday == DateTime.saturday || date.weekday == DateTime.sunday) {
        continue;
      }

      // Student timetable
      _studentTimetable[normalizedDate] = _generateStudentSchedule(date.weekday);
      
      // Teacher timetable
      _teacherTimetable[normalizedDate] = _generateStudentSchedule(date.weekday);
    }
  }

  // Generate student schedule based on weekday
  List<Map<String, dynamic>> _generateStudentSchedule(int weekday) {
    final schedules = <Map<String, dynamic>>[];
    
    switch (weekday) {
      case DateTime.monday:
        schedules.addAll([
          {
            'startTime': '9:00 AM',
            'endTime': '10:30 AM',
            'subject': 'Mathematics',
            'room': 'Room 201',
            'teacher': 'Dr. Sarah Johnson',
          },
          {
            'startTime': '10:45 AM',
            'endTime': '12:15 PM',
            'subject': 'Physics',
            'room': 'Lab 103',
            'teacher': 'Prof. Michael Chen',
          },
          {
            'startTime': '1:30 PM',
            'endTime': '3:00 PM',
            'subject': 'Computer Science',
            'room': 'Room 301',
            'teacher': 'Dr. Emily Davis',
          },
        ]);
        break;
        
      case DateTime.tuesday:
        schedules.addAll([
          {
            'startTime': '8:30 AM',
            'endTime': '10:00 AM',
            'subject': 'Grade 12 - Calculus',
            'room': 'Room 203',
            'teacher': null,
          },
          {
            'startTime': '10:15 AM',
            'endTime': '11:45 AM',
            'subject': 'Grade 10 - Algebra',
            'room': 'Room 201',
            'teacher': null,
          },
          {
            'startTime': '1:00 PM',
            'endTime': '2:30 PM',
            'subject': 'Grade 11 - Statistics',
            'room': 'Room 202',
            'teacher': null,
          },
          {
            'startTime': '2:45 PM',
            'endTime': '3:45 PM',
            'subject': 'Office Hours',
            'room': 'Room 201',
            'teacher': null,
          },
        ]);
        break;
        
      case DateTime.wednesday:
        schedules.addAll([
          {
            'startTime': '9:00 AM',
            'endTime': '10:30 AM',
            'subject': 'Grade 9 - Introduction to Math',
            'room': 'Room 201',
            'teacher': null,
          },
          {
            'startTime': '10:45 AM',
            'endTime': '12:15 PM',
            'subject': 'Grade 10 - Geometry',
            'room': 'Room 202',
            'teacher': null,
          },
          {
            'startTime': '1:30 PM',
            'endTime': '3:00 PM',
            'subject': 'Grade 11 - Trigonometry',
            'room': 'Room 201',
            'teacher': null,
          },
        ]);
        break;
        
      case DateTime.thursday:
        schedules.addAll([
          {
            'startTime': '8:15 AM',
            'endTime': '9:45 AM',
            'subject': 'Grade 12 - Advanced Calculus',
            'room': 'Room 203',
            'teacher': null,
          },
          {
            'startTime': '10:00 AM',
            'endTime': '11:30 AM',
            'subject': 'Grade 10 - Mathematics',
            'room': 'Room 201',
            'teacher': null,
          },
          {
            'startTime': '12:45 PM',
            'endTime': '2:15 PM',
            'subject': 'Grade 9 - Math Fundamentals',
            'room': 'Room 202',
            'teacher': null,
          },
          {
            'startTime': '2:30 PM',
            'endTime': '4:00 PM',
            'subject': 'Curriculum Planning',
            'room': 'Office',
            'teacher': null,
          },
        ]);
        break;
        
      case DateTime.friday:
        schedules.addAll([
          {
            'startTime': '8:45 AM',
            'endTime': '10:15 AM',
            'subject': 'Grade 11 - Mathematics',
            'room': 'Room 201',
            'teacher': null,
          },
          {
            'startTime': '10:30 AM',
            'endTime': '12:00 PM',
            'subject': 'Grade 10 - Problem Solving',
            'room': 'Room 202',
            'teacher': null,
          },
          {
            'startTime': '1:15 PM',
            'endTime': '2:45 PM',
            'subject': 'Math Club Supervision',
            'room': 'Room 201',
            'teacher': null,
          },
        ]);
        break;
    }
    
    return schedules;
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
    final timetable = _isTeacher ? _teacherTimetable : _studentTimetable;
    
    timetable.forEach((date, classes) {
      for (final classData in classes) {
        final classMap = classData as Map<String, dynamic>;
        final subject = classMap['subject']?.toString().toLowerCase() ?? '';
        final teacher = classMap['teacher']?.toString().toLowerCase() ?? '';
        final room = classMap['room']?.toString().toLowerCase() ?? '';
        final searchQuery = query.toLowerCase();
        
        if (subject.contains(searchQuery) || 
            teacher.contains(searchQuery) || 
            room.contains(searchQuery)) {
          results.add({
            ...classMap,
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
    final timetable = _isTeacher ? _teacherTimetable : _studentTimetable;
    int totalClasses = 0;
    final subjectCount = <String, int>{};
    final timeSlots = <String, int>{};
    
    timetable.forEach((date, classes) {
      totalClasses += classes.length;
      
      for (final classData in classes) {
        final classMap = classData as Map<String, dynamic>;
        final subject = classMap['subject']?.toString() ?? 'Unknown';
        final startTime = classMap['startTime']?.toString() ?? '';
        
        // Count subjects
        subjectCount[subject] = (subjectCount[subject] ?? 0) + 1;
        
        // Count time slots
        if (startTime.isNotEmpty) {
          final hour = startTime.split(':')[0];
          final period = startTime.contains('AM') ? 'AM' : 'PM';
          final timeSlot = '$hour $period';
          timeSlots[timeSlot] = (timeSlots[timeSlot] ?? 0) + 1;
        }
      }
    });
    
    return {
      'totalClasses': totalClasses,
      'subjectCount': subjectCount,
      'timeSlots': timeSlots,
      'averageClassesPerDay': totalClasses / (timetable.length > 0 ? timetable.length : 1),
    };
  }
  
  // Export timetable data (for future implementation)
  Map<String, dynamic> exportTimetableData() {
    final timetable = _isTeacher ? _teacherTimetable : _studentTimetable;
    final exportData = <String, dynamic>{};
    
    timetable.forEach((date, classes) {
      final dateKey = DateFormat('yyyy-MM-dd').format(date);
      exportData[dateKey] = classes;
    });
    
    return {
      'userType': _isTeacher ? 'teacher' : 'student',
      'exportDate': DateTime.now().toIso8601String(),
      'timetable': exportData,
    };
  }

        }