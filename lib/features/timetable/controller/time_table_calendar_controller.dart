import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:office_book_app/features/timetable/model/get_all_time_tebal_model.dart';
import 'package:office_book_app/features/timetable/service/get_all_time_tebal_repo.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import 'package:office_book_app/utils/networks/toast_services/toast_services.dart';
import 'package:office_book_app/utils/widgets/loader/show_loading_dialog.dart';
import 'package:go_router/go_router.dart';

import '../../../utils/constants/app_colors.dart';
import '../model/time_table_lecture_data.dart';
import '../service/time_tebal_chapter_model.dart';

class TimetableController extends GetxController {
  final _timeTableRepo = TimeTableRepo();

  bool isLoaddingCount = true;
  static const String timeTebalWidgetKey = 'timetable_count_widget_key';
  static const String timeTebalchapterKey = 'timetebal_chaper_key';
  static const String timePickerWidgetKey = 'time_picker_widget_key';
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  bool showCalendar = false;

  TimeOfDay? startTime;
  TimeOfDay? endTime;
  String errorMessage = '';

  String? selectedChapterId;
  String? selectedChapterName;

  TimeTableResponseModel? _timeTableResponseModel;
  TimeTableResponseModel? get timetebalResponceModel => _timeTableResponseModel;

  TimeTableLectureData? _timeTableLectureData;
  TimeTableLectureData? get timeTableLectureData => _timeTableLectureData;

List<Chapter> chapter =[];

  String? selectedAsset;
  Map<String, String> chapterIdByName = {};

  List<Map<String, dynamic>> get getChapterList {
    if (chapterIdByName.isEmpty) {
      return [
        {"id": "NA", "name": "No assets available", "enable": false}
      ];
    }
    return chapterIdByName.entries
        .map((e) => {'id': e.key, 'name': e.value})
        .toList();
  }

  void selectChapter(String value, {String? lectureId}) {
  selectedChapterId = value;
  selectedChapterName = value != null ? chapterIdByName[value] : null;

  if (lectureId != null) {
    GetStorage().write("chapter_$lectureId", selectedChapterId);
  }

  update([timeTebalchapterKey]);
}

  void toggleCalendar() {
    showCalendar = !showCalendar;
    update();
  }

  void hideCalendar() {
    showCalendar = false;
  }

  bool _isTeacher = false;
  bool get isTeacher => _isTeacher;

  DateTime _selectedDay = DateTime.now();
  DateTime _focusedDay = DateTime.now();

  DateTime get selectedDay => _selectedDay;
  DateTime get focusedDay => _focusedDay;

  Map<DateTime, List<Map<String, dynamic>>> _apiTimetable = {};

  @override
  void onInit() {
    super.onInit();
    initializeTimetable();
  }

  void initializeTimetable() {
    _setLoading(true);
    final today = DateTime.now();
    _selectedDay = DateTime(today.year, today.month, today.day);
    _focusedDay = _selectedDay;
    showCalendar = false;
    getAllTimeTebal();
  }

  Future<void> refreshTimetable() async {
    await getAllTimeTebal();
    update();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    update();
  }

  void setUserType(bool isTeacher) {
    _isTeacher = isTeacher;
    update();
  }

  void onDaySelected(DateTime selectedDay, DateTime focusedDay) {
    _selectedDay = selectedDay;
    _focusedDay = focusedDay;
    showCalendar = false;
    update();
  }

  @override
  void onClose() {
    super.onClose();
    final today = DateTime.now();
    _selectedDay = DateTime(today.year, today.month, today.day);
    _focusedDay = _selectedDay;
  }


  void onPageChanged(DateTime focusedDay) {
    _focusedDay = focusedDay;
  }

  bool isToday(String? dateString) {
    if (dateString == null || dateString.isEmpty) return false;

    try {
      final scheduleDate = DateTime.parse(dateString).toLocal();
      final now = DateTime.now();

      return scheduleDate.year == now.year &&
          scheduleDate.month == now.month &&
          scheduleDate.day == now.day;
    } catch (e) {
      return false;
    }
  }

  List<Map<String, dynamic>> getEventsForDay(DateTime day) {
    final normalizedDay = DateTime(day.year, day.month, day.day);
    return _apiTimetable[normalizedDay] ?? [];
  }

  String getFormattedSelectedDate() {
    return DateFormat('EEEE, MMMM d, yyyy').format(_selectedDay);
  }

  String formatDate(String? dateString) {
    if (dateString == null || dateString.isEmpty) return 'N/A';

    try {
      final date = DateTime.parse(dateString);
      return DateFormat('yyyy-MM-dd').format(date);
    } catch (e) {
      return dateString;
    }
  }

  int getClassCountForSelectedDay() {
    return getEventsForDay(_selectedDay).length;
  }

  List<Map<String, dynamic>> getScheduleForSelectedDay() {
    return getEventsForDay(_selectedDay);
  }

  TimeOfDay _parseTime(String timeString) {
    try {
      final parts = timeString.split(':');
      return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
    } catch (e) {
      return const TimeOfDay(hour: 9, minute: 0);
    }
  }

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

          // If date already exists, append to existing list
          final daySchedule =
              _apiTimetable[normalizedDate] ?? <Map<String, dynamic>>[];

          for (final lecture in timetable.lectures!) {
            daySchedule.add({
              'startTime': lecture.startTime ?? '00:00',
              'endTime': lecture.endTime ?? '00:00',
              'subject': lecture.subject?.name ??
                  'Unknown Subject', // Direct string access
              'teacher': {
                'firstName':
                    lecture.teacher?.firstName ?? '', // Direct string access
                'lastName':
                    lecture.teacher?.lastName ?? '', // Direct string access
              },
              'course':
                  timetable.courses?.courseName ?? '', // Direct string access
              'class':
                  timetable.classes?.className ?? '', // Direct string access
              'division':
                  timetable.division?.division ?? '', // Direct string access
              'lectureId': lecture.id,
              'title': lecture.title,
              'status': lecture.status ??
                  timetable.status ??
                  'P', // Direct string access
              'date': timetable.date?.toIso8601String(),
            });
          }

          // Assign back to map
          _apiTimetable[normalizedDate] = daySchedule;
        }
      }
    }
  }

  Timetable? timeTableList;

  Future<void> getAllTimeTebal() async {
    try {
      isLoaddingCount = true;
      _setLoading(true);
      update([timeTebalWidgetKey]);

      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());

      _timeTableResponseModel =
          await _timeTableRepo.getTimeTable(clientId: clientId);

      if (_timeTableResponseModel != null) {
        _processApiData();

        if ((_timeTableResponseModel?.timetables ?? []).isNotEmpty) {
          timeTableList = _timeTableResponseModel!.timetables!.first;
        } else {
          timeTableList = null;
        }

        if (_apiTimetable.isNotEmpty) {
          final availableDates = _apiTimetable.keys.toList()..sort();
          if (_apiTimetable.isNotEmpty) {
            final today = DateTime.now();
            final todayNormalized =
                DateTime(today.year, today.month, today.day);

            _selectedDay = todayNormalized;
            _focusedDay = todayNormalized;
          }
        }
      } else {
        ToastServices.error("Error", "No timetable data available");
      }

      isLoaddingCount = false;
      _setLoading(false);
      update([timeTebalWidgetKey]);
      update();
    } catch (e) {
      ToastServices.error(
          "Error", "Something went wrong. Please try after some time!");
      isLoaddingCount = false;
      _setLoading(false);
      update([timeTebalWidgetKey]);
      update();
    }
  }

  Future<void> updateLectureStatuss({
    required String lectureId,
    required String status,
    String? selectedChapterId, 
    String? completedAt, 
  }) async {
    try {
      showLoadingDialog();

      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());

      Map<String, dynamic> requestData = {
        'status': status,
        'chapter_id': selectedChapterId, 
        if (completedAt != null) 'completed_at': completedAt, 
      };

      bool isSuccess = await _timeTableRepo.timeTableStatusUpdate(
          data: requestData, clientId: clientId, lectureId: lectureId);

      if (isSuccess) {
        if (status == 'I') {
          updateLectureStatus(lectureId, 'I');
          ToastServices.success("Success", "Lecture started successfully");
          getAllTimeTebal();
          LocalStorageKeyStrings.appNavKey.currentContext?.pop();
        } else if (status == 'C') {
          updateLectureStatus(lectureId, 'C');
          ToastServices.success("Success", "Lecture completed successfully");
          getAllTimeTebal();
          LocalStorageKeyStrings.appNavKey.currentContext?.pop();
          selectedAsset = null;
        }
      } else {
        ToastServices.error("Error", "Failed to update lecture status");
        selectedAsset = null;
      }
    } catch (e) {
      String errorMessage = e.toString();
      ToastServices.error("Error", errorMessage);
      LocalStorageKeyStrings.appNavKey.currentContext?.pop();
      selectedAsset = null;
    } finally {
      hideLoadingDialog();
      selectedAsset = null;
    }
  }

  Future<void> getLectureDetails(String lectureId) async {
    try {
      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());

      final data = await _timeTableRepo.getLectureData(
        clientId: clientId,
        lectureId: lectureId,
      );

      if (data?.lecture != null && data!.lecture!.lectureDuration == null) {
        data.lecture!.lectureDuration =
            (data.toJson()['lecture']?['lecture_duration'])?.toString();
      }

      _timeTableLectureData = data;
      update([timeTebalWidgetKey]);

      update();
    } catch (e) {
      ToastServices.error("Error", e.toString());
    }
  }

  Future<void> getChapterDetails(String chapterName) async {
  try {
      final data = await _timeTableRepo.getChapterData(
    chapterName: chapterName
      );

    if (data != null && data.chapter != null && data.chapter!.isNotEmpty) {
      chapter = data.chapter!;
      chapterIdByName.clear();
      for (final ch in chapter) {
        chapterIdByName[ch.chapterId ?? ''] = ch.name ?? '';
      }
    } else {
      chapter = [];
      chapterIdByName.clear();
    }

    update([TimetableController.timeTebalchapterKey]);
  } catch (e) {
    chapter = [];
    update([TimetableController.timeTebalchapterKey]);
    ToastServices.error("Error", e.toString());
  } finally {
    hideLoadingDialog();
  }
}

bool isLectureStarted(String lectureId) {
  if (_timeTableLectureData?.lecture?.status != null) {
    final status = _timeTableLectureData!.lecture!.status!.toUpperCase();
    if (status == 'I' || status == 'IN PROGRESS') {
      return true;
    }
  }
  
  if (_apiTimetable.isNotEmpty) {
    for (final daySchedule in _apiTimetable.values) {
      for (final lecture in daySchedule) {
        if (lecture['lectureId']?.toString() == lectureId) {
          final status = lecture['status']?.toString().toUpperCase();
          if (status == 'I' || status == 'IN PROGRESS') {
            return true;
          }
        }
      }
    }
  }
  
  return getLectureStatus(lectureId) == 'started' || getLectureStatus(lectureId) == 'I';
}

bool isLectureEnded(String? endTime) {
  if (endTime == null || endTime.isEmpty) return false;

  try {
    final now = DateTime.now();
    final parts = endTime.split(':');
    final lectureEnd = DateTime(
      now.year,
      now.month,
      now.day,
      int.parse(parts[0]),
      int.parse(parts[1]),
    );

    return now.isAfter(lectureEnd) || now.isAtSameMomentAs(lectureEnd);
  } catch (e) {
    return false;
  }
}

bool canStartLecture(String lectureId, String? endTime) {
  if (isLectureStarted(lectureId)) return true;
  if (!isLectureStarted(lectureId) && isLectureEnded(endTime)) return false;
  return true;
}

  String lectureDuration(String? duration) {
    if (duration == null || duration.isEmpty) return '--';

    if (duration.startsWith('0 hr')) {
      return duration.replaceFirst('0 hr ', '');
    }

    return duration;
  }
  String formatStartAtTime(String? startAt) {
    if (startAt == null || startAt.isEmpty) return '--';

    try {
      // Parse the input time (assuming format "HH:mm")
      final parts = startAt.split(':');
      if (parts.length != 2) return startAt;

      int hour = int.parse(parts[0]);
      int minute = int.parse(parts[1]);

      String period = hour >= 12 ? 'PM' : 'AM';
      int hour12 = hour % 12;
      if (hour12 == 0) hour12 = 12;

      String minuteStr = minute.toString().padLeft(2, '0');

      return '$hour12:$minuteStr $period';
    } catch (e) {
      return startAt; // fallback to original value if parsing fails
    }
  }

  bool isLectureStartTimeReached(String? startTime) {
    if (startTime == null || startTime.isEmpty) return false;
    try {
      final now = DateTime.now();
      final parts = startTime.split(':');
      final lectureTime = DateTime(
        now.year,
        now.month,
        now.day,
        int.parse(parts[0]),
        int.parse(parts[1]),
      );
      return now.isAfter(lectureTime) || now.isAtSameMomentAs(lectureTime);
    } catch (e) {
      return false;
    }
  }

  Map<String, String> lectureStatus = {}; // 'not_started', 'started', 'ended'

  // Update lecture status
  void updateLectureStatus(String lectureId, String status) {
    lectureStatus[lectureId] = status;
    
    if (_apiTimetable.isNotEmpty) {
      for (final daySchedule in _apiTimetable.values) {
        for (final lecture in daySchedule) {
          if (lecture['lectureId']?.toString() == lectureId) {
            lecture['status'] = status;
          }
        }
      }
    }
    
    update(); // Refresh GetBuilder
  }

  // Get lecture status
  String getLectureStatus(String lectureId) {
    return lectureStatus[lectureId] ?? 'not_started';
  }

  // Time picker methods
  Future<void> pickTime({required bool isStartTime, required BuildContext context}) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: isStartTime
          ? (startTime ?? TimeOfDay.now())
          : (endTime ?? TimeOfDay.now()),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            primaryColor: AppColors.parentBgColor,
            colorScheme: ColorScheme.dark(
              primary: AppColors.parentBgColor,
              onPrimary: Colors.white,
              surface: Colors.grey[800]!,
              onSurface: Colors.white,
            ),
            timePickerTheme: TimePickerThemeData(
              backgroundColor: const Color(0xFF363845),
              hourMinuteTextColor: AppColors.backgroundColor,
              dialHandColor: AppColors.parentBgColor,
              dialBackgroundColor: Colors.grey[700],
              dayPeriodColor: WidgetStateColor.resolveWith(
                (states) => states.contains(WidgetState.selected)
                    ? AppColors.parentBgColor
                    : AppColors.bottomBarBackColor,
              ),
            ),
          ),
          child: child!,
        );
      },
    );
    
    if (picked != null) {
      if (isStartTime) {
        startTime = picked;
      } else {
        endTime = picked;
        if (startTime != null) {
          final startMinutes = startTime!.hour * 60 + startTime!.minute;
          final endMinutes = endTime!.hour * 60 + endTime!.minute;
          
          if (endMinutes <= startMinutes) {
            errorMessage = 'End time must be after start time';
          } else {
            errorMessage = '';
          }
        }
      }
      update([timePickerWidgetKey]);
    }
  }

  String getStartedAtTime() {
    if (startTime == null) return '--';
    return '${startTime!.hour.toString().padLeft(2, '0')}:${startTime!.minute.toString().padLeft(2, '0')}';
  }

  String getCompletedAtTime() {
    if (endTime == null) return '--';
    return '${endTime!.hour.toString().padLeft(2, '0')}:${endTime!.minute.toString().padLeft(2, '0')}';
  }

  void clearTimeSelections() {
    startTime = null;
    endTime = null;
    errorMessage = '';
    update([timePickerWidgetKey]);
  }
}
