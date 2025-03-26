import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:get/state_manager.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:office_book_app/utils/networks/toast_services/toast_services.dart';

import '../../../utils/constants/local_storage_key_strings.dart';
import '../model/leave_dashboard_model.dart';
import '../repo/leave_repo.dart';

class LeaveController extends GetxController {

  final String leaveShimmerKey = 'calendarShimmerKey';
  static const String leaveDataWidgetKey = 'leaveDataWidgetKey';
  static const String checkApplyScreen = 'checkApplyScreen';

  bool isLoading = true; 

  @override
  void onInit() {
    super.onInit();
    Timer(const Duration(seconds: 2), () {
      isLoading = false;
      update([leaveShimmerKey]);
    });
    getAllLeaveData();
  }

  LeaveRepo leaveRepo = LeaveRepo();

  LeaveModel? _leaveResponseData;

  LeaveModel? get leaveDataResponse => _leaveResponseData;

  Future getAllLeaveData() async {
    print("Call");
    isLoading = true;
    update([leaveDataWidgetKey]); 

    String? userId = GetStorage().read(LocalStorageKeyStrings.loggedInUserId.toString());
    print("Getting userId: \$userId");

    _leaveResponseData = await leaveRepo.getLeaveData(userId: userId);
    print("Call end");

    isLoading = false;
    update([leaveDataWidgetKey]);
  }


  final List<String> leaveTypes = [
    'Annual Leave',
    'Sick Leave',
    'Personal Leave',
    'Maternity Leave',
    'Paternity Leave'
  ];
  final List<String> managers = [
    'John Doe',
    'Jane Smith',
    'Alex Johnson',
    'Sarah Williams'
  ];

  String? selectedLeaveType;
  String reason = '';
  DateTime? startDate;
  DateTime? endDate;
  String? selectedManager;

  String leaveTypeError = '';
  String reasonError = '';
  String startDateError = '';
  String endDateError = '';
  String managerError = '';

  void selectLeaveType(String? type) {
    selectedLeaveType = type;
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

  void selectManager(String? manager) {
    selectedManager = manager;
    validateManager();
    update(['manager']);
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
      update(['reasonError']);
      return false;
    }
    reasonError = '';
    update(['reasonError']);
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


  bool validateAll() {
    bool leaveTypeValid = validateLeaveType();
    bool reasonValid = validateReason();
    bool startDateValid = validateStartDate();
    bool endDateValid = validateEndDate();
    bool managerValid = validateManager();
    return leaveTypeValid &&
        reasonValid &&
        startDateValid &&
        endDateValid &&
        managerValid;
  }

  void submitApplication() {
    if (validateAll()) {
      debugPrint('Leave Type: $selectedLeaveType');
      debugPrint('Reason: $reason');
      debugPrint('Start Date: ${DateFormat('yyyy-MM-dd').format(startDate!)}');
      debugPrint('End Date: ${DateFormat('yyyy-MM-dd').format(endDate!)}');
      debugPrint('Manager: $selectedManager');
    } else {
      ToastServices.error(
        'Error',
        'Please fix the errors in the form',
      );
    }
  }
}
