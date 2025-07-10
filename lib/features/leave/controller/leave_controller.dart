import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';

import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/navigation/app_routes.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../../utils/widgets/loader/show_loading_dialog.dart';
import '../../bottom_nav_bar/bottom_nav_bar_controller.dart';
import '../model/get_count_response_model.dart';
import '../model/get_manager_response_model.dart';
import '../model/leave_request_response_model.dart';
import '../repo/leave_repo.dart';


class LeaveController extends GetxController {
  final LeaveRepo _leaveRepo = LeaveRepo();
  // widget rebuild key
  final String leaveShimmerKey = 'calendarShimmerKey';

  static const String leaveDataWidgetKey = 'leaveDataWidgetKey';
  static const String checkApplyScreen = 'checkApplyScreen';
  static const String leaveRequestWidgetKey = 'leaveRequestWidgetKey';
  static const String leaveCountWidgetKey = 'leaveCountWidgetKey';
  static const String managerDropdownKey = 'manager';

  final TextEditingController reasonController = TextEditingController();

  bool isLoading = true;
  bool isLoaddingCount = true;
  String? searchManagerId;
  bool enableApplyButton = false;

  @override
  void onInit() {
    getAllLeaveRequest();
    getAllManagerResponse();
    getAllLeaveCount();
    reasonController.addListener(
      () {
        reason = reasonController.text.trim();
      },
    );
    super.onInit();
    Timer(const Duration(seconds: 1), () {
      isLoading = false;
      update([leaveShimmerKey]);
    });
  }

  // void applyButton() {
  //   bool isEnable = leaveTypes.isNotEmpty &&
  //       reason.isNotEmpty &&
  //       startDate != null &&
  //       endDate != null ;
  //   enableApplyButton = isEnable;
  //   update([leaveDataWidgetKey, leaveRequestWidgetKey]);
  // }

  Future<void> refreshData() async {
    getAllLeaveRequest();
    // getAllManagerResponse();
    getAllLeaveCount();

    super.onInit();
    Timer(const Duration(seconds: 1), () {
      isLoading = false;
      update([leaveShimmerKey]);
    });
  }

  final LeaveRepo leaveRepo = LeaveRepo();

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

  // Use this method if your dropdown only needs the names as strings
  List<String> get leaveTypeNames {
    if (_leaveResponseDataCount!.leaveStatistics != null &&
        _leaveResponseDataCount!.leaveStatistics!.isNotEmpty) {
      return _leaveResponseDataCount!.leaveStatistics!
          .map((leaveConfig) => leaveConfig.leaveType ?? '')
          .where((name) => name.isNotEmpty)
          .toList();
    }
    return [];
  }

  LeaveRequestResponseModel? _leaveRequestResponse;

  LeaveRequestResponseModel? get leaveRequestResponse => _leaveRequestResponse;
////////////////
   bool isoading = true;
  bool isFetchingMore = false;
  int currentPage = 1;
  final int pageSize = 20; // Number of items per page
  int totalItems = 0;
  List<LeaveRequest> paginatedLeaveRequests = [];

  Future<void> getAllLeaveRequest({bool isInitial = true}) async {
    try {
      if (isInitial) {
        currentPage = 1;
        paginatedLeaveRequests.clear();
        isoading = true;
      } else {
        isFetchingMore = true;
      }
      update([leaveRequestWidgetKey]);

      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());

      Map<String, dynamic> data = {
        "client_id": clientId,
        "page": currentPage.toString(),
        "limit": pageSize.toString(),
      };

      final response = await _leaveRepo.getLeaveRequest(data: data);
      if (response != null && response.leaveRequests != null) {
        if (isInitial) {
          paginatedLeaveRequests = response.leaveRequests!;
        } else {
          paginatedLeaveRequests.addAll(response.leaveRequests!);
        }
        totalItems = response.totalLeaveRequests ?? paginatedLeaveRequests.length;
      }

      isoading = false;
      isFetchingMore = false;
      update([leaveRequestWidgetKey]);
    } catch (e) {
      isoading = false;
      isFetchingMore = false;
      update([leaveRequestWidgetKey]);
      ToastServices.error("Error", "Failed to load leave data");
    }
  }

  Future<void> loadMoreLeaveRequests() async {
    if (!isFetchingMore && paginatedLeaveRequests.length < totalItems) {
      currentPage++;
      await getAllLeaveRequest(isInitial: false);
    }
  }

  GetManagerResponseModel? _managerResponseModelData;
  GetManagerResponseModel? get managerResponseModelData =>
      _managerResponseModelData;

  // Get managers for dropdown - returns a list of maps with id and name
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

  // Get only manager names as strings for dropdown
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
      _managerResponseModelData = await leaveRepo.getManagerResponse();
      update([
        managerDropdownKey
      ]); // Update the manager dropdown when data is loaded
    } catch (e) {
      ToastServices.error("Error", "$e");
    }
  }

  // Track the currently expanded card index
  int? expandedCardIndex;
  static const String leaveHistoryCardKey = 'leaveHistoryCardKey';

  // Toggle expansion for a specific card
  void toggleCardExpansion(int index) {
    // If this card is already expanded, collapse it
    if (expandedCardIndex == index) {
      expandedCardIndex = null;
    } else {
      // Otherwise, collapse the previous card and expand this one
      expandedCardIndex = index;
    }
    // Update all cards to reflect the change
    update([leaveHistoryCardKey]);
  }

  // Check if a specific card is expanded
  bool isCardExpanded(int index) {
    return expandedCardIndex == index;
  }

  String? selectedLeaveType;
  String? selectedLeaveTypeId;
  String reason = '';
  DateTime? startDate;
  DateTime? endDate;
  String? selectedManager; // Single manager (for backward compatibility)
  String? selectedManagerId; // Single manager ID (for backward compatibility)

  // For multiple manager selection
  List<String> selectedManagers = []; // Store the selected manager names
  // List<String> selectedManagerIds = []; // Store the selected manager IDs
  String leaveTypeError = '';
  String reasonError = '';
  String startDateError = '';
  String endDateError = '';
  String managerError = '';

  void selectLeaveType(String? type) {
    selectedLeaveType = type;

    if (type != null && _leaveResponseDataCount!.leaveStatistics != null) {
      final matchingConfig =
          _leaveResponseDataCount!.leaveStatistics!.firstWhere(
        (config) => config.leaveType == type,
        orElse: () => LeaveStatistic(),
      );
      selectedLeaveTypeId = matchingConfig.leaveType;
    } else {
      selectedLeaveTypeId = null;
    }

    validateLeaveType();

    update(['leaveType']);
  }

  void setReason(String value) {
    reason = value;
    validateReason();
    update(['reason']);
  }

  void setStartDate(DateTime? date) {
    startDate = date;
    validateStartDate();

    if (endDate != null) validateEndDate();
    update(['startDate', 'endDate']);
  }

  void setEndDate(DateTime? date) {
    endDate = date;
    validateEndDate();
    update(['endDate']);
  }

  // Method for single manager selection (keeping for backward compatibility)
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
      reasonError = 'Please provide a reason for your leave';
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

  // For single manager validation
  bool validateManager() {
    if (selectedManager == null) {
      managerError = 'Please select a manager';
      update(['managerError']);
      return false;
    }
    managerError = '';
    update(['managerError']);
    return true;
  }

  // Validate all form fields - update to use multiple managers validation
  bool validateAll() {
    bool leaveTypeValid = validateLeaveType();
    bool reasonValid = validateReason();
    bool startDateValid = validateStartDate();
    bool endDateValid = validateEndDate();

    return leaveTypeValid && reasonValid && startDateValid && endDateValid;
  }

  bool get hasSelfLeaveApproverPermission {
    final BottomNavBarController bottomNavController =
        Get.find<BottomNavBarController>();
    return bottomNavController.hasPermissionAction('MP', 'self_leave_approver');
  }

  // Updated method to get manager name based on permission
  String? get getManagerName {
    if (hasSelfLeaveApproverPermission) {
      // If user has self_leave_approver permission, show their own name
      return GetStorage().read(LocalStorageKeyStrings.userName);
    } else {
      // If no self approval permission, show assigned manager
      return GetStorage().read(LocalStorageKeyStrings.searchManagerName);
    }
  }

  void submitApplication() {
    if (validateAll()) {
      leaveCreate();
    } else {
      ToastServices.error(
        'Error',
        'Please fill in all required fields!',
      );
    }
  }

  void leaveCreate() async {
    if (hasSelfLeaveApproverPermission) {
      // If user has self_leave_approver permission, use logged in user ID
      searchManagerId = GetStorage().read(LocalStorageKeyStrings.loggedInUserId);
    } else {
      // Use assigned manager ID
      searchManagerId = GetStorage().read(LocalStorageKeyStrings.searchManagerId);
    }
    if (searchManagerId == null || searchManagerId!.isEmpty) {
      // LocalStorageKeyStrings.appNavKey.currentContext?.pop();
      ToastServices.error(
          "Error", "No Approver Found, Please contact your Administrator.");
      return;
    }
    showLoadingDialog();
    try {
      Map<String, dynamic> data = {
        "leave_type": selectedLeaveTypeId.toString(),
        "date_from": DateFormat('yyyy-MM-dd').format(startDate!).toString(),
        "date_to": DateFormat('yyyy-MM-dd').format(endDate!).toString(),
        "leave_reason": reason.toString(),
        "search_approver_array": [
          searchManagerId.toString()
          ],
        "client_id":
            GetStorage().read(LocalStorageKeyStrings.clientId).toString(),
      };
      LoggerService.log("payload data : $data");
      final response = await _leaveRepo.applyLeave(data: data);
      if (response['success'] == true) {
        ToastServices.success("Success", response['message'].toString());
        LocalStorageKeyStrings.appNavKey.currentContext?.go(AppRoutes.leave);

        getAllLeaveRequest();
        clearFormData();
      } else {
        ToastServices.error("Error", response['message'].toString());
      }
    } catch (e) {
      ToastServices.error(
          "Error", "You already have an leave request for these dates.");
    } finally {
      hideLoadingDialog();
    }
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
    leaveTypeError = '';
    reasonError = '';
    startDateError = '';
    endDateError = '';
    managerError = '';
    reasonController.clear();


    update(['leaveType', 'reason', 'startDate', 'endDate', managerDropdownKey]);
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

  // Validate visitor type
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

  // Clear error for a specific field
  void clearError(String id) {
    if (id == visitorTypeId) {
      visitorTypeError = '';
      update([visitorTypeErrorId]);
    } else if (id == managerId) {
      managerError = '';
      update([managerErrorId]);
    }
  }

  // Set error message for a specific field
  void setError(String id, String error) {
    if (id == visitorTypeId) {
      visitorTypeError = error;
      update([visitorTypeErrorId]);
    } else if (id == managerId) {
      managerError = error;
      update([managerErrorId]);
    }
  }

  // Map to hold selected items for visitor types and managers
  Map<String, List<String>> selectedItemsMap = {};

  // Update selected items for a specific dropdown
  void updateSelectedItems(String id, List<String> values) {
    selectedItemsMap[id] = values;

    update([id]);
  }

  // Get selected items for a dropdown
  List<String> getSelectedItems(String id) {
    if (id == managerId) {
      return selectedManagers;
    }
    return selectedItemsMap[id] ?? [];
  }

  ///get leave count response

  Future getAllLeaveCount() async {
    try {
      isLoaddingCount = true;
      update([leaveCountWidgetKey]);
      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      String? userId =
          GetStorage().read(LocalStorageKeyStrings.loggedInUserId.toString());

      Map<String, dynamic> data = {"client_id": clientId, "created_by": userId};
      _leaveResponseDataCount =
          await leaveRepo.getLeaveRequestCount(data: data);
      isLoaddingCount = false;
      update([leaveCountWidgetKey]);
    } catch (e) {
      ToastServices.error(
          "Error", "Somethings Went's Wrong Please Try After Some time !");
    }
  }

  Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  String getStatusLable(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return "Approved";
      case 'pending':
        return "Pending";
      case 'rejected':
        return "Rejected";
      default:
        return "Empty";
    }
  }
}
