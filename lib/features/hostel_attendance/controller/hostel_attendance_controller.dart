import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../model/hostel_attendance_data_model.dart';
import '../repo/hostel_attendance_repo.dart';

class HostelAttendanceController extends GetxController {
  final HostelAttendanceRepo _repo = HostelAttendanceRepo();

  bool isLoading = false;
  bool isSearching = false; 
  bool isSubmitting = false;
  bool isFilterExpanded = false; 
  List<Datum> allStudents = [];
  List<Datum> filteredStudents = [];
  int currentPage = 1;
  int pageSize = 10;
  int totalRecords = 0;
  String? errorMessage;

  DateTime selectedDate = DateTime.now();
  TextEditingController searchController = TextEditingController();
  String searchQuery = '';
  Timer? _searchDebounceTimer; 

  Map<String, String> attendanceMap = {}; 
  Map<String, String> originalAttendanceMap = {}; 

  @override
  void onInit() {
    super.onInit();
    searchController.addListener(_onSearchChanged);
    fetchHostelStudents(isInitialLoad: true);
  }

  @override
  void dispose() {
    _searchDebounceTimer?.cancel();
    searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    final newQuery = searchController.text.trim();
    _searchDebounceTimer?.cancel();

    if (newQuery.isEmpty && searchQuery.isEmpty) {
      return;
    }

    if (newQuery.isEmpty) {
      searchQuery = '';
      fetchHostelStudents(isInitialLoad: true);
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
    update(['search_loading']);
    
    try {
      currentPage = 1;
      allStudents.clear();
      filteredStudents.clear();
      attendanceMap.clear();
      originalAttendanceMap.clear();

      await fetchHostelStudents(
        isInitialLoad: false,
        page: currentPage,
        limit: pageSize,
      );
    } finally {
      isSearching = false;
      update(['search_loading']);
    }
  }
  void toggleFilterExpansion() {
    isFilterExpanded = !isFilterExpanded;
    update(['filter_expansion']);
  }
  Future<void> fetchHostelStudents({
    bool isInitialLoad = false,
    int? page,
    int? limit,
    bool isRefresh = false, 
  }) async {
    if (isInitialLoad && !isRefresh) {
      isLoading = true;
      currentPage = 1;
      allStudents.clear();
      filteredStudents.clear();
      attendanceMap.clear();
      originalAttendanceMap.clear();
      update();
    } else if (isRefresh) {
      currentPage = 1;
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

      final queryParams = <String, dynamic>{
        'status': 'A', 
        'page': (page ?? currentPage).toString(),
        'limit': (limit ?? pageSize).toString(),
      };
      if (searchQuery.isNotEmpty) {
        queryParams['k'] = searchQuery;
      }

      final response = await _repo.getHostelStudents(
        clientId: clientId,
        queryParams: queryParams,
      );
      
      LoggerService.log('Controller received response: ${response != null ? "not null" : "null"}');
      if (response != null) {
        LoggerService.log('Response data: ${response.data?.length ?? 0} items');
        LoggerService.log('Response total: ${response.total}');
      }
      
      final String dateStr = DateFormat('yyyy-MM-dd').format(selectedDate);
      final attendanceStatuses = await _repo.getHostelAttendanceStatuses(
        clientId: clientId,
        attendanceDate: dateStr,
        page: page ?? currentPage,
        limit: limit ?? pageSize,
      );

      if (response != null) {
        final dataList = response.data ?? [];
        
        if (dataList.isEmpty) {
          LoggerService.log('Response data is empty');
          allStudents.clear();
          filteredStudents.clear();
          totalRecords = 0;
          errorMessage = null;
          _filterStudents();
        } else {
          if (isInitialLoad || isRefresh) {
            allStudents = dataList;
            totalRecords = response.total ?? dataList.length;
            if (isRefresh) {
              attendanceMap.clear();
              originalAttendanceMap.clear();
            }
          } else {
            allStudents.addAll(dataList);
          }

          for (var student in dataList) {
          final id = student.hostelAddmissionId ?? '';
          if (id.isNotEmpty) {
            final rawStatus =
                attendanceStatuses[id] ?? student.hostelAttendance?.status;

            if (rawStatus == null) continue;

            final upper = rawStatus.toUpperCase();
            String? normalized;
            if (upper == 'P' || upper == 'PRESENT') {
              normalized = 'P';
            } else if (upper == 'A' || upper == 'ABSENT') {
              normalized = 'A';
            }

            if (normalized != null) {
              attendanceMap[id] = normalized;
              originalAttendanceMap[id] = normalized;
            }
          }
          
          _filterStudents();
          errorMessage = null;
        }
        }
      } else {
        LoggerService.error('Response is null - API call failed or returned null');
        errorMessage = "Failed to load students. Please check your connection and try again.";
      }
    } catch (e) {
      print("Error fetching hostel students: $e");
      errorMessage = "An error occurred: $e";
    } finally {
      isLoading = false;
      isSearching = false;
      update();
    }
  }

  Future<void> fetchStudentsForPagination(int page, int pageSize) async {
    currentPage = page;
    await fetchHostelStudents(page: page, limit: pageSize);
  }

  void _filterStudents() {
    filteredStudents = List.from(allStudents);
    update();
  }

  void setAttendanceDate(DateTime date) {
    selectedDate = date;
    update(['date_filter']);
    fetchHostelStudents(isInitialLoad: true);
  }

  void markAttendance(String hostelAddmissionId, String status) {
    if (status == 'P' || status == 'A') {
      attendanceMap[hostelAddmissionId] = status;
      update(['attendance_$hostelAddmissionId', 'filter_expansion']);

      final isPresent = status == 'P';
      ToastServices.success(
        'Attendance Updated',
        'Marked as ${isPresent ? 'Present' : 'Absent'}.',
      );
    }
  }

  String? getAttendanceStatus(String hostelAddmissionId) {
    return attendanceMap[hostelAddmissionId];
  }

  bool isAttendanceMarked(String hostelAddmissionId) {
    return attendanceMap.containsKey(hostelAddmissionId);
  }

  bool hasChanges() {
    if (attendanceMap.length != originalAttendanceMap.length) return true;
    
    for (var entry in attendanceMap.entries) {
      if (originalAttendanceMap[entry.key] != entry.value) {
        return true;
      }
    }
    return false;
  }

  void cancelChanges() {
    attendanceMap = Map.from(originalAttendanceMap);
    update();
    Get.back();
  }

  Future<void> submitAttendance() async {
    if (!hasChanges()) {
      ToastServices.info(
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
        if (userId != null && (status == 'P' || status == 'A')) {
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
        Get.back();
      } else {
        ToastServices.error(
          'Error',
          'Failed to submit attendance. Please try again.',
        );
      }
    } catch (e) {
       LoggerService.error("Error submitting attendance: $e");
      ToastServices.error(
        'Error',
        'An error occurred while submitting attendance.',
      );
    } finally {
      isSubmitting = false;
      update(['submit_button']);
    }
  }

  void clearSearch() {
    _searchDebounceTimer?.cancel();
    searchController.clear();
    searchQuery = '';
    fetchHostelStudents(isInitialLoad: true);
  }

  Future<void> refreshData() async {
    await fetchHostelStudents(isInitialLoad: true, isRefresh: true);
  }
}