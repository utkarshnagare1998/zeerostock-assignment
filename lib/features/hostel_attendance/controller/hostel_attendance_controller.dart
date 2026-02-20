import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import '../../dashboard/controller/calendar_controller.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../model/get_hostel_cources_model.dart';
import '../model/student_count_model.dart';
import '../model/hostel_attendance_data_model.dart';
import '../model/student_attendence_model.dart' as student_attendance;
import '../repo/hostel_attendance_repo.dart';

class HostelAttendanceController extends GetxController {
  static String studentCountKey = "student_count";
  static String bottomSheetStudentsKey = "bottomsheet_students";
  static String courseFilterKey = "course_filter";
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
  bool isCoursesLoading = false;

  DateTime selectedDate = DateTime.now();
  DateTime currentMonth = DateTime.now();
  TextEditingController searchController = TextEditingController();
  TextEditingController courseSearchController = TextEditingController();
  TextEditingController genderSearchController = TextEditingController();
  FocusNode searchFocusNode = FocusNode();
  String searchQuery = '';
  bool isCourseListVisible = false;
  bool isGenderListVisible = false;
  Timer? _searchDebounceTimer;
  Timer? _courseDebounceTimer;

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
    genderSearchController.dispose();
    searchFocusNode.dispose();
    super.dispose();
  }
  void resetUIState() {
    isFilterExpanded = false;
    searchController.clear();
    courseSearchController.clear();
    genderSearchController.clear();
    searchQuery = '';
    _searchDebounceTimer?.cancel();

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

  Future<void> fetchHostelStudents({
    bool isInitialLoad = false,
    bool isRefresh = false,
  }) async {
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

      const int pageSize = 10;
      int page = 1;
      bool hasMore = true;

      final String currentQuery = searchQuery;

      while (hasMore) {
        if (currentQuery != searchQuery) {
           LoggerService.log('Search query changed from "$currentQuery" to "$searchQuery". Aborting fetch.');
          break;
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

        final response = await _repo.getHostelStudents(
          clientId: clientId,
          queryParams: queryParams,
        );

        if (currentQuery != searchQuery) {
          break;
        }

        LoggerService.log('Controller received response (page $page): ${response != null ? "not null" : "null"}');
        if (response != null) {
          LoggerService.log('Response data (page $page): ${response.data?.length ?? 0} items');
          LoggerService.log('Response total: ${response.total}');
        }

        if (response == null) {
          LoggerService.error('Response is null - API call failed or returned null');
          errorMessage = "Failed to load students. Please check your connection and try again.";
          break;
        }

        final dataList = response.data ?? [];
        if (dataList.isEmpty) {
          LoggerService.log('Response data is empty for page $page');
          hasMore = false;
          break;
        }

        allStudents.addAll(dataList);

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
            final rawStatus =
                attendanceStatuses[userId] ?? student.hostelAttendance?.status;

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

        final total = response.total ?? allStudents.length;
        if (allStudents.length >= total) {
          hasMore = false;
        } else {
          page++;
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
    appliedGender = null;
    appliedCourseId = null;
    appliedCourseName = null;
    courseSearchController.clear();
    genderSearchController.clear();
    isCourseListVisible = false;
    isGenderListVisible = false;
    clearSearch();
    update(['filter_expansion', 'filter_badge', courseFilterKey]);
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
    if (gender == null) {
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
    }
    update(['gender_filter', courseFilterKey]);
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
    }
    update(['gender_filter', courseFilterKey]);
  }

  void onCourseSearchChanged(String val) {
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
    fetchHostelStudents(isInitialLoad: true);
    update(['filter_badge']);
  }

  void syncFilters() {
    selectedGender = appliedGender;
    selectedCourseId = appliedCourseId;
    selectedCourseName = appliedCourseName;
    if (selectedCourseName != null) {
      courseSearchController.text = selectedCourseName!;
    } else {
      courseSearchController.clear();
    }
    if (selectedGender != null) {
      genderSearchController.text = selectedGender!;
    } else {
      genderSearchController.clear();
    }
    isCourseListVisible = false;
    isGenderListVisible = false;
    update(['gender_filter', courseFilterKey]);
  }

  int get activeFilterCount {
    int count = 0;
    if (selectedGender != null) count++;
    if (selectedCourseId != null) count++;
    return count;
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
    final effectiveSearch = (search ?? '').trim();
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
    if (Get.isRegistered<CalendarController>()) {
      final calendarController = Get.find<CalendarController>();
      return calendarController.getReadableStatus(rawStatus.trim());
    }
    return displayStatus.trim().isNotEmpty ? displayStatus : fallbackStatus;
  }

  Color getBottomSheetStatusColor(String rawStatus) {
    if (Get.isRegistered<CalendarController>()) {
      final calendarController = Get.find<CalendarController>();
      return calendarController.getColorForStatus(rawStatus.trim());
    }
    return Colors.white;
  }
}
