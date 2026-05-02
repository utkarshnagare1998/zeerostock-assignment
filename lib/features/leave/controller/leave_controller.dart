import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart' as dio;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:file_picker/file_picker.dart';
import 'package:go_router/go_router.dart';
// ignore: depend_on_referenced_packages
import 'package:http_parser/http_parser.dart' as http_parser;

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/dependency_locator.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/navigation/app_routes.dart';
import '../../../utils/networks/app_interceptor.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../../utils/widgets/loader/show_loading_dialog.dart';
import '../../../utils/widgets/loader/show_loading_dialog.dart'
    as ShowLoadingDialog;
import '../../bottom_nav_bar/bottom_nav_bar_controller.dart';
import '../../dashboard/controller/calendar_controller.dart';
import '../../dashboard/controller/shift_controller.dart';
import '../../dashboard/model/attendance_response_model.dart';
import '../../profile/controller/profile_controller.dart';
// import '../../document/model/document_model.dart';
// import '../../document/repo/document_repo.dart'
//     hide DocumentUploadResponse, DocumentUploadData;
import '../../holiday_calendar/controller/holiday_calendar_controller.dart';
import '../model/get_count_response_model.dart';
import '../model/get_manager_response_model.dart';
import '../model/leave_request_response_model.dart';
import '../model/regularization_response_model.dart';
import '../model/compensatory_off_response_model.dart';
import '../repo/leave_repo.dart';
import '../widget/delete_confirmation_dialog.dart';
import '../../leave_request/controller/leave_request_controller.dart';
import '../../leave_request/model/leave_approve_reject_model.dart'
    as leave_request_model;
import '../../leave/model/get_my_own_break_attachment_model.dart'
    as own_break_model;
import '../../leave/model/get_hybrid_requests_model.dart' as hybrid_model;
import '../../leave/model/get_outdoor_duty_requests_model.dart' as od_model;
import '../../regulation_request/repo/regulation_repo.dart';
import '../model/invalid_attendance_response_model.dart';

class LeaveController extends GetxController {
  final ILeaveRepo _leaveRepo = LeaveRepo();
  // widget rebuild key
  final String leaveShimmerKey = 'calendarShimmerKey';
  static const String uiUpdate = 'uiUpdate';
  static const String leaveDataWidgetKey = 'leaveDataWidgetKey';
  static const String checkApplyScreen = 'checkApplyScreen';
  static const String leaveRequestWidgetKey = 'leaveRequestWidgetKey';
  static const String leaveCountWidgetKey = 'leaveCountWidgetKey';
  static const String managerDropdownKey = 'manager';
  static const String regularizationWidgetKey = 'regularizationWidgetKey';
  static const String compensatoryOffWidgetKey = 'compensatoryOffWidgetKey';
  static const String breakAdjustmentWidgetKey = 'breakAdjustmentWidgetKey';
  static const String hybridWorkWidgetKey = 'hybridWorkWidgetKey';
  static const String invalidAttendanceWidgetKey = 'invalidAttendanceWidgetKey';
  static const String hybridFormKey = 'hybridForm';
  static const String outdoorDutyFormKey = 'outdoorDutyForm';
  static const String outdoorDutyCancelFormKey = 'outdoorDutyCancelForm';
  static const String outdoorDutyWidgetKey = 'outdoorDutyWidgetKey';


  final TextEditingController reasonController = TextEditingController();

  bool isLoading = true;
  bool isLoaddingCount = true;
  String? searchManagerId;
  bool enableApplyButton = false;
  bool isDropdownOpen = false;

  // Document uploading states
  bool isUploading = false;
  bool isSubmitting = false;
  double uploadProgress = 0.0;
  String? selectedFileName;
  bool isFileButtonDisabled = false;

  // Tab management
  int selectedTabIndex = 0;
  final List<DocumentUploadData> uploadedFiles = [];
  String? existingAttachmentKey;

  // Regularization data
  List<RegularizationData> regularizationData = [];
  bool isLoadingRegularization = false;
  int regularizationTotalItems = 0;
  int regularizationCurrentPage = 1;
  int regularizationLastFetchedPage = 0;
  bool isFetchingMoreRegularization = false;
  bool leaveCancleReason = false;

  // Compensatory Off data
  List<CompensatoryOffData> compensatoryOffData = [];
  bool isLoadingCompensatoryOff = false;
  int compensatoryOffTotalItems = 0;
  int compensatoryOffCurrentPage = 1;
  int compensatoryOffLastFetchedPage = 0;
  bool isFetchingMoreCompensatoryOff = false;

  // Break Adjustment data
  List<own_break_model.Datum> breakAdjustmentData = [];
  bool isLoadingBreakAdjustment = false;
  int breakAdjustmentTotalItems = 0;
  int breakAdjustmentCurrentPage = 1;
  int breakAdjustmentLastFetchedPage = 0;
  bool isFetchingMoreBreakAdjustment = false;

  List<hybrid_model.Datum> hybridWorkData = [];
  bool isLoadingHybridWork = false;
  int hybridWorkTotalItems = 0;
  int hybridWorkCurrentPage = 1;
  int hybridWorkLastFetchedPage = 0;
  bool isFetchingMoreHybridWork = false;

  // Invalid Attendance data
  List<InvalidAttendanceData> invalidAttendanceData = [];
  bool isLoadingInvalidAttendance = false;
  int invalidAttendanceTotalItems = 0;
  int invalidAttendanceCurrentPage = 1;
  int invalidAttendanceLastFetchedPage = 0;
  bool isFetchingMoreInvalidAttendance = false;

  // Outdoor Duty
  List<od_model.Datum> outdoorDutyRequests = [];
  bool isLoadingOutdoorDuty = false;
  int outdoorDutyTotalItems = 0;
  int outdoorDutyCurrentPage = 1;
  int outdoorDutyLastFetchedPage = 0;
  bool isFetchingMoreOutdoorDuty = false;

  bool isHybridEditMode = false;
  String? editingHybridId = null;
  bool isOutdoorDuty = false;

  DateTime? outdoorDutyStartDate;
  DateTime? outdoorDutyEndDate;
  String outdoorDutyStartDateError = '';
  String outdoorDutyEndDateError = '';
  String outdoorDutyReasonError = '';
  String outdoorDutyCancelReasonError = '';
  final TextEditingController outdoorDutyReasonController =
      TextEditingController();
  final TextEditingController outdoorDutyCancelReasonController =
      TextEditingController();
 

  final IRegulationRepo _regulationRepo = RegulationRepo();

  void showOutdoorDutyDeleteConfirmation(BuildContext context, String id) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return DeleteConfirmationDialog(
          title: 'Delete Outdoor Duty Request',
          message: 'Are you sure you want to delete this outdoor duty request?',
          onCancel: () {
            LocalStorageKeyStrings.appNavKey.currentContext!.pop();
          },
          onConfirm: () {
            deleteOutdoorDutyRequest(id);
            LocalStorageKeyStrings.appNavKey.currentContext!.pop();
          },
        );
      },
    );
  }

  Future<void> openCancelOutdoorDutyRequest(
      BuildContext context, String requestId) async {
    try {
      final String clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId) ?? '';
      final details = await _leaveRepo.getOutdoorDutyDetails(
          clientId: clientId, requestId: requestId);

      if (details != null && details.data != null) {
        outdoorDutyStartDate = details.data.workStartDate;
        outdoorDutyEndDate = details.data.workEndDate;
        outdoorDutyCancelReasonController.clear();
        outdoorDutyCancelReasonError = '';

        update([outdoorDutyCancelFormKey]);
        context.push(AppRoutes.outdoorDutyCancelScreen, extra: requestId);
      }
    } catch (e) {
      ToastServices.error("Error", "Failed to fetch request details");
    }
  }

  Future<void> submitCancelOutdoorDutyRequest(String requestId) async {
    if (outdoorDutyCancelReasonController.text.trim().isEmpty) {
      outdoorDutyCancelReasonError = "Please provide a reason for cancellation";
      update([outdoorDutyCancelFormKey]);
      return;
    }
    outdoorDutyCancelReasonError = '';

    try {
      final String clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId) ?? '';
      final String userId =
          GetStorage().read(LocalStorageKeyStrings.loggedInUserId) ?? '';
      final Map<String, dynamic> data = {
        'reason': outdoorDutyCancelReasonController.text.trim(),
        'status': 'C',
        'user_id': userId,
      };

      final response = await _leaveRepo.cancelOutdoorDutyRequest(
          clientId: clientId, requestId: requestId, data: data);

      String? apiMessage;
      if (response != null && response is Map<String, dynamic>) {
        apiMessage = response['message']?.toString();
      }

      ToastServices.success("Success", apiMessage.toString());
      LocalStorageKeyStrings.appNavKey.currentContext!.pop();
      await getOutdoorDutyData(isInitial: true);
    } catch (e) {
      ToastServices.error("Error", e.toString());
    }
  }

  bool get isLeaveTypeSelected => selectedLeaveType != null;

  @override
  void onInit() {
    // Reset tab selection to default (Leave tab)
    selectedTabIndex = 0;

    getAllLeaveRequest();
    getAllManagerResponse();
    getAllLeaveCount();
    refreshingLeaveData();
    reasonController.addListener(
      () {
        reason = reasonController.text.trim();
      },
    );
    hybridReasonController.addListener(() {
      if (hybridReasonController.text.trim().isNotEmpty && hybridReasonError.isNotEmpty) {
        hybridReasonError = '';
        update([hybridFormKey]);
      }
    });

    super.onInit();
    Timer(const Duration(seconds: 1), () {
      isLoading = false;
      update([leaveShimmerKey]);
    });
  }

  String? expandedInfoKey;

  void toggleInfoExpansion(String key) {
    if (expandedInfoKey == key) {
      expandedInfoKey = null;
    } else {
      expandedInfoKey = key;
    }
    update([regularizationWidgetKey, compensatoryOffWidgetKey, leaveRequestWidgetKey, breakAdjustmentWidgetKey, hybridWorkWidgetKey]);
  }

  bool isInfoExpanded(String key) {
    return expandedInfoKey == key;
  }

  void toggleCardExpansion(int index) {
    if (expandedCardIndex == index) {
      expandedCardIndex = null;
    } else {
      expandedCardIndex = index;
      expandedInfoKey = null;
    }
    update([regularizationWidgetKey, compensatoryOffWidgetKey, leaveRequestWidgetKey, breakAdjustmentWidgetKey, hybridWorkWidgetKey]);
  }

  int? expandedCancelReasonIndex;
  int? expandedRejectedReasonIndex;

  void toggleCancelReasonExpansion(int index) {
    if (expandedCancelReasonIndex == index) {
      expandedCancelReasonIndex = null;
    } else {
      expandedCancelReasonIndex = index;
    }
    update([regularizationWidgetKey]);
  }

  bool isCancelReasonExpanded(int index) {
    return expandedCancelReasonIndex == index;
  }

  void toggleRejectedReasonExpansion(int index) {
    if (expandedRejectedReasonIndex == index) {
      expandedRejectedReasonIndex = null;
    } else {
      expandedRejectedReasonIndex = index;
    }
    update([hybridWorkWidgetKey, outdoorDutyWidgetKey]);
  }

  bool isRejectedReasonExpanded(int index) {
    return expandedRejectedReasonIndex == index;
  }

  int? expandedLeaveTypeIndex;

  void toggleLeaveTypeCardExpansion(int index) {
    if (expandedLeaveTypeIndex == index) {
      expandedLeaveTypeIndex = null;
    } else {
      expandedLeaveTypeIndex = index;
    }
    update([leaveCountWidgetKey]);
  }

  bool isLeaveTypeCardExpanded(int index) {
    return expandedLeaveTypeIndex == index;
  }

  bool _isLeaveTypesExpanded = false;

  bool get isLeaveTypesExpanded => _isLeaveTypesExpanded;

  void toggleLeaveTypesExpansion() {
    _isLeaveTypesExpanded = !_isLeaveTypesExpanded;
    update([leaveCountWidgetKey]);
  }

  Future<void> refreshData() async {
    // Reset ALL pagination state when refreshing
    currentPage = 1;
    lastFetchedPage = 0;
    paginatedLeaveRequests.clear();
    totalItems = 0;
    isFetchingMore = false;

    getAllLeaveRequest(isInitial: true);
    getAllLeaveCount();
    refreshingLeaveData();

    Timer(const Duration(seconds: 1), () {
      isLoading = false;
      update([leaveShimmerKey]);
    });
  }

  LeaveCountResponseModel? _leaveResponseDataCount;

  LeaveCountResponseModel? get leaveDataResponseCount =>
      _leaveResponseDataCount;

  List<Map<String, String>> get leaveTypes {
    if (_leaveResponseDataCount?.leaveStatistics != null &&
        _leaveResponseDataCount!.leaveStatistics!.isNotEmpty) {
      return _leaveResponseDataCount!.leaveStatistics!.map((leaveConfig) {
        return {
          'id': leaveConfig.leaveType ?? '',
          'name': leaveConfig.leaveType ?? '',
        };
      }).toList();
    }
    return [];
  }

  List<String> get leaveTypeNames {
    final stats = _leaveResponseDataCount?.leaveStatistics;
    if (stats == null || stats.isEmpty) return [];

    final double totalDays = getCalculatedDays();
    final String roleName =
        GetStorage().read(LocalStorageKeyStrings.roleName)?.toString().toLowerCase() ??
        '';
    final bool isCandidate = roleName == 'candidate';

    final filtered = stats.where((leaveConfig) {
      final rawKey = (leaveConfig.leaveType ?? '').toLowerCase().trim();
      if (_isUnpaidType(rawKey)) return true;

      if (totalDays <= 0) return true;

      final double remaining = leaveConfig.remaining ?? 0.0;
      return remaining >= totalDays;
    });

    return filtered
        .map((leaveConfig) {
          final name = _displayLeaveTypeName(leaveConfig.leaveType);

          if (isCandidate && _isStrictUnpaidLeaveType(leaveConfig.leaveType)) {
            return name;
          }

          final remaining = leaveConfig.remaining ?? 0;
          if (remaining == 0) {
            return name.isEmpty ? '' : name;
          }
          final remainingStr = (remaining % 1 == 0)
              ? remaining.toInt().toString()
              : remaining.toString();
          return name.isEmpty ? '' : '${name.padRight(1)}  $remainingStr';
        })
        .where((name) => name.isNotEmpty)
        .toList();
  }

  bool _isUnpaidType(String? raw) {
    final normalized = (raw ?? '')
        .toLowerCase()
        .replaceAll('_', '')
        .replaceAll(' ', '')
        .trim();
    return normalized == 'unpaidleave' || normalized == 'unpaid';
  }

  bool _isStrictUnpaidLeaveType(String? raw) {
    if (raw == null) return false;
    final normalized = raw.toLowerCase().trim();
    return normalized == 'unpaid leave' || normalized == 'unpaid_leave';
  }

  String _displayLeaveTypeName(String? raw) {
    if (raw == null || raw.trim().isEmpty) return '';

    final key = raw.trim();
    final String roleName =
        GetStorage().read(LocalStorageKeyStrings.roleName)?.toString().toLowerCase() ??
        '';
    final bool isCandidate = roleName == 'candidate';

    if (isCandidate && _isStrictUnpaidLeaveType(key)) {
      return 'Leave';
    }

    if (key.contains(' ')) {
      return key
          .split(' ')
          .map((word) => word.isEmpty
              ? ''
              : '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}')
          .join(' ');
    }

    final lowerKey = key.toLowerCase();
    switch (lowerKey) {
      case 'unpaid_leave':
        return 'Unpaid Leave';
      case 'compensatory_off':
        return 'Compensatory Off';
      default:
        return lowerKey
            .split('_')
            .map((w) => w.isEmpty
                ? ''
                : '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}')
            .join(' ');
    }
  }

  LeaveRequestResponseModel? _leaveRequestResponse;

  LeaveRequestResponseModel? get leaveRequestResponse => _leaveRequestResponse;

  bool isoading = true;
  bool isFetchingMore = false;
  int currentPage = 1;
  int lastFetchedPage = 0; // Track the last successfully fetched page
  final int pageSize = 20;
  int totalItems = 0;
  List<LeaveRequest> paginatedLeaveRequests = [];
  bool isRefreshData = false;

  Future<void> getAllLeaveRequest({bool isInitial = true}) async {
    String clientId =
        GetStorage().read(LocalStorageKeyStrings.clientId.toString());
    try {
      if (isInitial) {
        currentPage = 1;
        lastFetchedPage = 0;
        paginatedLeaveRequests.clear();
        isFetchingMore = false;
        isoading = true;
      } else {
        int nextPage = (paginatedLeaveRequests.length ~/ pageSize) + 1;

        if (isFetchingMore ||
            nextPage <= lastFetchedPage ||
            paginatedLeaveRequests.length >= totalItems) {
          LoggerService.log("Skipping fetch: Already loading or no new data");
          return;
        }

        currentPage = nextPage;
        isFetchingMore = true;
      }

      update([LeaveController.leaveRequestWidgetKey]);

      final response =
          await _leaveRepo.getLeaveRequest(clientId: clientId, data: {
        "page": currentPage.toString(),
        "limit": pageSize.toString(),
      });

      if (response != null && response.leaveRequests != null) {
        final newList = response.leaveRequests ?? [];

        if (isInitial) {
          paginatedLeaveRequests = List<LeaveRequest>.from(newList);
          lastFetchedPage = 1;
        } else {
          final existingIds = paginatedLeaveRequests.map((e) => e.id).toSet();
          final filtered =
              newList.where((item) => !existingIds.contains(item.id)).toList();
          paginatedLeaveRequests.addAll(filtered);
          lastFetchedPage = currentPage;
        }

        totalItems = response.totalLeaveRequests ?? totalItems;
      }
      resetCardExpansion();
      isoading = false;
      isFetchingMore = false;
      update([LeaveController.leaveRequestWidgetKey]);
    } catch (e) {
      isoading = false;
      isFetchingMore = false;
      LoggerService.log("Fetch Error: $e");
      update([LeaveController.leaveRequestWidgetKey]);
    }
  }

  // This method is called by PaginationWidget
  Future<void> loadMoreLeaveRequests() async {
    // Check if we have more data to load
    if (paginatedLeaveRequests.length >= totalItems) {
      LoggerService.log("No more data to load");
      return;
    }

    await getAllLeaveRequest(isInitial: false);
  }

  GetManagerResponseModel? _managerResponseModelData;
  GetManagerResponseModel? get managerResponseModelData =>
      _managerResponseModelData;

  Future<void> deleteOutdoorDutyRequest(String id) async {
    try {
      final String clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId) ?? '';
      final response = await _leaveRepo.deleteOutdoorDutyRequest(
          clientId: clientId, requestId: id,
          ); 

      String? apiMessage;
      if (response != null && response is Map<String, dynamic>) {
        apiMessage = response['message']?.toString();
      }

      ToastServices.success(
          "Success", apiMessage ?? "Outdoor duty request deleted successfully");
      await getOutdoorDutyData(isInitial: true);
    } catch (e) {
      ToastServices.error("Error", e.toString());
    }
  }

  void openUpdateOutdoorDutyRequest(od_model.Datum data) {
    clearOutdoorDutyFormData();
    isOutdoorDuty = true;
    isHybridEditMode =
        true;
    editingHybridId = data.id;

    outdoorDutyStartDate = data.workStartDate;
    outdoorDutyEndDate = data.workEndDate;
    outdoorDutyReasonController.text = data.reason ?? '';

    LocalStorageKeyStrings.appNavKey.currentContext!
        .push(AppRoutes.outdoorDutyApplyScreen);
  }

  List<Map<String, String>> get managerMaps {
    final loginUserId =
        GetStorage().read(LocalStorageKeyStrings.loggedInUserId);
    if (_managerResponseModelData?.data != null &&
        _managerResponseModelData!.data!.isNotEmpty) {
      return _managerResponseModelData!.data!
          .where((user) => user.id != loginUserId)
          .map((user) {
        return {
          'id': user.id ?? '',
          'name': '${user.firstName ?? ''} ${user.lastName ?? ''}'.trim(),
        };
      }).toList();
    }
    return [];
  }

  List<String> get managerNames {
    final loginUserId =
        GetStorage().read(LocalStorageKeyStrings.loggedInUserId);
    if (_managerResponseModelData?.data != null &&
        _managerResponseModelData!.data!.isNotEmpty) {
      return _managerResponseModelData!.data!
          .where((user) => user.id != loginUserId)
          .map(
              (user) => '${user.firstName ?? ''} ${user.lastName ?? ''}'.trim())
          .where((name) => name.isNotEmpty)
          .toList();
    }
    return [];
  }

  Future<void> getAllManagerResponse() async {
    try {
      _managerResponseModelData = await _leaveRepo.getManagerResponse();
      update([managerDropdownKey]);
    } catch (e) {
      ToastServices.error("Error", "$e");
    }
  }

  int? expandedCardIndex;
  String? expandedSection;

  void toggleCardSection(int index, String section) {
    if (expandedCardIndex == index && expandedSection == section) {
      expandedCardIndex = null;
      expandedSection = null;
    } else {
      expandedCardIndex = index;
      expandedSection = section;
    }
    update([compensatoryOffWidgetKey, leaveRequestWidgetKey, regularizationWidgetKey, breakAdjustmentWidgetKey, hybridWorkWidgetKey]);
  }

  bool isSectionExpanded(int index, String section) {
    return expandedCardIndex == index && expandedSection == section;
  }

  // Form Fields
  String? selectedLeaveType;
  String? selectedLeaveTypeId;
  String reason = '';
  DateTime? startDate;
  DateTime? endDate;
  String? selectedManager;
  String? selectedManagerId;
  String? selectedLeaveTypeKey;
  String? selectedShiftId;
  DateTime? hybridStartDate;
  DateTime? hybridEndDate;
  final TextEditingController hybridReasonController = TextEditingController();
  String hybridStartDateError = '';
  String hybridEndDateError = '';
  String hybridReasonError = '';

  void setHybridStartDate(DateTime date) {
    hybridStartDate = date;
    hybridStartDateError = '';
    if (hybridEndDate != null && hybridEndDate!.isBefore(date)) {
      hybridEndDate = null;
    }
    update([hybridWorkWidgetKey, hybridFormKey]);
  }

  void setHybridEndDate(DateTime date) {
    hybridEndDate = date;
    hybridEndDateError = '';
    update([hybridWorkWidgetKey, hybridFormKey]);
  }

  Future<void> pickHybridDate(BuildContext context, bool isStartDate) async {
    final DateTime now = DateTime.now();
    final DateTime tomorrow = DateTime(now.year, now.month, now.day + 1);

    DateTime firstAllowedDate;
    if (isStartDate) {
      firstAllowedDate = tomorrow;
      if (hybridStartDate != null && hybridStartDate!.isBefore(tomorrow)) {
        firstAllowedDate = hybridStartDate!;
      }
    } else {
      firstAllowedDate = hybridStartDate ?? tomorrow;
      if (hybridEndDate != null && hybridEndDate!.isBefore(firstAllowedDate)) {
        firstAllowedDate = hybridEndDate!;
      }
    }

    DateTime initialDate = isStartDate
        ? (hybridStartDate ?? tomorrow)
        : (hybridEndDate ?? (hybridStartDate ?? tomorrow));

    if (initialDate.isBefore(firstAllowedDate)) {
      initialDate = firstAllowedDate;
    }

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstAllowedDate,
      lastDate: DateTime(2101),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppColors.parentBgColor,
              surface: AppColors.bottomBarBackColor,
              onSurface: Colors.white,
            ),
            dialogTheme: const DialogThemeData(
              backgroundColor: AppColors.backgroundColor,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      if (isStartDate) {
        setHybridStartDate(picked);
      } else {
        setHybridEndDate(picked);
      }
    }
  }

  void clearHybridFormData() {
    isHybridEditMode = false;
    editingHybridId = null;
    isOutdoorDuty = false;
    hybridStartDate = null;
    hybridEndDate = null;
    hybridReasonController.clear();
    hybridStartDateError = '';
    hybridEndDateError = '';
    hybridReasonError = '';
    update([hybridWorkWidgetKey, hybridFormKey]);
  }

  void clearOutdoorDutyFormData() {
    outdoorDutyStartDate = null;
    outdoorDutyEndDate = null;
    outdoorDutyReasonController.clear();
    outdoorDutyStartDateError = '';
    outdoorDutyEndDateError = '';
    outdoorDutyReasonError = '';
    isHybridEditMode = false;
    editingHybridId = null;
    update([outdoorDutyWidgetKey, outdoorDutyFormKey]);
  }

  void setOutdoorDutyStartDate(DateTime date) {
    outdoorDutyStartDate = date;
    outdoorDutyStartDateError = '';
    if (outdoorDutyEndDate != null && outdoorDutyEndDate!.isBefore(date)) {
      outdoorDutyEndDate = null;
    }
    update([outdoorDutyFormKey]);
  }

  void setOutdoorDutyEndDate(DateTime date) {
    outdoorDutyEndDate = date;
    outdoorDutyEndDateError = '';
    update([outdoorDutyFormKey]);
  }

  Future<void> selectOutdoorDutyDate(
      BuildContext context, bool isStartDate) async {
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);

    DateTime firstDate = DateTime(2000);
    if (!isStartDate && outdoorDutyStartDate != null) {
      firstDate = outdoorDutyStartDate!;
    }

    DateTime initialDate = isStartDate
        ? (outdoorDutyStartDate ?? today)
        : (outdoorDutyEndDate ?? (outdoorDutyStartDate ?? today));

    if (initialDate.isBefore(firstDate)) {
      initialDate = firstDate;
    }

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: DateTime(2101),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppColors.parentBgColor,
              surface: AppColors.bottomBarBackColor,
              onSurface: AppColors.white,
            ),
            dialogTheme: const DialogThemeData(
              backgroundColor: AppColors.backgroundColor,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      if (isStartDate) {
        setOutdoorDutyStartDate(picked);
      } else {
        setOutdoorDutyEndDate(picked);
      }
    }
  }

  void openApplyHybridWork() {
    clearHybridFormData();
    LocalStorageKeyStrings.appNavKey.currentContext!.push(AppRoutes.hybridApplyScreen);
  }

  Future<void> openUpdateHybridWorkRequest(hybrid_model.Datum data) async {
    isHybridEditMode = true;
    editingHybridId = data.id;

    hybridStartDate = data.workStartDate;
    hybridEndDate = data.workEndDate;
    hybridReasonController.text = data.reason;
    update([hybridFormKey]);

    try {
      final clientId = GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      if (clientId != null && clientId.isNotEmpty) {
        final details = await _leaveRepo.getHybridRequestDetails(clientId: clientId, id: data.id);
        if (details != null) {
          hybridStartDate = details.data.first.workStartDate;
          hybridEndDate = details.data.first.workEndDate;
          hybridReasonController.text = details.data.first.reason;
          update([hybridFormKey]);
        }
      }
    } catch (e) {
      LoggerService.error("Error fetching hybrid details: $e");
    }

    hybridStartDateError = '';
    hybridEndDateError = '';
    hybridReasonError = '';
    update([hybridWorkWidgetKey, hybridFormKey]);

    LocalStorageKeyStrings.appNavKey.currentContext!.push(AppRoutes.hybridApplyScreen);
  }

  Future<void> deleteHybridWorkRequest(String id) async {
    try {
      final clientId = GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      if (clientId == null || clientId.isEmpty) return;

      final response = await _leaveRepo.deleteHybridWorkRequest(clientId: clientId, id: id);
      String successMessage = "Hybrid work request deleted successfully";
      if (response != null && response is Map<String, dynamic> && response['message'] != null) {
        successMessage = response['message'];
      }
      ToastServices.success("Success", successMessage);
      await getHybridWorkData(isInitial: true);
    } catch (e) {
      ToastServices.error("Error", e.toString());
    }
  }

  Future<void> submitHybridWorkRequest() async {
    bool hasError = false;
    if (hybridStartDate == null) {
      hybridStartDateError = 'Please select start date';
      hasError = true;
    }
    if (hybridEndDate == null) {
      hybridEndDateError = 'Please select end date';
      hasError = true;
    }
    if (hybridReasonController.text.trim().isEmpty) {
      hybridReasonError = 'Please enter reason';
      hasError = true;
    }

    if (hasError) {
      update([hybridFormKey]);
      return;
    }

    try {
      final clientId = GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      if (clientId == null || clientId.isEmpty) {
        ToastServices.error("Error", "Client ID not found");
        return;
      }

      final Map<String, dynamic> data = {
        "reason": hybridReasonController.text.trim(),
        "work_end_date": DateFormat('yyyy-MM-dd').format(DateTime.parse(hybridEndDate.toString())),
        "work_start_date": DateFormat('yyyy-MM-dd').format(DateTime.parse(hybridStartDate.toString())),
      };

      if (isHybridEditMode && editingHybridId != null) {
        final response = await _leaveRepo.updateHybridWorkRequest(
            data: data, clientId: clientId, id: editingHybridId!);
        String successMessage = "Hybrid work request updated successfully";
        if (response != null && response is Map<String, dynamic> && response['message'] != null) {
          successMessage = response['message'];
        }
        ToastServices.success("Success", successMessage);
      } else {
        final response = await _leaveRepo.submitHybridWorkRequest(data: data, clientId: clientId);
        String successMessage = "Hybrid work request submitted successfully";
        if (response != null && response is Map<String, dynamic> && response['message'] != null) {
          successMessage = response['message'];
        }
        ToastServices.success("Success", successMessage);
      }

      clearHybridFormData();
      LocalStorageKeyStrings.appNavKey.currentContext?.pop();

      await getHybridWorkData(isInitial: true);
    } catch (e) {
      ToastServices.error("Error", e.toString());
    }
  }

  Future<void> submitOutdoorDutyRequest() async {
    bool isValid = true;
    if (outdoorDutyStartDate == null) {
      outdoorDutyStartDateError = 'Please select start date';
      isValid = false;
    }
    if (outdoorDutyEndDate == null) {
      outdoorDutyEndDateError = 'Please select end date';
      isValid = false;
    }
    if (outdoorDutyReasonController.text.trim().isEmpty) {
      outdoorDutyReasonError = 'Please enter reason';
      isValid = false;
    }

    if (!isValid) {
      update([outdoorDutyFormKey]);
      return;
    }

    try {
      final String clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId) ?? '';
      final String userId =
          GetStorage().read(LocalStorageKeyStrings.loggedInUserId) ?? '';
      final Map<String, dynamic> data = {
        'work_start_date':
            DateFormat('yyyy-MM-dd').format(outdoorDutyStartDate!),
        'work_end_date': DateFormat('yyyy-MM-dd').format(outdoorDutyEndDate!),
        'reason': outdoorDutyReasonController.text.trim(),
        'user_id': userId,
      };

      final response = isHybridEditMode
          ? await _leaveRepo.updateOutdoorDutyRequest(
              clientId: clientId, requestId: editingHybridId!, data: data)
          : await _leaveRepo.applyOutdoorDuty(data: data, clientId: clientId);

      String successMessage = isHybridEditMode
          ? "Outdoor duty request updated successfully"
          : "Outdoor duty request submitted successfully";

      if (response != null &&
          response is Map<String, dynamic> &&
          response['message'] != null) {
        successMessage = response['message'];
      }
      ToastServices.success("Success", successMessage);

      clearOutdoorDutyFormData();
      Navigator.of(LocalStorageKeyStrings.appNavKey.currentContext!).pop();
      await getOutdoorDutyData(isInitial: true);
    } catch (e) {
      ToastServices.error("Error", e.toString());
    }
  }

  // Edit mode fields
  bool isEditMode = false;
  String? editingLeaveId;
  bool isOnlyReasonEditMode = false;

  Future<void> getOutdoorDutyData({bool isInitial = false}) async {
    if (isInitial) {
      outdoorDutyRequests.clear();
      outdoorDutyCurrentPage = 1;
      outdoorDutyLastFetchedPage = 0;
      isLoadingOutdoorDuty = true;
      update([outdoorDutyWidgetKey]);
    }

    if (outdoorDutyLastFetchedPage == outdoorDutyCurrentPage) return;

    try {
      final response = await _leaveRepo.getOutdoorDutyRequests(data: {
        'page': outdoorDutyCurrentPage.toString(),
        'limit': '10',
      });

      if (response != null && response.success == true) {
        if (isInitial) {
          outdoorDutyRequests = response.data ?? [];
        } else {
          outdoorDutyRequests.addAll(response.data ?? []);
        }
        outdoorDutyTotalItems = response.pagination?.total ?? 0;
        outdoorDutyLastFetchedPage = outdoorDutyCurrentPage;
      }
    } catch (e) {
      LoggerService.error("Error in getOutdoorDutyData: $e");
    } finally {
      isLoadingOutdoorDuty = false;
      update([outdoorDutyWidgetKey]);
    }
  }

  Future<void> loadMoreOutdoorDutyRequests() async {
    if (isFetchingMoreOutdoorDuty ||
        outdoorDutyRequests.length >= outdoorDutyTotalItems) return;

    isFetchingMoreOutdoorDuty = true;
    update([outdoorDutyWidgetKey]);

    outdoorDutyCurrentPage++;
    try {
      await getOutdoorDutyData();
    } catch (e) {
      LoggerService.error("Error in loadMoreOutdoorDutyRequests: $e");
    } finally {
      isFetchingMoreOutdoorDuty = false;
      update([outdoorDutyWidgetKey]);
    }
  }

  void openApplyOutdoorDuty() {
    clearOutdoorDutyFormData();
    LocalStorageKeyStrings.appNavKey.currentContext!
        .push(AppRoutes.outdoorDutyApplyScreen);
  }

  // New Half Selection Model
  // 0 = Full Days, 1 = Custom (per-endpoint half selection)
  int halfSelectionMode = 0;
  // Defaults per requirements
  String startHalfDayType = 'S'; // Default: From = Second Half
  String endHalfDayType = 'F'; // Default: To = First Half
  String customHalfError = '';
  double noOfDays = 1.0;

  List<String> selectedManagers = [];
  String leaveTypeError = '';
  String reasonError = '';
  String startDateError = '';
  String endDateError = '';
  String managerError = '';
  String? managerrError;
  String? selectedShiftError;
  String attachmentError = '';

  String? selectedTargetUser;
  String? selectedTargetUserId;
  String targetUserError = '';
  bool isBulkApply = false;

  List<String> attachmentFileNames = [];

  bool get isAttachmentRequiredForSelectedType {
    try {
      final stats = _leaveResponseDataCount?.leaveStatistics;
      if (stats == null || selectedLeaveType == null) return false;
      final nameOnly = selectedLeaveType!
          .split(RegExp(r"\s+\d+(?:\.\d+)?\s*$"))
          .first
          .trim();
      final match = stats.firstWhere(
        (s) => _displayLeaveTypeName(s.leaveType) == nameOnly,
        orElse: () => LeaveStatistic(attachmentRequired: false),
      );
      return match.attachmentRequired ?? false;
    } catch (_) {
      return false;
    }
  }

  void clearAttachmentData() {
    uploadedFiles.clear();
    attachmentFileNames.clear();
    selectedFileName = null;
    isFileButtonDisabled = false;
    isUploading = false;
    uploadProgress = 0.0;
    existingAttachmentKey = null;
    update(['leaveAttachment']);
  }

  void selectLeaveType(String? displayType) {
    selectedLeaveType = displayType;
    clearAttachmentData();
    if (displayType != null &&
        _leaveResponseDataCount?.leaveStatistics != null) {
      // Strip trailing count to match display name
      final nameOnly = displayType.split(RegExp(r"\s+\d+(?:\.\d+)?\s*$")).first.trim();
      final matchingConfig = _leaveResponseDataCount!.leaveStatistics!.firstWhere(
        (config) => _displayLeaveTypeName(config.leaveType) == nameOnly,
        orElse: () => LeaveStatistic(leaveType: null),
      );
      selectedLeaveTypeId = matchingConfig.leaveTypeId;
      selectedLeaveTypeKey = matchingConfig.leaveType;
    } else {
      selectedLeaveTypeId = null;
    }
    validateLeaveType();
    if (selectedTargetUserId != null) {
      getAllLeaveCount(userId: selectedTargetUserId);
    }
    update(['leaveType', 'leaveAttachment', 'leaveCountWidgetKey']);
  }

  void selectTargetUser(String name, String id) {
    selectedTargetUser = name;
    selectedTargetUserId = id;
    selectedLeaveType = null;
    selectedLeaveTypeId = null;
    selectedShiftId = null;
    selectedShiftError = null;
    validateTargetUser();
    getAllLeaveCount(userId: id);
    update(['targetUser', 'targetUserError', 'leaveType', 'shiftSelection']);
  }

  Future<void> pickLeaveAttachment() async {
    try {
      attachmentError = '';
      update(['leaveAttachment']);

      if (isUploading) {
        ToastServices.error("Wait", "A file is already uploading...");
        return;
      }

      final clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      if (clientId == null || clientId.isEmpty) {
        ToastServices.error("Error", "Client ID not found");
        return;
      }

      if (selectedLeaveTypeId == null || selectedLeaveTypeId!.isEmpty) {
        ToastServices.error("Error", "Please select a leave type first");
        return;
      }

      final typeMap = {
        'jpg': 'image/jpeg',
        'jpeg': 'image/jpeg',
        'png': 'image/png',
        'svg': 'image/svg',
        'pdf': 'application/pdf',
      };
      final allowedExtensions = typeMap.keys.toList();
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: allowedExtensions,
        withData: kIsWeb,
        allowMultiple: true,
      );

      if (result == null || result.files.isEmpty) {
        return;
      }

      for (final pickedFile in result.files) {
        const int maxFileSize = 10 * 1024 * 1024;
        if (pickedFile.size > maxFileSize) {
          final fileSizeInMB =
              (pickedFile.size / (1024 * 1024)).toStringAsFixed(1);
          ToastServices.error(
              "error", 'File "${pickedFile.name}" is too large.');
          continue;
        }
        if (kIsWeb) {
          if (pickedFile.bytes == null) {
            ToastServices.error(
                "Error", "Could not access file data for ${pickedFile.name}");
            continue;
          }

          await _uploadFileBytes(
            bytes: pickedFile.bytes!,
            fileName: pickedFile.name,
            fileSize: pickedFile.size,
            clientId: clientId,
          );
        } else {
          if (pickedFile.path == null) {
            ToastServices.error(
                "Error", "Could not access file path for ${pickedFile.name}");
            continue;
          }
          final file = File(pickedFile.path!);
          if (!await file.exists()) {
            ToastServices.error(
                "Error", "File does not exist: ${pickedFile.name}");
            continue;
          }

          await _uploadFile(
            file: file,
            fileName: pickedFile.name,
            fileSize: pickedFile.size,
            clientId: clientId,
          );
        }
      }
    } catch (e) {
      LoggerService.error("Failed to pick file: $e");
      ToastServices.error("Error", "Failed to pick file: $e");
    }
  }
  // for android /ios
  Future<void> _uploadFile({
    required File file,
    required String fileName,
    required int fileSize,
    required String clientId,
  }) async {
    try {
      final alreadyUploaded = uploadedFiles.any(
        (uploaded) => uploaded.filename.toLowerCase() == fileName.toLowerCase(),
      );

      if (alreadyUploaded) {
        ToastServices.error("Error", "This file has already been uploaded.");
        return;
      }

      isUploading = true;
      uploadProgress = 0.0;
      update(['leaveAttachment']);

      final uploadResponse = await _leaveRepo.documentAttachment(
        clientId: clientId,
        leaveId: selectedLeaveTypeId!,
        file: file,
        onProgress: (progress) {
          uploadProgress = progress;
          update(['leaveAttachment']);
        },
      );

      if (uploadResponse == null) {
        throw Exception("Upload failed — no response from server.");
      }

      uploadedFiles.add(uploadResponse);
      attachmentFileNames.add(fileName);
      attachmentError = '';
      update(['leaveAttachment']);
      selectedFileName = "file_uploaded";

      ToastServices.success("Success", "File uploaded successfully");
    } on dio.DioException catch (e) {
      String errorMessage = "Failed to upload file";

      // Extract clean error message from backend
      if (e.response?.data != null) {
        if (e.response!.data is Map<String, dynamic>) {
          errorMessage = e.response!.data['message'] ??
              e.response!.data['error'] ??
              "Upload failed";
        } else if (e.response!.data is String) {
          errorMessage = e.response!.data;
        }
    }
    else {
        // Handle network/timeout errors with user-friendly messages
        switch (e.type) {
          case dio.DioExceptionType.connectionTimeout:
          case dio.DioExceptionType.sendTimeout:
          case dio.DioExceptionType.receiveTimeout:
          errorMessage = "Upload timeout. Please check your internet connection.";
            break;
          case dio.DioExceptionType.connectionError:
            errorMessage = "Network error.";
            break;
          case dio.DioExceptionType.badResponse:
            errorMessage = "Server error. Please try again later.";
            break;
          default:
            errorMessage = "Upload failed. Please try again.";
        }
      }

      ToastServices.error("Upload Failed", errorMessage);
      LoggerService.error("Upload Error: $e");

      selectedFileName = null;
      isFileButtonDisabled = false;
    } catch (e) {
      String errorMessage = "Upload failed";

      // Extract clean message from Exception
      if (e.toString().contains('Exception:')) {
      errorMessage = e.toString()
            .replaceFirst('Exception:', '')
            .replaceAll('Exception ', '')
            .trim();
      }

      ToastServices.error("Upload Failed", errorMessage);
      LoggerService.error("Upload Error: $e");

      selectedFileName = null;
      isFileButtonDisabled = false;
    } finally {
      isUploading = false;
      uploadProgress = 0.0;
      update(['leaveAttachment']);
    }
  }

  // for web - image upload
  Future<void> _uploadFileBytes({
    required List<int> bytes,
    required String fileName,
    required int fileSize,
    required String clientId,
  }) async {
    try {
      final alreadyUploaded = uploadedFiles.any((uploaded) =>
          uploaded.filename.toLowerCase() == fileName.toLowerCase());

      if (alreadyUploaded) {
        ToastServices.error("Error", "This file has already been uploaded.");
        return;
      }

      isUploading = true;
      uploadProgress = 0.0;
      update(['leaveAttachment']);

      final uploadDio = dio.Dio(dio.BaseOptions(
        baseUrl: 'https://${EndPoint.appBaseUrl}',
        connectTimeout: const Duration(minutes: 5),
        receiveTimeout: const Duration(minutes: 5),
        sendTimeout: const Duration(minutes: 5),
      ));

      final appInterceptor = getIt<AppInterceptor>();
      uploadDio.interceptors.add(appInterceptor);

      String accessToken =
          GetStorage().read(LocalStorageKeyStrings.accessToken) ?? '';
      if (accessToken.isEmpty) {
        throw Exception("Access token not found");
      }

      final mimeType = _getMimeType(fileName);
      final contentType = http_parser.MediaType.parse(mimeType);

      final formData = dio.FormData.fromMap({
        'file': dio.MultipartFile.fromBytes(
          bytes,
          filename: fileName,
          contentType: contentType,
        ),
      });

      final url =
          '${EndPoint.leaveApproveRejectRequestsUrl}$clientId/leave/$selectedLeaveTypeId/attachments';

      final response = await uploadDio.post(
        url,
        data: formData,
        options: dio.Options(
          headers: {
            'Authorization': 'Bearer $accessToken',
            'Accept': '*/*',
          },
          validateStatus: (status) => status != null && status < 500,
        ),
        onSendProgress: (sent, total) {
          if (total > 0) {
            uploadProgress = sent / total;
            update(['leaveAttachment']);
          }
        },
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        final errorMsg = response.data is Map
          ? (response.data['message'] ?? response.data['error'] ?? "Upload failed")
            : "Upload failed";
        throw Exception(errorMsg);
      }

      if (response.data == null || response.data.isEmpty) {
        throw Exception("Upload failed — empty response");
      }

      LoggerService.log("Raw upload response: ${response.data}");

      if (response.data is Map<String, dynamic>) {
        if (response.data['success'] == false) {
        final message = response.data['message'] ?? response.data['error'] ?? "Upload failed";
          throw Exception(message);
        }
      }

      final uploadResponse = DocumentUploadData.fromJson(response.data);

      final uploadData = DocumentUploadData(
        url: uploadResponse.url,
        key: uploadResponse.key,
        filename: uploadResponse.filename.isNotEmpty
            ? uploadResponse.filename
            : fileName,
        mimetype: uploadResponse.mimetype.isNotEmpty
            ? uploadResponse.mimetype
            : mimeType,
      );

      uploadedFiles.add(uploadData);
      attachmentFileNames.add(fileName);

      selectedFileName = "file_uploaded";
      attachmentError = '';
      update(['leaveAttachment']);

      LoggerService.log(
          "File uploaded successfully. Total files: ${uploadedFiles.length}");

      ToastServices.success("Success", "File uploaded successfully");
    } on dio.DioException catch (e) {
      String errorMessage = "Failed to upload file";

      // Extract clean error message from backend response
      if (e.response?.data != null) {
        if (e.response!.data is Map<String, dynamic>) {
          errorMessage = e.response!.data['message'] ??
              e.response!.data['error'] ??
              "Upload failed";
        } else if (e.response!.data is String) {
          errorMessage = e.response!.data;
        }
      } else {
        // Handle network/timeout errors
        switch (e.type) {
          case dio.DioExceptionType.connectionTimeout:
          case dio.DioExceptionType.sendTimeout:
          case dio.DioExceptionType.receiveTimeout:
          errorMessage = "Upload timeout. Please check your internet connection.";
            break;
          case dio.DioExceptionType.connectionError:
            errorMessage = "Network error";
            break;
          case dio.DioExceptionType.badResponse:
            errorMessage = "Server error. Please try again later.";
            break;
          default:
            errorMessage = "Upload failed. Please try again.";
        }
      }

      LoggerService.error("Dio Upload Error: $e");
      ToastServices.error("Upload Failed", errorMessage);

      selectedFileName = null;
      isFileButtonDisabled = false;
    } catch (e) {
      String errorMessage = "Failed to upload file";

      // Extract clean message
      if (e.toString().contains('Exception:')) {
      errorMessage = e.toString()
            .replaceFirst('Exception:', '')
            .replaceAll('Exception ', '')
            .trim();
      }

      LoggerService.error("Upload Error: $e");
      ToastServices.error("Upload Failed", errorMessage);

      selectedFileName = null;
      isFileButtonDisabled = false;
    } finally {
      isUploading = false;
      uploadProgress = 0.0;
      isFileButtonDisabled = false;
      update(['leaveAttachment']);
    }
  }

  String _getMimeType(String fileName) {
    final extension = fileName.split('.').last.toLowerCase();
    const typeMap = {
      'jpg': 'image/jpeg',
      'jpeg': 'image/jpeg',
      'png': 'image/png',
      'svg': 'image/svg',
      'pdf': 'application/pdf',
    };
    return typeMap[extension] ?? 'application/octet-stream';
  }

  void removeUploadedFile(int index) {
    if (index >= 0 &&
        index < uploadedFiles.length &&
        index < attachmentFileNames.length) {
      uploadedFiles.removeAt(index);
      attachmentFileNames.removeAt(index);
    }
    existingAttachmentKey = null;

    attachmentError = '';
    if (uploadedFiles.isEmpty) {
      selectedFileName = null;
    } else {
      selectedFileName = "file_uploaded";
    }

    isFileButtonDisabled = false;
    existingAttachmentKey = null;

    update(['leaveAttachment']);
  }

  void clearLeaveAttachment() {
    attachmentFileNames.clear();
    uploadedFiles.clear();
    uploadProgress = 0.0;
    existingAttachmentKey = null;
    attachmentError = '';
    update(['leaveAttachment']);
  }

  void setReason(String value) {
    reason = value;
    validateReason();
    update(['reason']);
  }

  void setStartDate(DateTime? date) {
    startDate = date;
    refreshingLeaveData(referenceDate: date);
    if (date != null && endDate != null && endDate!.isBefore(date)) {
      endDate = null;
    }


    validateStartDate();
    if (endDate != null) {
      validateEndDate();
      calculateTotalDays();
    }

    // Prefetch holidays for the selected year so holiday list fallback works
    if (date != null) {
      _prefetchHolidaysFor(date);
    }
    update([
      'startDate',
      'endDate',
      'customHalf',
      leaveCountWidgetKey,
      'leaveType',
      uiUpdate
    ]);
  }

  void setEndDate(DateTime? date) {
    endDate = date;
    refreshingLeaveData(referenceDate: date);


    validateEndDate();
    if (startDate != null && date != null) {
      calculateTotalDays();
    }
    if (date != null) {
      _prefetchHolidaysFor(date);
    }
    update(
        ['endDate', 'customHalf', leaveCountWidgetKey, 'leaveType', uiUpdate]);
  }

  Future<void> _prefetchHolidaysFor(DateTime date) async {
    try {
      final HolidayController holidayController = Get.find<HolidayController>();
      final int year = date.year;
      final bool needsYearChange = holidayController.selectedYear != year;
      final bool hasNoData = holidayController.allHolidays.isEmpty;
      if (needsYearChange) {
        holidayController.changeYear(year);
      }
      if (needsYearChange || hasNoData) {
        await holidayController.getAllHolidays(
          page: 1,
          pageSize: holidayController.pageSize,
          reset: true,
        );
        update([
          'startDate',
          'endDate',
          'customHalf',
          leaveCountWidgetKey,
          'leaveType',
          uiUpdate
        ]);
      }
    } catch (_) {
    }
  }

  void refreshingLeaveData({DateTime? referenceDate}) {
    _refreshProfileAndHolidayData(referenceDate: referenceDate);
  }

  Future<void> _refreshProfileAndHolidayData({DateTime? referenceDate}) async {
    if (isRefreshData) return;
    isRefreshData = true;
    try {
      await _refreshProfileData();
      await _refreshHolidayData(referenceDate: referenceDate);
    } finally {
      isRefreshData = false;
    }
  }

  Future<void> _refreshProfileData() async {
    try {
      final ProfileController profileController = Get.find<ProfileController>();
      await profileController.getAllProfileUserData();
    } catch (e) {
      LoggerService.log('Profile refresh skipped: $e');
    }
  }

  Future<void> _refreshHolidayData({DateTime? referenceDate}) async {
    try {
      final HolidayController holidayController = Get.find<HolidayController>();
      final DateTime dates =
          referenceDate ?? startDate ?? endDate ?? DateTime.now();
      if (holidayController.selectedYear != dates.year) {
        holidayController.selectedYear = dates.year;
      }
      await holidayController.getAllHolidays(
        page: 1,
        pageSize: holidayController.pageSize,
        reset: true,
      );
    } catch (e) {
      LoggerService.log('Holiday refresh skipped: $e');
    }
  }

  String _formatLabelDate(DateTime? date) {
    if (date == null) return '';
    return DateFormat('dd/MM/yyyy').format(date);
  }

  String get fromOnPrefix {
    if (startDate != null && endDate != null &&
        DateUtils.isSameDay(startDate, endDate)) {
      return 'On';
    }
    return 'From';
  }
  String get startDateDisplayLabel {
    if (startDate == null) return '';
    return '${fromOnPrefix} ${_formatLabelDate(startDate)}';
  }

  Future<void> calculateTotalDays() async {
    if (startDate == null || endDate == null) {
      noOfDays = 0.0;
      update([uiUpdate, leaveCountWidgetKey]);
      return;
    }

    final dateFormat = DateFormat('yyyy-MM-dd');
    final startStr = dateFormat.format(startDate!);
    final endStr = dateFormat.format(endDate!);
    final userId = GetStorage().read(LocalStorageKeyStrings.loggedInUserId);
    Map<String, dynamic> payload = {
      "leave_from": startStr,
      "leave_till": endStr,
      "user_id":userId
    };

    if (halfSelectionMode == 1) {
      payload["start_half_day_type"] = startHalfDayType;

      if (!DateUtils.isSameDay(startDate, endDate)) {
        payload["end_half_day_type"] = endHalfDayType;
      }
    }

    if (selectedTargetUserId != null && selectedTargetUserId!.isNotEmpty) {
      payload["user_id"] = selectedTargetUserId;
    }

    LoggerService.log("Calculate days payload: $payload");

    String? clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
    if (clientId != null && clientId.isNotEmpty) {
    final result = await _leaveRepo.calculateLeaveDays(data: payload, clientId: clientId);
      if (result != null) {
        final daysVal = result['no_of_days'];
        if (daysVal is num) {
          noOfDays = daysVal.toDouble();
        } else if (daysVal is String) {
          noOfDays = double.tryParse(daysVal) ?? 0.0;
        }

      if (result['sandwich_warning'] != null && result['sandwich_warning'] is Map) {
          final warning = result['sandwich_warning'] as Map;
          final warningMessage = warning['message'];
          if (warningMessage != null && warningMessage.toString().isNotEmpty) {
            ToastServices.warning("Sandwich Leave", warningMessage.toString());
          }
        }

        LoggerService.log("Calculated days from API: $noOfDays");
        update([LeaveController.uiUpdate, LeaveController.leaveCountWidgetKey]);
      }
    }
  }

  void setHalfMode(int mode) {
    halfSelectionMode = mode; // 0 Full, 1 Custom

    if (startDate != null && endDate != null) {
      calculateTotalDays();
    }

    // Reset errors on mode change
    customHalfError = '';
    update(['halfMode', 'customHalf', 'customHalfError', uiUpdate]);
  }

  void setStartHalfFromLabel(String? value) {
    if (value == null) return;
    startHalfDayType = value.toLowerCase().contains('first') ? 'F' : 'S';

    if (startDate != null && endDate != null && halfSelectionMode == 1) {
      calculateTotalDays();
    }

    update(['customHalf', 'customHalfError', uiUpdate]);
  }

  void setEndHalfFromLabel(String? value) {
    if (value == null) return;
    endHalfDayType = value.toLowerCase().contains('first') ? 'F' : 'S';

    if (startDate != null && endDate != null && halfSelectionMode == 1) {
      calculateTotalDays();
    }

    update(['customHalf', 'customHalfError', uiUpdate]);
  }

  bool validateCustomHalves() {
    if (halfSelectionMode == 1) {
      final valid = (startHalfDayType == 'F' || startHalfDayType == 'S') &&
          (endHalfDayType == 'F' || endHalfDayType == 'S');
      customHalfError = valid ? '' : 'Please select both halves';
      update(['customHalfError']);
      return valid;
    }
    customHalfError = '';
    update(['customHalfError']);
    return true;
  }

  void selectManager(String? managerName) {
    if (managerName != null && _managerResponseModelData?.data != null) {
      final matchingUser = _managerResponseModelData!.data!.firstWhere(
        (user) =>
            '${user.firstName ?? ''} ${user.lastName ?? ''}'.trim() ==
            managerName,
        orElse: () => Datum(),
      );

      selectedManager = managerName;
      selectedManagerId = matchingUser.id;
    } else {
      selectedManager = null;
      selectedManagerId = null;
    }

    validateManager();
    update([managerDropdownKey]);
  }

  bool validateLeaveType() {
    if (selectedLeaveType == null) {
      leaveTypeError = 'Please select a leave type';
      update(['leaveTypeError']);
      return false;
    }
    leaveTypeError = '';
    update(['leaveTypeError']);
    return true;
  }

  bool validateReason() {
    if (reason.trim().isEmpty) {
      reasonError = isOnlyReasonEditMode
          ? 'Please provide a cancel reason'
          : 'Please provide a reason for your leave';
      update(['reason', 'reasonError']);
      return false;
    }
    reasonError = '';
    update(['reason', 'reasonError']);
    return true;
  }

  bool validateStartDate() {
    if (startDate == null) {
      startDateError = 'Please select a start date';
      update(['startDateError']);
      return false;
    }
    startDateError = '';
    update(['startDateError']);
    return true;
  }

  bool validateAttachment() {
    attachmentError = '';
    if (!isAttachmentRequiredForSelectedType) {
      return true;
    }

    if (uploadedFiles.isEmpty && (existingAttachmentKey == null || existingAttachmentKey!.isEmpty)) {
      attachmentError = 'Attachment is required';
      update(['leaveAttachment']);
      return false;
    }

    return true;
  }

  bool validateEndDate() {
    if (endDate == null) {
      endDateError = 'Please select an end date';
      update(['endDateError']);
      return false;
    }

    if (startDate != null && endDate!.isBefore(startDate!)) {
      endDateError = 'End date cannot be before start date';
      update(['endDateError']);
      return false;
    }

    endDateError = '';
    update(['endDateError']);
    return true;
  }

  bool validateManager() {
    if (selectedManagerId == null || selectedManagerId!.isEmpty) {
      managerError = 'Please select a manager';
      update([managerDropdownKey]);
      return false;
    }
    managerrError = null;
    update([managerDropdownKey]);
    return true;
  }

  bool validateShift() {
    if (selectedShiftId == null || selectedShiftId!.isEmpty) {
      selectedShiftError = 'Please select a shift';
      update(['shiftSelection']);
      return false;
    }
    selectedShiftError = null;
    update(['shiftSelection']);
    return true;
  }

  void autoSelectShift() {
    final shiftCtrl = Get.find<ShiftController>();
    if (shiftCtrl.availableShifts.length == 1) {
      selectedShiftId = shiftCtrl.availableShifts.first.id?.toString();
      validateShift();
      update(['shiftSelection']);
    }
  }
  void autoSelectLeaveType() {
    final names = leaveTypeNames;
    if (names.length == 1 && selectedLeaveType == null) {
      selectLeaveType(names.first);
    }
  }

  String? get selectedShiftTiming {
    if (selectedShiftId == null) return null;
    final shiftCtrl = Get.find<ShiftController>();
    final selectedShift = shiftCtrl.availableShifts.firstWhereOrNull(
      (s) => s.id?.toString() == selectedShiftId,
    );
    if (selectedShift == null ||
        selectedShift.inTime == null ||
        selectedShift.outTime == null) return null;

    try {
      final startUtc =
          DateFormat("HH:mm:ss").parse(selectedShift.inTime!, true);
      final endUtc = DateFormat("HH:mm:ss").parse(selectedShift.outTime!, true);

      final startLocal = startUtc.toLocal();
      final endLocal = endUtc.toLocal();

      final formattedStart = DateFormat('hh:mm a').format(
        DateTime(2024, 1, 1, startLocal.hour, startLocal.minute),
      );
      final formattedEnd = DateFormat('hh:mm a').format(
        DateTime(2024, 1, 1, endLocal.hour, endLocal.minute),
      );

      return "$formattedStart - $formattedEnd";
    } catch (e) {
      return null;
    }
  }

  bool validateTargetUser() {
    if (selectedTargetUser == null || selectedTargetUser!.isEmpty) {
      targetUserError = 'Please select a user';
      update(['targetUserError']);
      return false;
    }
    targetUserError = '';
    update(['targetUserError']);
    return true;
  }

  bool validateAll() {
    bool leaveTypeValid = validateLeaveType();
    bool reasonValid = validateReason();
    bool startDateValid = validateStartDate();
    bool endDateValid = validateEndDate();
    bool customValid = validateCustomHalves();

    return leaveTypeValid && reasonValid && startDateValid && endDateValid && customValid;
  }

  bool get hasSelfLeaveApproverPermission {
    final BottomNavBarController bottomNavController =
        Get.find<BottomNavBarController>();
    return bottomNavController.hasPermissionAction('MP', 'self_leave_approver');
  }

  String? get getManagerName {
    final String? searched =
        GetStorage().read(LocalStorageKeyStrings.searchManagerName);
    if (searched != null && searched.trim().isNotEmpty) return searched;
    if (hasSelfLeaveApproverPermission) {
      return GetStorage().read(LocalStorageKeyStrings.userName);
    }
    return null;
  }

  void submitApplication() {
    bool reasonValid = validateReason();
    bool startDateValid = validateStartDate();
    bool endDateValid = validateEndDate();
    bool customValid = validateCustomHalves();
    bool leaveTypeValid = validateLeaveType();
    bool attachmentValid = validateAttachment();
    bool shiftValid = validateShift();
    bool targetUserValid = isBulkApply ? validateTargetUser() : true;

    if (leaveTypeValid &&
        reasonValid &&
        startDateValid &&
        endDateValid &&
        customValid &&
        attachmentValid &&
        shiftValid &&
        targetUserValid) {
      leaveCreate();
    }
  }

  void leaveCreate() async {
    // Priority: mapped manager (searchManagerId) else self-approval user id
    final String? mappedManagerId =
        GetStorage().read(LocalStorageKeyStrings.searchManagerId);
    final String? clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
    if (mappedManagerId != null && mappedManagerId.trim().isNotEmpty) {
      searchManagerId = mappedManagerId;
    } else if (hasSelfLeaveApproverPermission) {
      searchManagerId =
          GetStorage().read(LocalStorageKeyStrings.loggedInUserId);
    } else {
      searchManagerId = null;
    }
    if (searchManagerId == null || searchManagerId!.isEmpty) {
      ToastServices.error(
          "Error", "No Approver Found, Please contact your Administrator.");
      return;
    }

    showLoadingDialog();
    try {
      List<String> allFileKeys = uploadedFiles
          .where((file) => file.key.isNotEmpty)
          .map((file) => file.key)
          .toList();

      double calculatedDays = _calculateDays();
      Map<String, dynamic> data = {
        "leave_type_id": selectedLeaveTypeId.toString(),
        "leave_type": selectedLeaveTypeKey?.toString(),
        "leave_from": DateFormat('yyyy-MM-dd').format(startDate!).toString(),
        "leave_till": DateFormat('yyyy-MM-dd').format(endDate!).toString(),
        "leave_reason": reason.toString(),
        "is_half_day": halfSelectionMode == 1,
        "search_approver_array": [searchManagerId.toString()],
        "client_id":
            GetStorage().read(LocalStorageKeyStrings.clientId).toString(),
        "created_by":
            GetStorage().read(LocalStorageKeyStrings.loggedInUserId).toString(),
        "no_of_days": calculatedDays % 1 == 0
            ? calculatedDays.toInt().toString()
            : calculatedDays.toString(),
        "shift_id": selectedShiftId != null ? selectedShiftId : null,
        "leave_attachment": allFileKeys.isNotEmpty ? allFileKeys : null,
      };

      // Add user_id if applying leave for another user (bulk/admin mode)
      if (selectedTargetUserId != null && selectedTargetUserId!.isNotEmpty) {
        data["user_id"] = selectedTargetUserId;
      }

      // Include half day types ONLY when Custom is selected
      if (halfSelectionMode == 1) {
        data["start_half_day_type"] = startHalfDayType;
        // If start and end dates are the same, do not send end_half_day_type
        final bool sameDay = startDate != null && endDate != null &&
            DateUtils.isSameDay(startDate, endDate);
        if (!sameDay) {
          data["end_half_day_type"] = endHalfDayType;
        }
      }

      LoggerService.log("payload data : $data");
      LoggerService.log("Calculated days: $calculatedDays");

      final response = await _leaveRepo.applyLeave(
          data: data, clientId: clientId.toString());

      if (response != null && response['success'] == true) {
        ToastServices.success(
            "Success",
            response['message']?.toString() ??
                "Leave request submitted successfully");
        LocalStorageKeyStrings.appNavKey.currentContext?.go(AppRoutes.leave);
        // Reset ALL pagination state and refresh data
        currentPage = 1;
        lastFetchedPage = 0;
        paginatedLeaveRequests.clear();
        totalItems = 0;
        isFetchingMore = false;
        getAllLeaveRequest(isInitial: true);
        clearFormData();
      } else {
        ToastServices.error("Error", response['message'].toString());
      }
    } catch (e) {
      ToastServices.error("Error", e.toString());
    } finally {
      hideLoadingDialog();
    }
  }



  Map<String, String?> _getUserDepartmentAndLocation() {
    try {
      final ProfileController profileController = Get.find<ProfileController>();
      final user = profileController.profileUserDataResponse?.user;

      if (user == null) {
        return {'departmentId': null, 'locationId': null};
      }

      if (user.userLocationDepartment != null && user.userLocationDepartment!.isNotEmpty) {
        final locationDept = user.userLocationDepartment!.first;
        return {
          'departmentId': locationDept.department?.id,
          'locationId': locationDept.location?.id,
        };
      }

      if (user.userMappings != null && user.userMappings!.isNotEmpty) {
        final String? clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
        try {
          final mapping = user.userMappings!.firstWhere(
            (m) => m.clientId == clientId,
            orElse: () => user.userMappings!.first,
          );
          return {
            'departmentId': mapping.department?.id,
            'locationId': mapping.location?.id,
          };
        } catch (_) {
          if (user.userMappings!.isNotEmpty) {
            final mapping = user.userMappings!.first;
            return {
              'departmentId': mapping.department?.id,
              'locationId': mapping.location?.id,
            };
          }
        }
      }

      return {'departmentId': null, 'locationId': null};
    } catch (_) {
      return {'departmentId': null, 'locationId': null};
    }
  }
  bool _shouldSkipHolidayForUser(DateTime d) {
    try {
      if (!_isFutureDate(d)) {
        return true;
      }

      final HolidayController holidayController = Get.find<HolidayController>();
    final Map<String, String?> userDeptLocation = _getUserDepartmentAndLocation();
      final String? userDept = userDeptLocation['departmentId'];
      final String? userLoc = userDeptLocation['locationId'];
      final bool userHasBoth =
          userDept?.isNotEmpty == true && userLoc?.isNotEmpty == true;
    final bool userHasNone = 
        (userDept == null || userDept.isEmpty) && (userLoc == null || userLoc.isEmpty);

      final DateTime dayOnly = DateTime(d.year, d.month, d.day);
      int holidayCount = 0;

      for (final h in holidayController.allHolidays) {
        final DateTime? hDate = h.date == null
            ? null
            : DateTime(h.date!.year, h.date!.month, h.date!.day);

        if (hDate != null && hDate.isAtSameMomentAs(dayOnly)) {
          holidayCount++;

          final String? holidayDept = h.departmentId;
          final String? holidayLoc = h.locationId;
          final bool holidayHasBoth =
              holidayDept?.isNotEmpty == true && holidayLoc?.isNotEmpty == true;
          final bool holidayHasNone =
              (holidayDept == null || holidayDept.isEmpty) &&
                  (holidayLoc == null || holidayLoc.isEmpty);

          if (holidayHasNone) {
            return true;
          }

          if (userHasNone) {
            return true;
          }

          if (userHasBoth && holidayHasBoth) {
          
            final bool deptMatch = userDept == holidayDept;
            final bool locMatch = userLoc == holidayLoc;

            if (deptMatch && locMatch) {
              return true;
            }
            return false;
          }

          if (userHasBoth && !holidayHasBoth && !holidayHasNone) {
          
            if ((holidayDept == null || holidayDept.isEmpty) &&
                (holidayLoc?.isNotEmpty == true)) {
              if (userLoc == holidayLoc) {
                return true;
              } else {
                return false;
              }
            }

            if ((holidayLoc == null || holidayLoc.isEmpty) &&
                (holidayDept?.isNotEmpty == true)) {
              if (userDept == holidayDept) {
                return true;
              } else {
                return false;
              }
            }
          
          }

          if (!userHasBoth && holidayHasBoth && !userHasNone) {
          
          if ((userDept == null || userDept.isEmpty) && (userLoc?.isNotEmpty == true)) {
              if (userLoc == holidayLoc) {
                return true;
              } else {
                return false;
              }
            }

          if ((userLoc == null || userLoc.isEmpty) && (userDept?.isNotEmpty == true)) {
              if (userDept == holidayDept) {
                return true;
              } else {
                return false;
              }
            }
            return true;
          }

        if (!userHasBoth && !holidayHasBoth && !userHasNone && !holidayHasNone) {          
            if ((holidayDept == null || holidayDept.isEmpty) &&
                (holidayLoc?.isNotEmpty == true)) {
              if (userLoc?.isNotEmpty == true) {
                if (holidayLoc == userLoc) {
                  return true;
                } else {
                  return false;
                }
              }
              return true;
            }

            if ((holidayLoc == null || holidayLoc.isEmpty) &&
                (holidayDept?.isNotEmpty == true)) {
              if (userDept?.isNotEmpty == true) {
                if (holidayDept == userDept) {
                  return true;
                } else {
                  return false;
                }
              }
              return true;
            }
          }

          return true;
        }
      }

      if (holidayCount == 0) {
        LoggerService.log(' No holiday found for this date');
      }
  

      return false;
    } catch (e) {
      return false;
    }
  }
  bool _isFutureDate(DateTime d) {
    try {
      final DateTime today = DateTime.now();
      final DateTime todayOnly = DateTime(today.year, today.month, today.day);
      final DateTime dayOnly = DateTime(d.year, d.month, d.day);
      return dayOnly.isAfter(todayOnly);
    } catch (_) {
      return false;
    }
  }


  bool _isHoliday(DateTime d) {
    try {
      if (_isFutureDate(d)) {
        final bool shouldSkip = _shouldSkipHolidayForUser(d);
        return shouldSkip;
      }

    final CalendarController calendarController = Get.find<CalendarController>();
    final String rawShiftStatus = (calendarController.getShiftStatus(d)).trim().toUpperCase();
      if (rawShiftStatus.isNotEmpty && rawShiftStatus != 'UNAVAILABLE') {
        if (rawShiftStatus == 'H' || rawShiftStatus == 'HOLIDAY') {
          return true;
        }
      }

      final String monthKey = "${d.year}-${d.month.toString().padLeft(2, '0')}";
    final attendanceData = calendarController.getAttendanceDataForMonth(monthKey);
      if (attendanceData != null && attendanceData.attendances != null) {
        final formattedDate = DateFormat('yyyy-MM-dd').format(d);
        final matchingAttendance = attendanceData.attendances!.firstWhere(
          (a) => a.dateInIsoFormat == formattedDate,
          orElse: () => Attendance(status: null),
        );
        final status = (matchingAttendance.status ?? '').trim().toUpperCase();
        if (status == 'H' || status == 'HOLIDAY') {
          return true;
        }
      }

      try {
      final HolidayController holidayController = Get.find<HolidayController>();
        final DateTime dayOnly = DateTime(d.year, d.month, d.day);
        for (final h in holidayController.allHolidays) {
          final DateTime? hDate = h.date == null
              ? null
              : DateTime(h.date!.year, h.date!.month, h.date!.day);
          if (hDate != null && hDate.isAtSameMomentAs(dayOnly)) {
            return true;
          }
        }
      } catch (_) {}

      return false;
    } catch (e) {
      return false;
    }
  }

  bool _isWeeklyOff(DateTime d) {
    try {
      final CalendarController calendarController =
          Get.find<CalendarController>();
      final String rawStatus =
          (calendarController.getShiftStatus(d)).trim().toUpperCase();
      if (rawStatus == 'WO' ||
          rawStatus == 'WEEKLY OFF' ||
          rawStatus == 'WEEKLY_OFF') {
        return true;
      }

      final String monthKey = "${d.year}-${d.month.toString().padLeft(2, '0')}";
      AttendenaceResponseModel? attendanceData =
          calendarController.getAttendanceDataForMonth(monthKey);
      if (attendanceData != null && attendanceData.attendances != null) {
        final formattedDate = DateFormat('yyyy-MM-dd').format(d);
        final matchingAttendance = attendanceData.attendances!.firstWhere(
          (a) => a.dateInIsoFormat == formattedDate,
          orElse: () => Attendance(status: null),
        );
        final status = (matchingAttendance.status ?? '').trim().toUpperCase();
        if (status == 'WO' ||
            status == 'WEEKLY OFF' ||
            status == 'WEEKLY_OFF') {
          return true;
        }
        if (_isOriginallyWeeklyOff(d, attendanceData)) {
          return true;
        }
      } else {
        return _detectWeeklyOffFromOtherMonths(d, calendarController);
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  bool _detectWeeklyOffFromOtherMonths(
      DateTime d, CalendarController calendarController) {
    try {
      final weekday = d.weekday;
      int woCountForThisWeekday = 0;
      int totalCountForThisWeekday = 0;

      final now = DateTime.now();
      final targetMonth = d.month;
      final targetYear = d.year;
      List<DateTime> monthsToCheck = [];

      for (int i = -2; i <= 2; i++) {
        final checkDate = DateTime(targetYear, targetMonth + i, 1);
        if (checkDate.year >= 2020 && checkDate.year <= 2030) {
          monthsToCheck.add(checkDate);
        }
      }
      for (int i = 0; i < 3; i++) {
        final checkDate = DateTime(now.year, now.month - i, 1);
        if (checkDate.year >= 2020 && checkDate.year <= 2030) {
          monthsToCheck.add(checkDate);
        }
      }
      final uniqueMonths = <String, DateTime>{};
      for (var month in monthsToCheck) {
        final key = "${month.year}-${month.month}";
        if (!uniqueMonths.containsKey(key)) {
          uniqueMonths[key] = month;
        }
      }
      for (var checkDate in uniqueMonths.values) {
        final String monthKey =
            "${checkDate.year}-${checkDate.month.toString().padLeft(2, '0')}";
        final attendanceData =
            calendarController.getAttendanceDataForMonth(monthKey);

        if (attendanceData != null && attendanceData.attendances != null) {
          for (var att in attendanceData.attendances!) {
            if (att.dateInIsoFormat != null) {
              try {
                final attDate =
                    DateFormat('yyyy-MM-dd').parse(att.dateInIsoFormat!);
                if (attDate.weekday == weekday) {
                  totalCountForThisWeekday++;
                  final attStatus = (att.status ?? '').trim().toUpperCase();
                  if (attStatus == 'WO' ||
                      attStatus == 'WEEKLY OFF' ||
                      attStatus == 'WEEKLY_OFF') {
                    woCountForThisWeekday++;
                  }
                }
              } catch (_) {
              }
            }
          }
        }
      }

      if (totalCountForThisWeekday >= 2 &&
          woCountForThisWeekday >= (totalCountForThisWeekday * 0.5)) {
        return true;
      }

      return false;
    } catch (_) {
      return false;
    }
  }

  bool _isOriginallyWeeklyOff(
      DateTime d, AttendenaceResponseModel attendanceData) {
    try {
      if (attendanceData.attendances == null ||
          attendanceData.attendances!.isEmpty) {
        return false;
      }

      final weekday = d.weekday;
      int woCountForThisWeekday = 0;
      int totalCountForThisWeekday = 0;

      for (var att in attendanceData.attendances!) {
        if (att.dateInIsoFormat != null) {
          try {
            final attDate =
                DateFormat('yyyy-MM-dd').parse(att.dateInIsoFormat!);
            if (attDate.weekday == weekday) {
              totalCountForThisWeekday++;
              final attStatus = (att.status ?? '').trim().toUpperCase();
              if (attStatus == 'WO' ||
                  attStatus == 'WEEKLY OFF' ||
                  attStatus == 'WEEKLY_OFF') {
                woCountForThisWeekday++;
              }
            }
          } catch (_) {}
        }
      }

      if (totalCountForThisWeekday >= 2 &&
          woCountForThisWeekday >= (totalCountForThisWeekday * 0.5)) {
        return true;
      }

      return false;
    } catch (_) {
      return false;
    }
  }

  bool _isNonWorkingDay(DateTime d) {
    if (_isHoliday(d)) {
      return true;
    }

    if (_isWeeklyOff(d)) {
      return true;
    }
    final DateTime today = DateTime.now();
    final DateTime dayOnly = DateTime(d.year, d.month, d.day);
    final DateTime currentDayOnly =
        DateTime(today.year, today.month, today.day);
    if (dayOnly.isAtSameMomentAs(currentDayOnly) && _isHoliday(d)) {
      return true;
    }
    return false;
  }

  bool isNonWorkingDay(DateTime d) {
    return _isNonWorkingDay(d);
  }

  DateTime? _getJoiningDate() {
    try {
      final ProfileController profileController = Get.find<ProfileController>();
      final String? joiningDateStr = profileController
          .profileUserDataResponse?.user?.userMappings?.first.joiningDate
          ?.toString();

      if (joiningDateStr != null && joiningDateStr.isNotEmpty) {
        try {
          return DateTime.parse(joiningDateStr);
        } catch (_) {
          return null;
        }
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  double _calculateDays() {
    if (startDate == null || endDate == null) return 0.0;

    final DateTime start =
        DateTime(startDate!.year, startDate!.month, startDate!.day);
    final DateTime end = DateTime(endDate!.year, endDate!.month, endDate!.day);
    final bool sameDay = DateUtils.isSameDay(start, end);

    final DateTime? joiningDate = _getJoiningDate();
    final DateTime? effectiveJoiningDate = joiningDate != null
        ? DateTime(joiningDate.year, joiningDate.month, joiningDate.day)
        : null;
    int workingDays = 0;
    DateTime cursor = start;
    while (!cursor.isAfter(end)) {
      if (effectiveJoiningDate != null &&
          cursor.isBefore(effectiveJoiningDate)) {
        cursor = cursor.add(const Duration(days: 1));
        continue;
      }

      if (!_isNonWorkingDay(cursor)) {
        workingDays++;
      }
      cursor = cursor.add(const Duration(days: 1));
    }

    double totalDays = workingDays.toDouble();

    if (halfSelectionMode == 1) {
      if (sameDay) {
        if (effectiveJoiningDate != null &&
            start.isBefore(effectiveJoiningDate)) {
          return 0.0;
        }
        if (_isNonWorkingDay(start)) {
          return 0.0;
        }
        return 0.5;
      }

      if (effectiveJoiningDate != null) {
        if (start.isBefore(effectiveJoiningDate) ||
            end.isBefore(effectiveJoiningDate)) {
          return 0.0;
        }
      }

      if (!_isNonWorkingDay(start) && startHalfDayType == 'S') {
        totalDays -= 0.5;
      }
      if (!_isNonWorkingDay(end) && endHalfDayType == 'F') {
        totalDays -= 0.5;
      }
    }

    return totalDays < 0 ? 0.0 : totalDays;
  }

  double getCalculatedDays() {
    return noOfDays;
  }

  void clearFormData() {
    selectedLeaveType = null;
    selectedLeaveTypeId = null;
    reason = '';
    startDate = null;
    endDate = null;
    selectedManager = null;
    selectedManagerId = null;
    selectedManagers = [];
    searchManagerId = '';
    selectedManagerId = '';
    noOfDays = 1.0;
    halfSelectionMode = 0;
    startHalfDayType = 'S';
    endHalfDayType = 'F';
    customHalfError = '';
    leaveTypeError = '';
    reasonError = '';
    startDateError = '';
    endDateError = '';
    managerError = '';
    managerrError = null;
    selectedShiftId = null;
    selectedShiftError = null;
    reasonController.clear();
    isEditMode = false;
    editingLeaveId = null;
    isOnlyReasonEditMode = false;
    leaveCancleReason = false;
    clearLeaveAttachment();
    clearAttachmentData();
    refreshingLeaveData();
    autoSelectShift();
    update([
      'leaveType',
      'reason',
      'startDate',
      'endDate',
      'halfMode',
      'customHalf',
      'customHalfError',
      'shiftSelection',
      managerDropdownKey,
      leaveRequestWidgetKey
    ]);
  }

  String? leaveCancleReasonFetching(LeaveRequest leaveRequest) {
    if (leaveRequest.id == null || leaveRequest.id!.isEmpty) return null;

    try {
      if (Get.isRegistered<LeaveRequestController>()) {
        final leaveRequestController = Get.find<LeaveRequestController>();
        final allLeaveRequests = leaveRequestController.allLeaveRequests;

        leave_request_model.LeaveRequest? matchingLeave;
        try {
          matchingLeave = allLeaveRequests.firstWhere(
            (leave) => leave.id == leaveRequest.id,
          );
        } catch (e) {
          return null;
        }

        if (matchingLeave.id != null &&
            matchingLeave.cancelReason != null &&
            matchingLeave.cancelReason!.toString().trim().isNotEmpty) {
          return matchingLeave.cancelReason!.toString();
        }
      }
    } catch (e) {
      LoggerService.log("Error : $e");
    }

    return null;
  }

  Future<void> editLeaveRequest(LeaveRequest leaveRequest) async {
    String clientId =
        GetStorage().read(LocalStorageKeyStrings.clientId).toString();

    isEditMode = true;
    editingLeaveId = leaveRequest.id;
    selectedLeaveType = _displayLeaveTypeName(leaveRequest.leaveTypeDetails.name);
    selectedLeaveTypeKey = leaveRequest.leaveTypeDetails.name;
    selectedLeaveTypeId = leaveRequest.id;
    leaveCancleReason = false;

    String? leaveCancelReason = leaveCancleReasonFetching(leaveRequest);
    if (leaveCancelReason != null && leaveCancelReason.isNotEmpty) {
      reason = leaveCancelReason;
      leaveCancleReason = true;
    } else {
    if (leaveRequest.cancelReason != null && leaveRequest.cancelReason!.isNotEmpty) {
        reason = leaveRequest.cancelReason!;
        leaveCancleReason = true;
      } else {
        reason = leaveRequest.leaveReason ?? '';
        leaveCancleReason = false;
      }
    }
    final bool hasCancelReason = (leaveRequest.cancelReason != null &&
            leaveRequest.cancelReason!.isNotEmpty) ||
        leaveCancleReason;

    isOnlyReasonEditMode = hasCancelReason &&
        (leaveRequest.status?.toLowerCase() == 'pending' ||
            leaveRequest.status?.toLowerCase() == 'pending_for_cancel');

    reasonController.text = reason;
    startDate = leaveRequest.leaveFrom;
    endDate = leaveRequest.leaveTill;
    selectedShiftId = leaveRequest.shiftId;

    if (leaveRequest.noOfDays != null) {
      if (leaveRequest.noOfDays is double) {
        noOfDays = leaveRequest.noOfDays as double;
      } else if (leaveRequest.noOfDays is int) {
        noOfDays = (leaveRequest.noOfDays as int).toDouble();
      } else if (leaveRequest.noOfDays is String) {
        noOfDays = double.tryParse(leaveRequest.noOfDays as String) ?? 1.0;
      } else {
        noOfDays = 1.0;
      }
    } else {
      noOfDays = 1.0;
    }

    if (leaveRequest.startHalfDayType != null ||
        leaveRequest.endHalfDayType != null) {
      halfSelectionMode = 1;
      startHalfDayType = leaveRequest.startHalfDayType ?? 'S';
      endHalfDayType = leaveRequest.endHalfDayType ?? 'F';
    } else {
      halfSelectionMode = 0;
      startHalfDayType = 'S';
      endHalfDayType = 'F';
    }

    try {
      attachmentFileNames.clear();
      uploadedFiles.clear();

      if (leaveRequest.leaveAttachmentMapping.isNotEmpty) {
        String? extractS3KeyFromUrl(String? urlOrKey) {
          if (urlOrKey == null || urlOrKey.isEmpty) return null;
          if (!urlOrKey.startsWith('http://') &&
              !urlOrKey.startsWith('https://')) {
            return urlOrKey;
          }
          try {
            final uri = Uri.parse(urlOrKey);
            if (uri.pathSegments.isEmpty) return null;
            return uri.pathSegments.join('/');
          } catch (e) {
            return urlOrKey;
          }
        }

        for (var firstAttachment in leaveRequest.leaveAttachmentMapping) {
          String? key;
          String? url;

          if (firstAttachment is Map<String, dynamic>) {
            final rawKey = firstAttachment['key'] ??
                firstAttachment['attachment_key'] ??
                firstAttachment['file_key'] ??
                firstAttachment['leave_attachment'];
            key = extractS3KeyFromUrl(rawKey?.toString());
            url = firstAttachment['url'];
          } else if (firstAttachment is String) {
            key = extractS3KeyFromUrl(firstAttachment);
          }

          if (key != null && key.isNotEmpty) {
            final rawFileName = key.split('/').last;
            final cleanFileName =
                rawFileName.split('?').first; 

            uploadedFiles.add(DocumentUploadData(
              url: '',
              key: key,
              filename: cleanFileName,
              mimetype: '',
            ));

            attachmentFileNames.add(cleanFileName);
          }
        }

        isFileButtonDisabled = false;
        existingAttachmentKey = uploadedFiles.last.key;
        selectedFileName = uploadedFiles.last.filename;
      } else {
        existingAttachmentKey = null;
        clearLeaveAttachment();
        isFileButtonDisabled = false;
      }
    } catch (e) {
      LoggerService.error("Error parsing attachments: $e");
      clearLeaveAttachment();
    }

    attachmentError = '';

    leaveTypeError = '';
    reasonError = '';
    startDateError = '';
    endDateError = '';
    customHalfError = '';
    managerError = '';

    LoggerService.log("Editing Leave Request ID: $editingLeaveId");
    LoggerService.log("Leave Type: $selectedLeaveType ($selectedLeaveTypeId)");
    LoggerService.log("Reason: $reason");
    LoggerService.log("Start Date: $startDate");
    LoggerService.log("End Date: $endDate");

    try {
      String? url;

      final response = await _leaveRepo.updateLeave(
        leaveId: editingLeaveId!,
        clientId: clientId,
      );
      String extractS3Key(String url) {
        if (url.startsWith('http')) {
          Uri uri = Uri.parse(url);
          return uri.pathSegments.skip(2).join('/');
        }
        return url;
      }

      final fetched = response?.leaveRequest;
      if (fetched != null) {
        final fetchedStart = fetched.startHalfDayType;
        final fetchedEnd = fetched.endHalfDayType;
        if (fetchedStart != null || fetchedEnd != null) {
          halfSelectionMode = 1;
          startHalfDayType = fetchedStart ?? startHalfDayType;
          endHalfDayType = fetchedEnd ?? endHalfDayType;
          update(['halfMode', 'customHalf']);
        }
        selectedShiftId = fetched.shiftId ?? selectedShiftId;
      }
    } catch (e) {
      LoggerService.error("Error fetching updated leave request: $e");
    }

    LocalStorageKeyStrings.appNavKey.currentContext
        ?.go(AppRoutes.leaveApplyScreen);

    update([
      'leaveType',
      'reason',
      'startDate',
      'endDate',
      'halfMode',
      'customHalf',
      'customHalfError',
      managerDropdownKey,
      leaveRequestWidgetKey,
      'leaveAttachment',
      'shiftSelection',
      uiUpdate,
    ]);
  }

  Future<void> updateLeaveRequest() async {
    if (editingLeaveId == null) return;

    bool reasonValid = validateReason();
    if (!isOnlyReasonEditMode) {
      bool startDateValid = validateStartDate();
      bool endDateValid = validateEndDate();
      bool customValid = validateCustomHalves();
      bool leaveTypeValid = validateLeaveType();
      bool attachmentValid = validateAttachment();
      bool shiftValid = validateShift();

      if (!reasonValid ||
          !startDateValid ||
          !endDateValid ||
          !customValid ||
          !leaveTypeValid ||
          !attachmentValid ||
          !shiftValid) {
        return;
      }
    } else {
      if (!reasonValid) {
        return;
      }
    }

    showLoadingDialog();
    try {
      final clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId).toString();
      final String loggedInUserId =
          GetStorage().read(LocalStorageKeyStrings.loggedInUserId).toString();
      final String targetUserId = selectedTargetUserId ?? loggedInUserId;

      final managerResponse =
          await _leaveRepo.getManagerId(clientId: clientId, userId: targetUserId);
      final String? managerId = managerResponse?.user.id;

      Map<String, dynamic> body;

      if (isOnlyReasonEditMode) {
        body = {
          "leave_type_id": selectedLeaveTypeId?.toString(),
          "leave_type": selectedLeaveTypeKey?.toString(),
          "leave_from": DateFormat('yyyy-MM-dd').format(startDate!),
          "leave_till": DateFormat('yyyy-MM-dd').format(endDate!),
          "search_approver_array": managerId != null ? [managerId] : [],
          "client_id": clientId,
          "no_of_days": noOfDays % 1 == 0
              ? noOfDays.toInt().toString()
              : noOfDays.toString(),
          "cancel_reason": reason,
          "shift_id": selectedShiftId != null ? selectedShiftId : null,
        };

        if (halfSelectionMode == 1) {
          body["start_half_day_type"] = startHalfDayType;

          if (startDate != null &&
              endDate != null &&
              !DateUtils.isSameDay(startDate!, endDate!)) {
            body["end_half_day_type"] = endHalfDayType;
          }
        }
      } else {
        double calculatedDays = _calculateDays();
        body = {
          "leave_type_id": selectedLeaveTypeId?.toString(),
          "leave_type": selectedLeaveTypeKey?.toString(),
          "leave_from": DateFormat('yyyy-MM-dd').format(startDate!),
          "leave_till": DateFormat('yyyy-MM-dd').format(endDate!),
          "search_approver_array": managerId != null ? [managerId] : [],
          "client_id": clientId,
          "no_of_days": calculatedDays % 1 == 0
              ? calculatedDays.toInt().toString()
              : calculatedDays.toString(),
          "leave_reason": reason,
          "is_half_day": halfSelectionMode == 1,
          "shift_id": selectedShiftId != null ? selectedShiftId : null,
        };

        if (halfSelectionMode == 1) {
          body["start_half_day_type"] = startHalfDayType;
          if (!DateUtils.isSameDay(startDate!, endDate!)) {
            body["end_half_day_type"] = endHalfDayType;
          }
        }

        if (uploadedFiles.isNotEmpty) {
          List<String> attachmentKeys = uploadedFiles
              .map((file) => file.key )
              .where((key) => key.isNotEmpty)
              .toList();

          body["leave_attachment"] = attachmentKeys;
}   else if (existingAttachmentKey != null &&
            existingAttachmentKey!.isNotEmpty) {
          body["leave_attachment"] = [existingAttachmentKey];
        } else {
          body["leave_attachment"] = [];
        }
      }

      LoggerService.log("Update body: $body");

      final response = await _leaveRepo.submitUpdatedLeave(
          leaveId: editingLeaveId!, data: body, clientId: clientId);

      if (response != null && (response.success == true)) {
        String msg = "Leave request updated successfully";
        if (response.message != null && response.message!.toString().isNotEmpty) {
          msg = response.message!.toString();
        }

        ToastServices.success("Success", msg);

        // Give a tiny delay for toast to register before navigation
        Future.delayed(const Duration(milliseconds: 300), () {
          LocalStorageKeyStrings.appNavKey.currentContext?.go(AppRoutes.leave);
          currentPage = 1;
          lastFetchedPage = 0;
          paginatedLeaveRequests.clear();
          totalItems = 0;
          isFetchingMore = false;
          getAllLeaveRequest(isInitial: true);
          clearFormData();
        });
      } else {
        String errMsg = "Failed to update leave request";
        if (response?.message != null && response!.message!.toString().isNotEmpty) {
          errMsg = response.message!.toString();
        }
        ToastServices.error("Error", errMsg);
      }
    } catch (e) {
      ToastServices.error("Error", e.toString());
    } finally {
      hideLoadingDialog();
    }
  }

  static const String visitorImageId = 'visitor_image';
  static const String whomToMeetId = 'whom_to_meet';
  static const String approvalStatusId = 'approval_status';
  String visitorTypeId = 'visitorType';
  static const String managerId = 'manager';
  static const String visitorTypeErrorId = 'visitorTypeError';
  static const String managerErrorId = 'managerError';

  String? selectedVisitorType;
  String visitorTypeError = '';

  bool validateVisitorType() {
    if (selectedVisitorType == null) {
      visitorTypeError = 'Please select a visitor type';
      update([visitorTypeErrorId]);
      return false;
    }
    visitorTypeError = '';
    update([visitorTypeErrorId]);
    return true;
  }

  void clearError(String id) {
    if (id == visitorTypeId) {
      visitorTypeError = '';
      update([visitorTypeErrorId]);
    } else if (id == managerId) {
      managerError = '';
      update([managerErrorId]);
    }
  }

  void setError(String id, String error) {
    if (id == visitorTypeId) {
      visitorTypeError = error;
      update([visitorTypeErrorId]);
    } else if (id == managerId) {
      managerError = error;
      update([managerErrorId]);
    }
  }

  bool isCardExpanded(int index) {
    return expandedCardIndex == index;
  }

  void resetCardExpansion() {
    expandedCardIndex = null;
    expandedSection = null;
    expandedCancelReasonIndex = null;
    expandedRejectedReasonIndex = null;
    expandedInfoKey = null;
    expandedLeaveTypeIndex = null;
    update([
      compensatoryOffWidgetKey,
      leaveRequestWidgetKey,
      regularizationWidgetKey,
      breakAdjustmentWidgetKey,
      hybridWorkWidgetKey,
      invalidAttendanceWidgetKey,
      leaveCountWidgetKey,
    ]);
  }

  Map<String, List<String>> selectedItemsMap = {};

  void updateSelectedItems(String id, List<String> values) {
    selectedItemsMap[id] = values;
    update([id]);
  }

  List<String> getSelectedItems(String id) {
    if (id == managerId) {
      return selectedManagers;
    }
    return selectedItemsMap[id] ?? [];
  }

  Future getAllLeaveCount({String? userId}) async {
    try {
      isLoaddingCount = true;
      update([leaveCountWidgetKey]);
      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      String? currentUserId =
          GetStorage().read(LocalStorageKeyStrings.loggedInUserId.toString());

      Map<String, dynamic> data = {
        "created_by": userId ?? currentUserId,
        "user_id": userId ?? currentUserId,
      };
      _leaveResponseDataCount = await _leaveRepo.getLeaveRequestCount(
          data: data, clientId: clientId.toString());
      isLoaddingCount = false;
      autoSelectLeaveType();

      update([leaveCountWidgetKey]);
    } catch (e) {
      ToastServices.error(
          "Error", "Something went wrong. Please try after some time!");
    }
  }

  Color getStatusColor(String status, {String? cancelReason}) {
    switch (status.toLowerCase()) {
      case 'approved':
        return Colors.green;
      case 'pending':
        // If cancelReason exists, it's a cancellation request (amber color)
        if (cancelReason != null && cancelReason.isNotEmpty) {
          return Colors.amber;
        }
        return Colors.orange;
      case 'rejected':
        return Colors.red;
      case 'pending_for_cancel':
        return Colors.amber;
      case 'cancelled':
        return Colors.grey;
      default:
        return Colors.orange;
    }
  }

  String getStatusLable(String status, {String? cancelReason}) {
    switch (status.toLowerCase()) {
      case 'approved':
        return "Approved";
      case 'pending':
        // If cancelReason exists, it's a cancellation request
        if (cancelReason != null && cancelReason.isNotEmpty) {
          return "Pending";
        }
        return "Pending";
      case 'rejected':
        return "Rejected";
      case 'pending_for_cancel':
        return "Pending";
      case 'cancelled':
        return "cancelled";
      default:
        return "Empty";
    }
  }

  Future<void> cancelLeave(String leaveId, String reason, {LeaveRequest? leaveRequest}) async {
    try {
      showLoadingDialog();

      String status;
      String successMessage;

      final DateTime leaveDate = leaveRequest?.leaveFrom ?? DateTime.now();
      final DateTime today = DateTime.now();
      final bool isFutureDate = leaveDate.isAfter(DateTime(today.year, today.month, today.day));

      if (isFutureDate) {
        status = "cancelled";
        successMessage = "Leave cancelled successfully";
      } else {
        status = "pending";
        successMessage = "Leave cancellation request submitted successfully";
      }

      Map<String, dynamic> data = {
        "status": status,
        "reason": reason,
      };

      final response = await _leaveRepo.updateLeaveStatus(
        data: data,
        leaveId: leaveId
      );

      if (response == true) {
        ToastServices.success("Success", successMessage);
        await refreshData();
      } else {
        ToastServices.error("Error", "Failed to submit cancellation request");
      }
    } catch (e) {
      ToastServices.error("Error", "Something went wrong. Please try again later!");
    } finally {
      hideLoadingDialog();
    }
  }

  bool shouldShowCancelButton(LeaveRequest leave) {
    if (leave.status == null || leave.leaveFrom == null) return false;

    final status = leave.status!.toLowerCase();

    if (status == 'cancelled' || status == 'canceled') return false;

    if (status == 'pending') {
      // For pending status: NO cancel button for any date (wait for approval first)
      return false;
    } else if (status == 'approved') {
      // For approved status: Show cancel button for all dates (past, current, future)
      return true;
    }

    return false;
  }

  // Tab management methods
  void selectTab(int index) {
    resetCardExpansion();
    selectedTabIndex = index;
    update([
      leaveRequestWidgetKey,
      regularizationWidgetKey,
      compensatoryOffWidgetKey,
      breakAdjustmentWidgetKey,
      hybridWorkWidgetKey,
      invalidAttendanceWidgetKey
    ]);

    // Fetch data based on selected tab
    switch (index) {
      case 0: // Leave
        if (paginatedLeaveRequests.isEmpty) {
          getAllLeaveRequest(isInitial: true);
        }
        break;
      case 1: // Regularization
        if (regularizationData.isEmpty) {
          getRegularizationData(isInitial: true);
        }
        break;
      case 2: // Compensatory Off
        if (compensatoryOffData.isEmpty) {
          getCompensatoryOffData(isInitial: true);
        }
        break;
      case 3: // Break Adjustment
        getBreakAdjustmentData(isInitial: true);
        break;
      case 4: // Hybrid Work
        getHybridWorkData(isInitial: true);
        break;
      case 5: // Invalid Attendance Requests
        getInvalidAttendanceData(isInitial: true);
        break;
      case 6: // Outdoor Duty
        getOutdoorDutyData(isInitial: true);
        break;
    }
  }

  Future<void> getInvalidAttendanceData({bool isInitial = true}) async {
    try {
      if (isInitial) {
        resetCardExpansion();
        invalidAttendanceCurrentPage = 1;
        invalidAttendanceLastFetchedPage = 0;
        invalidAttendanceData.clear();
        isLoadingInvalidAttendance = true;
      } else {
        if (isFetchingMoreInvalidAttendance ||
            invalidAttendanceData.length >= invalidAttendanceTotalItems) {
          return;
        }
        invalidAttendanceCurrentPage++;
        isFetchingMoreInvalidAttendance = true;
      }

      update([invalidAttendanceWidgetKey]);

      final Map<String, dynamic> data = {
        'page': invalidAttendanceCurrentPage.toString(),
        'limit': '10',
      };

    final response = await _leaveRepo.getInvalidAttendanceRequests(data: data);

    if (response != null && response.success == true && response.data != null) {
        if (isInitial) {
          invalidAttendanceData = response.data!;
        } else {
          invalidAttendanceData.addAll(response.data!);
        }
      invalidAttendanceTotalItems = response.pagination?.totalItems ?? invalidAttendanceData.length;
        invalidAttendanceLastFetchedPage = invalidAttendanceCurrentPage;
      }

      isLoadingInvalidAttendance = false;
      isFetchingMoreInvalidAttendance = false;
      update([invalidAttendanceWidgetKey]);
    } catch (e) {
      isLoadingInvalidAttendance = false;
      isFetchingMoreInvalidAttendance = false;
      update([invalidAttendanceWidgetKey]);
      LoggerService.error("Error fetching invalid attendance data: $e");
    }
  }

  Future<void> loadMoreInvalidAttendance() async {
    if (invalidAttendanceData.length >= invalidAttendanceTotalItems) {
      return;
    }
    await getInvalidAttendanceData(isInitial: false);
  }

  Future<void> deleteInvalidAttendance(String requestId) async {
    try {
      ShowLoadingDialog.showLoadingDialog();
    String clientId = GetStorage().read(LocalStorageKeyStrings.clientId) ?? '';

      final bool success = await _leaveRepo.deleteInvalidAttendanceRequest(
        clientId: clientId,
        requestId: requestId,
      );

      ShowLoadingDialog.hideLoadingDialog();

      if (success) {
      ToastServices.success('Success', 'Invalid attendance request deleted successfully');
        getInvalidAttendanceData(isInitial: true); // Refresh list
      } else {
        ToastServices.error('Error', 'Failed to delete request');
      }
    } catch (e) {
      ShowLoadingDialog.hideLoadingDialog();
      ToastServices.error('Error', e.toString());
      LoggerService.error("Error deleting invalid attendance request: $e");
    }
  }

  Future<void> getBreakAdjustmentData({bool isInitial = true}) async {
    try {
      String clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      if (isInitial) {
        breakAdjustmentCurrentPage = 1;
        breakAdjustmentLastFetchedPage = 0;
        breakAdjustmentData.clear();
        isLoadingBreakAdjustment = true;
      } else {
        if (isFetchingMoreBreakAdjustment ||
            breakAdjustmentData.length >= breakAdjustmentTotalItems) return;
        breakAdjustmentCurrentPage = (breakAdjustmentData.length ~/ 10) + 1;
        isFetchingMoreBreakAdjustment = true;
      }
      update([breakAdjustmentWidgetKey]);

      final response = await _regulationRepo.getMyOwnBreakAdjustmentRequests(data: {
        "page": breakAdjustmentCurrentPage.toString(),
        "limit": "10",
        // "client_id": clientId,
      });

      if (response != null) {
        if (isInitial) {
          breakAdjustmentData = response.data;
          breakAdjustmentLastFetchedPage = 1;
        } else {
          breakAdjustmentData.addAll(response.data);
          breakAdjustmentLastFetchedPage = breakAdjustmentCurrentPage;
        }
        breakAdjustmentTotalItems = response.pagination.total;
      }
    } catch (e) {
      LoggerService.error("Error fetching break adjustment: $e");
    } finally {
      isLoadingBreakAdjustment = false;
      isFetchingMoreBreakAdjustment = false;
      update([breakAdjustmentWidgetKey]);
    }
  }

  Future<void> loadMoreBreakAdjustmentRequests() async {
    if (breakAdjustmentData.length < breakAdjustmentTotalItems) {
      await getBreakAdjustmentData(isInitial: false);
    }
  }

  Future<void> getHybridWorkData({bool isInitial = true}) async {
    try {
      if (isInitial) {
        hybridWorkCurrentPage = 1;
        hybridWorkLastFetchedPage = 0;
        hybridWorkData.clear();
        isLoadingHybridWork = true;
      } else {
        if (isFetchingMoreHybridWork ||
            hybridWorkData.length >= hybridWorkTotalItems) return;
        hybridWorkCurrentPage = (hybridWorkData.length ~/ 10) + 1;
        isFetchingMoreHybridWork = true;
      }
      update([hybridWorkWidgetKey]);

      final response = await _leaveRepo.getHybridRequestsData(data: {
        "page": hybridWorkCurrentPage.toString(),
        "limit": "10",
      });

      if (response != null && response.data.isNotEmpty) {
        if (isInitial) {
          hybridWorkData = response.data;
          hybridWorkLastFetchedPage = 1;
        } else {
          hybridWorkData.addAll(response.data);
          hybridWorkLastFetchedPage = hybridWorkCurrentPage;
        }
        hybridWorkTotalItems = response.pagination.total;
      }
    } catch (e) {
      LoggerService.error("Error fetching hybrid work data: $e");
    } finally {
      isLoadingHybridWork = false;
      isFetchingMoreHybridWork = false;
      update([hybridWorkWidgetKey]);
    }
  }

  Future<void> loadMoreHybridRequests() async {
    if (hybridWorkData.length < hybridWorkTotalItems) {
      await getHybridWorkData(isInitial: false);
    }
  }

 

  // Reset tab selection to default (Leave tab)
  void resetToDefaultTab() {
    selectedTabIndex = 0;
    update([
      leaveRequestWidgetKey,
      regularizationWidgetKey,
      compensatoryOffWidgetKey,
      breakAdjustmentWidgetKey,
      hybridWorkWidgetKey,
      invalidAttendanceWidgetKey
    ]);
  }

  // Regularization methods
  Future<void> getRegularizationData({bool isInitial = false}) async {
    if (isInitial) {
      regularizationCurrentPage = 1;
      regularizationLastFetchedPage = 0;
      regularizationData.clear();
      regularizationTotalItems = 0;
      isFetchingMoreRegularization = false;
    }

    if (isFetchingMoreRegularization) return;

    isFetchingMoreRegularization = true;
    isLoadingRegularization = isInitial;
    update([regularizationWidgetKey]);

    try {
      String? clientId = GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      if (clientId == null || clientId.isEmpty) {
        ToastServices.error("Error", "Client ID not found");
        return;
      }

      Map<String, dynamic> data = {
        "type": "regularization",
        "page": regularizationCurrentPage.toString(),
        "limit": pageSize.toString(),
      };

      final response = await _leaveRepo.getRegularizationData(data: data);

      if (response != null && response.success == true) {
        if (response.data != null) {
          regularizationData.addAll(response.data!);
          regularizationTotalItems = response.pagination?.totalItems ?? 0;
          regularizationLastFetchedPage = regularizationCurrentPage;
          regularizationCurrentPage++;
        }
      } else {
        if (isInitial) {
          ToastServices.error("Error", "Failed to load regularization data");
        }
      }
    } catch (e) {
      LoggerService.log("Error in getRegularizationData: $e");
      if (isInitial) {
        ToastServices.error("Error", "Something went wrong while loading regularization data");
      }
    } finally {
      isLoadingRegularization = false;
      isFetchingMoreRegularization = false;
      update([regularizationWidgetKey]);
    }
  }

  Future<void> loadMoreRegularizationData() async {
    if (regularizationData.length < regularizationTotalItems) {
      await getRegularizationData();
    }
  }

  // Compensatory Off methods
  Future<void> getCompensatoryOffData({bool isInitial = false}) async {
    if (isInitial) {
      compensatoryOffCurrentPage = 1;
      compensatoryOffLastFetchedPage = 0;
      compensatoryOffData.clear();
      compensatoryOffTotalItems = 0;
      isFetchingMoreCompensatoryOff = false;
    }

    if (isFetchingMoreCompensatoryOff) return;

    isFetchingMoreCompensatoryOff = true;
    isLoadingCompensatoryOff = isInitial;
    update([compensatoryOffWidgetKey]);

    try {
      String? clientId = GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      if (clientId == null || clientId.isEmpty) {
        ToastServices.error("Error", "Client ID not found");
        return;
      }

      Map<String, dynamic> data = {
        // "type": "comp-off",
        "page": compensatoryOffCurrentPage.toString(),
        "limit": pageSize.toString(),
      };

      final response = await _leaveRepo.getCompensatoryOffData(data: data);

      if (response != null && response.success == true) {
        if (response.data != null) {
          compensatoryOffData.addAll(response.data!);
          compensatoryOffTotalItems = response.pagination?.totalItems ?? 0;
          compensatoryOffLastFetchedPage = compensatoryOffCurrentPage;
          compensatoryOffCurrentPage++;
        }
      } else {
        if (isInitial) {
          ToastServices.error("Error", "Failed to load compensatory off data");
        }
      }
      resetCardExpansion();
    } catch (e) {
      LoggerService.log("Error in getCompensatoryOffData: $e");
      if (isInitial) {
        ToastServices.error("Error", "Something went wrong while loading compensatory off data");
      }
    } finally {
      isLoadingCompensatoryOff = false;
      isFetchingMoreCompensatoryOff = false;
      update([compensatoryOffWidgetKey]);
    }
  }

  Future<void> loadMoreCompensatoryOffData() async {
    if (compensatoryOffData.length < compensatoryOffTotalItems) {
      await getCompensatoryOffData();
    }
  }

  // Refresh methods for each tab
  Future<void> refreshCurrentTab() async {
    switch (selectedTabIndex) {
      case 0: // Leave
        await refreshLeaveData();
        break;
      case 1: // Regularization
        await refreshRegularizationData();
        break;
      case 2: // Compensatory Off
        await refreshCompensatoryOffData();
        break;
      case 3: // Break Adjustment
        await getBreakAdjustmentData(isInitial: true);
        break;
      case 4: // Hybrid Work
        await getHybridWorkData(isInitial: true);
        break;
      case 5: // Invalid Attendance
        await getInvalidAttendanceData(isInitial: true);
        break;
      case 6: // Outdoor Duty
        await getOutdoorDutyData(isInitial: true);
        break;
    }
  }

  Future<void> refreshLeaveData() async {
    // Reset pagination state
    currentPage = 1;
    lastFetchedPage = 0;
    paginatedLeaveRequests.clear();
    totalItems = 0;
    isFetchingMore = false;

    // Fetch fresh data
    await getAllLeaveRequest(isInitial: true);
    update([leaveRequestWidgetKey]);
  }

  Future<void> refreshRegularizationData() async {
    // Reset pagination state
    regularizationCurrentPage = 1;
    regularizationLastFetchedPage = 0;
    regularizationData.clear();
    regularizationTotalItems = 0;
    isFetchingMoreRegularization = false;

    // Fetch fresh data
    await getRegularizationData(isInitial: true);
    update([regularizationWidgetKey]);
  }

  Future<void> refreshCompensatoryOffData() async {
    // Reset pagination state
    compensatoryOffCurrentPage = 1;
    compensatoryOffLastFetchedPage = 0;
    compensatoryOffData.clear();
    compensatoryOffTotalItems = 0;
    isFetchingMoreCompensatoryOff = false;

    // Fetch fresh data
    await getCompensatoryOffData(isInitial: true);
    update([compensatoryOffWidgetKey]);
  }

  Future<bool> cancelRegularization({required Map<String, dynamic> data}) async {
    try {
      final success = await _leaveRepo.cancelRegularization(data: data);
      return success;
    } catch (e) {
      LoggerService.log("Error in cancelRegularization: $e");
      return false;
    }
  }

  Future<void> deleteLeave(String leaveId) async {
    try {
      showLoadingDialog();

      String? clientId = GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      if (clientId == null || clientId.isEmpty) {
        ToastServices.error("Error", "Client ID not found");
        hideLoadingDialog();
        return;
      }

      Map<String, dynamic> data = {"client_id": clientId};

      final response = await _leaveRepo.deleteLeave(
          leaveId: leaveId, data: data, clientId: clientId);

      if (response == true) {
        ToastServices.success("Success", "Leave request deleted successfully");
        await refreshLeaveData();
        getAllLeaveCount();
      } else {
        ToastServices.error("Error", "Failed to delete leave request");
      }
    } catch (e) {
      LoggerService.log("Error in deleteLeave: $e");
      ToastServices.error("Error", "Something went wrong. Please try again later!");
    } finally {
      hideLoadingDialog();
    }
  }

  void showDeleteConfirmationDialog(BuildContext context, String leaveId) {
    DeleteConfirmationDialog.show(
      context: context,
      title: "Confirm Delete",
      message: "Are you sure you want to delete this leave request?",
      onCancel: () {
      },
      onConfirm: () {
        deleteLeave(leaveId);
      },
    );
  }
}
