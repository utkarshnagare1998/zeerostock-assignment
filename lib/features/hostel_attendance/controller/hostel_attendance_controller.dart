import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import '../../../utils/constants/app_colors.dart';
import '../../dashboard/controller/calendar_controller.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../model/get_classes_model.dart';
import '../model/get_division_model.dart';
import '../model/get_hostel_cources_model.dart';
import '../model/student_count_model.dart';
import '../model/hostel_attendance_data_model.dart';
import '../model/student_attendence_model.dart' as student_attendance;
import '../repo/hostel_attendance_repo.dart';

class HostelAttendanceController extends GetxController {
  static String studentCountKey = "student_count";
  static String bottomSheetStudentsKey = "bottomsheet_students";
  static String courseFilterKey = "course_filter";
  static String classFilterKey = "class_filter";
  static String divisionFilterKey = "division_filter";
  final HostelAttendanceRepo _repo = HostelAttendanceRepo();

  bool isLoading = false;
  bool isSearching = false;
  bool isSubmitting = false;
  bool isFilterExpanded = false;
  List<Datum> allStudents = [];
  List<Datum> filteredStudents = [];
  String? errorMessage;
  String? selectedGender;
  String? selectedCourseId;
  String? selectedCourseName;
  String? appliedGender;
  String? appliedCourseId;
  String? appliedCourseName;
  List<Course> coursesList = [];
  List<Classroom> classesList = [];
  List<Division> divisionsList = [];
  bool isCoursesLoading = false;
  bool isClassesLoading = false;
  bool isDivisionsLoading = false;

  String? selectedClassId;
  String? selectedClassName;
  String? appliedClassId;
  String? appliedClassName;

  String? selectedDivisionId;
  String? selectedDivisionName;
  String? appliedDivisionId;
  String? appliedDivisionName;

  DateTime selectedDate = DateTime.now();
  DateTime currentMonth = DateTime.now();
  TextEditingController searchController = TextEditingController();
  TextEditingController courseSearchController = TextEditingController();
  TextEditingController classSearchController = TextEditingController();
  TextEditingController divisionSearchController = TextEditingController();
  TextEditingController genderSearchController = TextEditingController();
  FocusNode searchFocusNode = FocusNode();
  TextEditingController presentBottomSheetSearchController = TextEditingController();
  TextEditingController absentBottomSheetSearchController = TextEditingController();
  String searchQuery = '';
  bool isCourseListVisible = false;
  bool isClassListVisible = false;
  bool isDivisionListVisible = false;
  bool isGenderListVisible = false;
  Timer? _searchDebounceTimer;
  Timer? _courseDebounceTimer;
  Timer? _classDebounceTimer;
  Timer? _divisionDebounceTimer;

  Map<String, String> attendanceMap = {};
  Map<String, String> originalAttendanceMap = {};

  List<student_attendance.Datum> presentBottomSheetStudents = [];
  List<student_attendance.Datum> absentBottomSheetStudents = [];
  bool isBottomSheetLoading = false;
  bool isBottomSheetPaginating = false;
  int presentBottomSheetPage = 1;
  int absentBottomSheetPage = 1;
  int presentBottomSheetTotalRecords = 0;
  int absentBottomSheetTotalRecords = 0;
  bool presentBottomSheetHasMore = true;
  bool absentBottomSheetHasMore = true;
  String presentBottomSheetSearchQuery = '';
  String absentBottomSheetSearchQuery = '';
  StudentCountModel? studentCountModel;
  int presentCount = 0;
  int absentCount = 0;
  int totalCount = 0;

  @override
  void onInit() {
    super.onInit();
    searchController.addListener(_onSearchChanged);
    fetchHostelStudents(isInitialLoad: true);
    fetchBottomSheetAttendance(isPresentTab: true);
    fetchAttendanceCount();
  }

  @override
  void dispose() {
    _searchDebounceTimer?.cancel();
    _courseDebounceTimer?.cancel();
    searchController.dispose();
    courseSearchController.dispose();
    classSearchController.dispose();
    divisionSearchController.dispose();
    genderSearchController.dispose();
    presentBottomSheetSearchController.dispose();
    absentBottomSheetSearchController.dispose();
    searchFocusNode.dispose();
    super.dispose();
  }
  void resetUIState() {
    isFilterExpanded = false;
    searchController.clear();
    courseSearchController.clear();
    classSearchController.clear();
    divisionSearchController.clear();
    genderSearchController.clear();
    searchQuery = '';
    _searchDebounceTimer?.cancel();
    _courseDebounceTimer?.cancel();
    _classDebounceTimer?.cancel();
    _divisionDebounceTimer?.cancel();

    errorMessage = null;

     update(['filter_expansion', 'search_loading', 'students_list', 'search_control']);
  }

  void _onSearchChanged() {
    final newQuery = searchController.text.trim();
    _searchDebounceTimer?.cancel();

    if (newQuery.isEmpty && searchQuery.isEmpty) {
      return;
    }

    if (newQuery.isEmpty) {
      if (searchQuery.isNotEmpty) {
        searchQuery = '';
        update(['search_control', 'stats_section']);
        fetchHostelStudents(isInitialLoad: true);
      }
      return;
    }

    _searchDebounceTimer = Timer(const Duration(milliseconds: 500), () {
      if (searchQuery != newQuery) {
        searchQuery = newQuery;
        _performSearch();
      }
    });
  }

  Future<void> _performSearch() async {
    isSearching = true;
    update(['search_control']);

    try {
      allStudents.clear();
      filteredStudents.clear();
      attendanceMap.clear();
      originalAttendanceMap.clear();

      await fetchHostelStudents(
        isInitialLoad: false,
      );
    } finally {
      isSearching = false;
      update(['search_control']);
    }
  }

  void toggleFilterExpansion() {
    isFilterExpanded = !isFilterExpanded;
    update(['filter_expansion']);
  }

  int _fetchOperationId = 0;
  int totalStudents = 0;

  Future<void> fetchHostelStudents({
    int page = 1,
    int? limit,
    bool isInitialLoad = false,
    bool isRefresh = false,
    bool isLoadMore = false,
  }) async {
    _fetchOperationId++;
    final int currentOpId = _fetchOperationId;

    if (isInitialLoad && !isRefresh) {
      isLoading = true;
      allStudents.clear();
      filteredStudents.clear();
      attendanceMap.clear();
      originalAttendanceMap.clear();
      update(['students_list']);
    } else if (isRefresh) {
      allStudents.clear();
      filteredStudents.clear();
      attendanceMap.clear();
      originalAttendanceMap.clear();
    }

    try {
      final clientId = GetStorage()
              .read(LocalStorageKeyStrings.clientId)
              ?.toString() ??
          '';

      if (clientId.isEmpty) {
        errorMessage = "Client ID not found. Please relogin.";
        isLoading = false;
        update();
        return;
      }

      final String dateStr = DateFormat('yyyy-MM-dd').format(selectedDate);
      final int pageSize = limit ?? 10;
      final String currentQuery = searchQuery;

      if (currentQuery != searchQuery) {
        return;
      }

      final queryParams = <String, dynamic>{
        'status': 'A',
        'page': page.toString(),
        'limit': pageSize.toString(),
      };
      if (currentQuery.isNotEmpty) {
        queryParams['k'] = currentQuery;
      }

      if (appliedGender != null) {
        queryParams['gender'] = appliedGender;
      }
      if (appliedCourseId != null) {
        queryParams['course_id'] = appliedCourseId;
      }
      if (appliedClassId != null) {
        queryParams['class_id'] = appliedClassId;
      }
      if (appliedDivisionId != null) {
        queryParams['division_id'] = appliedDivisionId;
      }

      final response = await _repo.getHostelStudents(
        clientId: clientId,
        queryParams: queryParams,
      );

      if (currentOpId != _fetchOperationId) {
        return;
      }

      if (currentQuery != searchQuery) {
        return;
      }

      LoggerService.log('Controller received response (page $page): ${response != null ? "not null" : "null"}');
      if (response != null) {
        LoggerService.log('Response data (page $page): ${response.data?.length ?? 0} items');
        LoggerService.log('Response total: ${response.total}');
      }

      if (response == null) {
        LoggerService.error('Response is null - API call failed or returned null');
        errorMessage = "Failed to load students. Please check your connection and try again.";
        return;
      }

      final dataList = response.data ?? [];
      totalStudents = response.total ?? allStudents.length;

      if (isLoadMore) {
        allStudents.addAll(dataList);
      } else {
        allStudents = List.from(dataList);
      }

      final attendanceStatuses = await _repo.getHostelAttendanceStatuses(
        clientId: clientId,
        attendanceDate: dateStr,
        page: page,
        limit: pageSize,
      );

      for (var student in dataList) {
        final id = student.hostelAddmissionId ?? '';
        final userId = student.userId ?? '';
        if (id.isNotEmpty && userId.isNotEmpty) {
          final rawStatus = attendanceStatuses[userId];

          String normalized = 'A';
          if (rawStatus != null) {
            final upper = rawStatus.toUpperCase();
            if (upper == 'P' || upper == 'PRESENT') {
              normalized = 'P';
            } else if (upper == 'A' || upper == 'ABSENT') {
              normalized = 'A';
            } else if (upper == 'FH' || upper == 'FIRST HALF') {
              normalized = 'FH';
            } else if (upper == 'SH' || upper == 'SECOND HALF') {
              normalized = 'SH';
            }
          }

          attendanceMap[id] = normalized;
          originalAttendanceMap[id] = normalized;
        }
      }

      // Filter students to only those that have matching attendance
      if (currentQuery == searchQuery) {
        _filterStudents();
      }
    } catch (e) {
      print("Error fetching hostel students: $e");
      errorMessage = "An error occurred: $e";
    } finally {
      isLoading = false;
      isSearching = false;
      update(['students_list', 'search_control']);
    }
  }

  void _filterStudents() {
    final selectedDateOnly = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
    );

    filteredStudents = allStudents.where((student) {
      final id = student.hostelAddmissionId ?? '';
      if (id.isEmpty) return false;

      final onboardedDate = student.onboardedDate;
      if (onboardedDate != null) {
        final onboardedDateOnly = DateTime(
          onboardedDate.year,
          onboardedDate.month,
          onboardedDate.day,
        );

        if (selectedDateOnly.isBefore(onboardedDateOnly)) {
          return false;
        }
      }

      if (student.status == 'Offboarded') {
        return false;
      }
      return true;
    }).toList();
    update(['students_list']);
  }

  void setAttendanceDate(DateTime date) {
    selectedDate = date;
    update(['date_filter']);
    fetchHostelStudents(isInitialLoad: true);
  }

  void markAttendance(String hostelAddmissionId, String status) {
    if (status == 'P' || status == 'A' || status == 'FH' || status == 'SH') {
      attendanceMap[hostelAddmissionId] = status;
      update(['attendance_$hostelAddmissionId', 'filter_expansion']);

      final isPresent = status == 'P' || status == 'FH' || status == 'SH';
      String statusText = status == 'P'
          ? 'Present'
          : status == 'A'
              ? 'Absent'
              : status == 'FH'
                  ? 'Present (First Half)'
                  : 'Present (Second Half)';
      ToastServices.success(
        'Attendance Updated',
        'Marked as $statusText.',
      );} else {
    }
  }

  void setHalfAttendance(String hostelAddmissionId, String halfStatus) {
    // Allow setting half when status is already present (P, FH, or SH)
    final currentStatus = attendanceMap[hostelAddmissionId];
    if (currentStatus == 'P' || currentStatus == 'FH' || currentStatus == 'SH' || currentStatus == null) {
      if (halfStatus == 'FH' || halfStatus == 'SH' || halfStatus == 'P') {
        attendanceMap[hostelAddmissionId] = halfStatus;
        update(['attendance_$hostelAddmissionId', 'filter_expansion']);
      }
    }
  }

  String? getAttendanceStatus(String hostelAddmissionId) {
    return attendanceMap[hostelAddmissionId];
  }

  bool isAttendanceMarked(String hostelAddmissionId) {
    return attendanceMap.containsKey(hostelAddmissionId);
  }

  bool hasChanges() {
    if (attendanceMap.length != originalAttendanceMap.length) {
      return true;
    }

    for (var entry in attendanceMap.entries) {
      final originalValue = originalAttendanceMap[entry.key];

      if (originalValue != entry.value) {
        return true;
      }
    }
    return false;
  }

  void cancelChanges() {
    final changedIds = <String>[];
    for (var entry in attendanceMap.entries) {
      if (originalAttendanceMap[entry.key] != entry.value) {
        changedIds.add(entry.key);
      }
    }
    attendanceMap = Map.from(originalAttendanceMap);

    for (var id in changedIds) {
      update(['attendance_$id']);
    }

    update();
    update(['filter_expansion']);
    Get.back();
  }

  Future<void> submitAttendance() async {
    if (!hasChanges()) {
      ToastServices.error(
        'No Changes',
        'No attendance changes to save.',
      );
      return;
    }

    isSubmitting = true;
    update(['submit_button']);

    try {
      final clientId = GetStorage()
              .read(LocalStorageKeyStrings.clientId)
              ?.toString() ??
          '';

      if (clientId.isEmpty) {
        ToastServices.error(
          'Error',
          'Client ID not found. Please relogin.',
        );
        return;
      }

      // Prepare attendance payload as per API contract:
      // {
      //   "attendance_date": "YYYY-MM-DD",
      //   "users": [{ "user_id": "...", "status": "P" | "A" }, ...]
      // }
      final String dateStr = DateFormat('yyyy-MM-dd').format(selectedDate);


      final Map<String, String> admissionToUserId = {};
      for (final student in allStudents) {
        final admissionId = student.hostelAddmissionId;
        final userId = student.userId;
        if (admissionId != null &&
            admissionId.isNotEmpty &&
            userId != null &&
            userId.isNotEmpty) {
          admissionToUserId[admissionId] = userId;
        }
      }

      final List<Map<String, dynamic>> users = [];
      for (var entry in attendanceMap.entries) {
        final hostelAdmissionId = entry.key;
        final status = entry.value;
        final userId = admissionToUserId[hostelAdmissionId];
        if (userId != null && (status == 'P' || status == 'A' || status == 'FH' || status == 'SH')) {
          users.add({
            'user_id': userId,
            'status': status,
          });
        }
      }

      final attendanceData = {
        'attendance_date': dateStr,
        'users': users,
      };

      final success = await _repo.submitHostelAttendance(
        clientId: clientId,
        attendanceData: attendanceData,
      );

      if (success) {
        ToastServices.success(
          'Success',
          'Attendance submitted successfully.',
        );

        originalAttendanceMap = Map.from(attendanceMap);
        await fetchAttendanceCount();
        update(['filter_expansion']);
        Get.back();
      } else {
        ToastServices.error(
          'Error',
          'Failed to submit attendance. Please try again.',
        );
      }
    } catch (e) {
      //  LoggerService.error("Error submitting attendance: $e");
      // ToastServices.error(
      //   'Error',
      //   'An error occurred while submitting attendance.',
      // );
    } finally {
      isSubmitting = false;
      update(['submit_button']);
    }
  }

  void clearSearch() {
    _searchDebounceTimer?.cancel();

    // Remove listener to prevent double triggers during manual clear
    searchController.removeListener(_onSearchChanged);
    searchController.clear();
    searchQuery = '';
    searchController.addListener(_onSearchChanged);

    isSearching = true;
    update(['search_control', 'stats_section']);

    isLoading = true;
    allStudents.clear();
    filteredStudents.clear();
    attendanceMap.clear();
    originalAttendanceMap.clear();
    update(['students_list']);

    fetchHostelStudents(isInitialLoad: true);
  }

  void resetFilters() {
    isFilterExpanded = false;
    selectedGender = null;
    selectedCourseId = null;
    selectedCourseName = null;
    selectedClassId = null;
    selectedClassName = null;
    selectedDivisionId = null;
    selectedDivisionName = null;
    appliedGender = null;
    appliedCourseId = null;
    appliedCourseName = null;
    appliedClassId = null;
    appliedClassName = null;
    appliedDivisionId = null;
    appliedDivisionName = null;
    courseSearchController.clear();
    classSearchController.clear();
    divisionSearchController.clear();
    genderSearchController.clear();
    isCourseListVisible = false;
    isClassListVisible = false;
    isDivisionListVisible = false;
    isGenderListVisible = false;
    clearSearch();
    update(['filter_expansion', 'filter_badge', courseFilterKey, classFilterKey, divisionFilterKey]);
  }

  Future<void> fetchCourses({String? search}) async {
    isCoursesLoading = true;
    update([courseFilterKey]);

    try {
      final clientId = GetStorage().read(LocalStorageKeyStrings.clientId)?.toString() ?? '';
      final response = await _repo.getAllHostelCources(
        clientId: clientId,
        data: search != null ? {'k': search} : null,
      );

      if (response != null) {
        coursesList = response.courses;
      }
    } catch (e) {
      LoggerService.error('Error fetching courses: $e');
    } finally {
      isCoursesLoading = false;
      update([courseFilterKey]);
    }
  }

  void setGender(String? gender) {
    if (gender == null || gender.isEmpty) {
      selectedGender = null;
      genderSearchController.clear();
    } else {
      selectedGender = gender;
      genderSearchController.text = gender;
    }
    isGenderListVisible = false;
    update(['gender_filter']);
  }

  void toggleGenderList() {
    isGenderListVisible = !isGenderListVisible;
    if (isGenderListVisible) {
      isCourseListVisible = false;
      isClassListVisible = false;
      isDivisionListVisible = false;
    }
    update(['gender_filter', courseFilterKey, classFilterKey, divisionFilterKey]);
  }

  void setCourse(Course? course) {
    if (course == null) {
      selectedCourseId = null;
      selectedCourseName = null;
      courseSearchController.clear();
    } else {
      selectedCourseId = course.id;
      selectedCourseName = course.courseName;
      courseSearchController.text = course.courseName;
    }
    isCourseListVisible = false;
    update([courseFilterKey]);
  }

  void toggleCourseList() {
    isCourseListVisible = !isCourseListVisible;
    if (isCourseListVisible) {
      isGenderListVisible = false;
      isClassListVisible = false;
      isDivisionListVisible = false;
    }
    update(['gender_filter', courseFilterKey, classFilterKey, divisionFilterKey]);
  }

  void onCourseSearchChanged(String val) {
    selectedCourseId = null;
    selectedCourseName = null; 
    
    _courseDebounceTimer?.cancel();
    _courseDebounceTimer = Timer(const Duration(milliseconds: 500), () {
      fetchCourses(search: val);
    });
    if (!isCourseListVisible) {
      isCourseListVisible = true;
      update([courseFilterKey]);
    }
  }

  void onCourseSelected(Course course) {
    setCourse(course);
  }

  void applyFilterSettings() {
    appliedGender = selectedGender;
    appliedCourseId = selectedCourseId;
    appliedCourseName = selectedCourseName;
    appliedClassId = selectedClassId;
    appliedClassName = selectedClassName;
    appliedDivisionId = selectedDivisionId;
    appliedDivisionName = selectedDivisionName;
    fetchHostelStudents(isInitialLoad: true);
    update(['filter_badge']);
  }

  void syncFilters() {
    selectedGender = appliedGender;
    selectedCourseId = appliedCourseId;
    selectedCourseName = appliedCourseName;
    selectedClassId = appliedClassId;
    selectedClassName = appliedClassName;
    selectedDivisionId = appliedDivisionId;
    selectedDivisionName = appliedDivisionName;

    if (selectedCourseName != null) {
      courseSearchController.text = selectedCourseName!;
    } else {
      courseSearchController.clear();
    }
    if (selectedClassName != null) {
      classSearchController.text = selectedClassName!;
    } else {
      classSearchController.clear();
    }
    if (selectedDivisionName != null) {
      divisionSearchController.text = selectedDivisionName!;
    } else {
      divisionSearchController.clear();
    }
    if (selectedGender != null) {
      genderSearchController.text = selectedGender!;
    } else {
      genderSearchController.clear();
    }
    isCourseListVisible = false;
    isClassListVisible = false;
    isDivisionListVisible = false;
    isGenderListVisible = false;
    update(['gender_filter', courseFilterKey, classFilterKey, divisionFilterKey]);
  }

  int get activeFilterCount {
    int count = 0;
    if (selectedGender != null) count++;
    if (selectedCourseId != null) count++;
    if (selectedClassId != null) count++;
    if (selectedDivisionId != null) count++;
    return count;
  }

  int get appliedFilterCount {
    int count = 0;
    if (appliedGender != null) count++;
    if (appliedCourseId != null) count++;
    if (appliedClassId != null) count++;
    if (appliedDivisionId != null) count++;
    return count;
  }

  void clearGender() {
    selectedGender = null;
    appliedGender = null;
    genderSearchController.clear();
    isGenderListVisible = false;
    fetchHostelStudents(isInitialLoad: true);
    update(['gender_filter', 'filter_badge']);
  }

  void clearCourse() {
    selectedCourseId = null;
    selectedCourseName = null;
    appliedCourseId = null;
    appliedCourseName = null;
    courseSearchController.clear();
    isCourseListVisible = false;
    fetchHostelStudents(isInitialLoad: true);
    update([courseFilterKey, 'filter_badge']);
  }

  void clearClass() {
    selectedClassId = null;
    selectedClassName = null;
    appliedClassId = null;
    appliedClassName = null;
    classSearchController.clear();
    isClassListVisible = false;
    fetchHostelStudents(isInitialLoad: true);
    update([classFilterKey, 'filter_badge']);
  }

  void clearDivision() {
    selectedDivisionId = null;
    selectedDivisionName = null;
    appliedDivisionId = null;
    appliedDivisionName = null;
    divisionSearchController.clear();
    isDivisionListVisible = false;
    fetchHostelStudents(isInitialLoad: true);
    update([divisionFilterKey, 'filter_badge']);
  }

  Future<void> fetchClasses({String? search}) async {
    isClassesLoading = true;
    update([classFilterKey]);

    try {
      final clientId = GetStorage().read(LocalStorageKeyStrings.clientId)?.toString() ?? '';
      final response = await _repo.getclasses(
        clientId: clientId,
        data: search != null ? {'k': search} : null,
      );

      if (response != null) {
        classesList = response.classrooms;
      }
    } catch (e) {
      LoggerService.error('Error fetching classes: $e');
    } finally {
      isClassesLoading = false;
      update([classFilterKey]);
    }
  }

  void setClass(Classroom? classroom) {
    if (classroom == null) {
      selectedClassId = null;
      selectedClassName = null;
      classSearchController.clear();
    } else {
      selectedClassId = classroom.id;
      selectedClassName = classroom.className;
      classSearchController.text = classroom.className;
    }
    isClassListVisible = false;
    update([classFilterKey]);
  }

  void toggleClassList() {
    isClassListVisible = !isClassListVisible;
    if (isClassListVisible) {
      isGenderListVisible = false;
      isCourseListVisible = false;
      isDivisionListVisible = false;
    }
    update(['gender_filter', courseFilterKey, classFilterKey, divisionFilterKey]);
  }

  void onClassSearchChanged(String val) {
    selectedClassId = null;
    selectedClassName = null;
    _classDebounceTimer?.cancel();
    _classDebounceTimer = Timer(const Duration(milliseconds: 500), () {
      fetchClasses(search: val);
    });
    if (!isClassListVisible) {
      isClassListVisible = true;
      update([classFilterKey]);
    }
  }

  void onClassSelected(Classroom classroom) {
    setClass(classroom);
  }

  Future<void> fetchDivisions({String? search}) async {
    isDivisionsLoading = true;
    update([divisionFilterKey]);

    try {
      final clientId = GetStorage().read(LocalStorageKeyStrings.clientId)?.toString() ?? '';
      final response = await _repo.getdevision(
        clientId: clientId,
        data: search != null ? {'k': search} : null,
      );

      if (response != null) {
        divisionsList = response.divisions;
      }
    } catch (e) {
      LoggerService.error('Error fetching divisions: $e');
    } finally {
      isDivisionsLoading = false;
      update([divisionFilterKey]);
    }
  }

  void setDivision(Division? division) {
    if (division == null) {
      selectedDivisionId = null;
      selectedDivisionName = null;
      divisionSearchController.clear();
    } else {
      selectedDivisionId = division.id;
      selectedDivisionName = division.division;
      divisionSearchController.text = division.division;
    }
    isDivisionListVisible = false;
    update([divisionFilterKey]);
  }

  void toggleDivisionList() {
    isDivisionListVisible = !isDivisionListVisible;
    if (isDivisionListVisible) {
      isGenderListVisible = false;
      isCourseListVisible = false;
      isClassListVisible = false;
    }
    update(['gender_filter', courseFilterKey, classFilterKey, divisionFilterKey]);
  }

  void onDivisionSearchChanged(String val) {
    selectedDivisionId = null;
    selectedDivisionName = null;
    _divisionDebounceTimer?.cancel();
    _divisionDebounceTimer = Timer(const Duration(milliseconds: 500), () {
      fetchDivisions(search: val);
    });
    if (!isDivisionListVisible) {
      isDivisionListVisible = true;
      update([divisionFilterKey]);
    }
  }

  void onDivisionSelected(Division division) {
    setDivision(division);
  }

  Future<void> refreshData() async {
    isLoading = true;
    errorMessage = null;
    allStudents.clear();
    filteredStudents.clear();
    attendanceMap.clear();
    originalAttendanceMap.clear();

    update(['students_list']);
    resetUIState();
    await fetchHostelStudents(isInitialLoad: true, isRefresh: true);
    await fetchAttendanceCount();
  }

  void previousMonth() {
    currentMonth = DateTime(currentMonth.year, currentMonth.month - 1, 1);
    update(['month_year_selector']);
  }

  void nextMonth() {
    currentMonth = DateTime(currentMonth.year, currentMonth.month + 1, 1);
    update(['month_year_selector']);
  }

  void updateYear(int year) {
    currentMonth = DateTime(year, currentMonth.month, 1);
    update(['month_year_selector']);
  }

  Future<List<student_attendance.Datum>> fetchBottomSheetAttendance({
    required bool isPresentTab,
    int page = 1,
    int limit = 10,
    String? search,
    bool isLoadMore = false,
  }) async {
    final effectiveSearch = (search ?? '');
    if (isPresentTab) {
      if (isLoadMore) {
        if (!presentBottomSheetHasMore || isBottomSheetPaginating) {
          return presentBottomSheetStudents;
        }
        page = page > 1 ? page : presentBottomSheetPage + 1;
      } else {
        presentBottomSheetPage = 1;
        presentBottomSheetTotalRecords = 0;
        presentBottomSheetHasMore = true;
        presentBottomSheetSearchQuery = effectiveSearch;
      }
    } else {
      if (isLoadMore) {
        if (!absentBottomSheetHasMore || isBottomSheetPaginating) {
          return absentBottomSheetStudents;
        }
        page = page > 1 ? page : absentBottomSheetPage + 1;
      } else {
        absentBottomSheetPage = 1;
        absentBottomSheetTotalRecords = 0;
        absentBottomSheetHasMore = true;
        absentBottomSheetSearchQuery = effectiveSearch;
      }
    }

    if (isLoadMore) {
      isBottomSheetPaginating = true;
    } else {
      isBottomSheetLoading = true;
    }
    update([bottomSheetStudentsKey]);

    try {
      final clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId)?.toString() ?? '';

      final response = await _repo.getHostelAttendanceForBottomSheet(
        clientId: clientId,
        status: isPresentTab ? 'present' : 'absent',
        page: page,
        limit: limit,
        search: effectiveSearch,
      );

      final list = response?.data ?? <student_attendance.Datum>[];
      final totalRecords = response?.pagination.total ?? list.length;
      final currentPage = response?.pagination.page ?? page;
      final totalPages = response?.pagination.totalPages ?? currentPage;
      final hasMore = currentPage < totalPages;

      if (isPresentTab) {
        if (isLoadMore) {
          presentBottomSheetStudents.addAll(list);
        } else {
          presentBottomSheetStudents = list;
        }
        presentBottomSheetPage = currentPage;
        presentBottomSheetTotalRecords = totalRecords;
        presentBottomSheetHasMore = hasMore;
      } else {
        if (isLoadMore) {
          absentBottomSheetStudents.addAll(list);
        } else {
          absentBottomSheetStudents = list;
        }
        absentBottomSheetPage = currentPage;
        absentBottomSheetTotalRecords = totalRecords;
        absentBottomSheetHasMore = hasMore;
      }

      return isPresentTab
          ? presentBottomSheetStudents
          : absentBottomSheetStudents;
    } catch (e) {
      LoggerService.error('Error in fetchBottomSheetAttendance: $e');
      return [];
    } finally {
      isBottomSheetLoading = false;
      isBottomSheetPaginating = false;
      update([bottomSheetStudentsKey]);
    }
  }

  Future<void> handleBottomSheetPagination({
    required bool isPresentTab,
    required double pixels,
    required double maxScrollExtent,
  }) async {
    if (pixels < maxScrollExtent - 120) return;

    final hasMore =
        isPresentTab ? presentBottomSheetHasMore : absentBottomSheetHasMore;
    final searchQuery = isPresentTab
        ? presentBottomSheetSearchQuery
        : absentBottomSheetSearchQuery;

    if (!hasMore || isBottomSheetPaginating) return;

    await fetchBottomSheetAttendance(
      isPresentTab: isPresentTab,
      limit: 10,
      search: searchQuery,
      isLoadMore: true,
    );
  }

  Future<void> fetchBottomSheetAttendancePaginated({
    required bool isPresentTab,
    required int page,
    required int pageSize,
  }) async {
    final searchQuery = isPresentTab
        ? presentBottomSheetSearchQuery
        : absentBottomSheetSearchQuery;

    await fetchBottomSheetAttendance(
      isPresentTab: isPresentTab,
      page: page,
      limit: pageSize,
      search: searchQuery,
      isLoadMore: page > 1,
    );
  }

  Future<void> fetchAttendanceCount() async {
    try {
      final clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId)?.toString() ?? '';

      final response = await _repo.getHostelAttendanceCount(clientId: clientId);
      if (response == null) return;

      studentCountModel = response;
      presentCount = response.data.present;
      absentCount = response.data.absent;
      totalCount = response.data.total;

      update([studentCountKey]);
    } catch (e) {
      LoggerService.error('Error in fetchAttendanceCount: $e');
    }
  }

  String getBottomSheetReadableStatus({
    required String rawStatus,
    required String displayStatus,
    required String fallbackStatus,
  }) {
    final status = rawStatus.trim().toUpperCase();
    if (status == 'FH') {
      return 'First Half Present';
    } else if (status == 'SH') {
      return 'Second Half Present';
    }

    if (Get.isRegistered<CalendarController>()) {
      final calendarController = Get.find<CalendarController>();
      return calendarController.getReadableStatus(rawStatus.trim());
    }
    return displayStatus.trim().isNotEmpty ? displayStatus : fallbackStatus;
  }

  Color getBottomSheetStatusColor(String rawStatus) {
    final status = rawStatus.trim().toUpperCase();
    if (status == 'FH') {
      return const Color(0xffffc107);
    } else if (status == 'SH') {
      return const Color(0xff4fc3f7);
    }

    if (Get.isRegistered<CalendarController>()) {
      final calendarController = Get.find<CalendarController>();
      return calendarController.getColorForStatus(rawStatus.trim());
    }
    return Colors.white;
  }
}
