import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:get/state_manager.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import 'package:office_book_app/utils/widgets/loader/show_loading_dialog.dart';

import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/navigation/route_manager.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../model/get_manager_response_model.dart';
import '../model/leave_request_response_model.dart';
import '../repo/leave_repo.dart';

import '../model/leave_master_model.dart';

class LeaveController extends GetxController {
  final LeaveRepo _leaveRepo = LeaveRepo();
  // widget rebuild key
  final String leaveShimmerKey = 'calendarShimmerKey';

  static const String leaveDataWidgetKey = 'leaveDataWidgetKey';
  static const String checkApplyScreen = 'checkApplyScreen';
  static const String leaveRequestWidgetKey = 'leaveRequestWidgetKey';

  bool isLoading = true;

  @override
  void onInit() {
    getAllLeaveData();
    getAllLeaveRequest();
    getAllManagerResponse();
    super.onInit();
    Timer(const Duration(seconds: 2), () {
      isLoading = false;
      update([leaveShimmerKey]);
    });
  }

  final LeaveRepo leaveRepo = LeaveRepo();

  LeaveMasterResponseModel? _leaveResponseData;

  LeaveMasterResponseModel? get leaveDataResponse => _leaveResponseData;

  List<Map<String, String>> get leaveTypes {
    if (_leaveResponseData?.leaveConfigs != null &&
        _leaveResponseData!.leaveConfigs!.isNotEmpty) {
      return _leaveResponseData!.leaveConfigs!.map((leaveConfig) {
        return {
          'id': leaveConfig.id ?? '',
          'name': leaveConfig.name ?? '',
        };
      }).toList();
    }
    return [];
  }

// Use this method if your dropdown only needs the names as strings
  List<String> get leaveTypeNames {
    if (_leaveResponseData?.leaveConfigs != null &&
        _leaveResponseData!.leaveConfigs!.isNotEmpty) {
      return _leaveResponseData!.leaveConfigs!
          .map((leaveConfig) => leaveConfig.name ?? '')
          .where((name) => name.isNotEmpty)
          .toList();
    }
    return [];
  }

  Future getAllLeaveData() async {
    isLoading = true;
    update([leaveDataWidgetKey]);
    String? clientId =
        GetStorage().read(LocalStorageKeyStrings.clientId.toString());
    Map<String, dynamic> data = {"client_id": clientId};
    _leaveResponseData = await leaveRepo.getLeaveData(data: data);
    isLoading = false;
    update([leaveDataWidgetKey]);
  }

  LeaveRequestResponseModel? _leaveRequestResponse;

  LeaveRequestResponseModel? get leaveRequestResponse => _leaveRequestResponse;

  Future getAllLeaveRequest() async {
    try {
      isLoading = true;
      update([leaveRequestWidgetKey]);
      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      Map<String, dynamic> data = {"client_id": clientId};
      _leaveRequestResponse = await leaveRepo.getLeaveRequest(data: data);
      isLoading = false;
      update([leaveRequestWidgetKey]);
    } catch (e) {
      ToastServices.error(
          "Error", "Somethings Went's Wrong Please Try After Some time !");
    }
  }

GetManagerResponseModel? _managerResponseModelData;
GetManagerResponseModel? get managerResponseModelData => _managerResponseModelData;

// Get managers for dropdown - returns a list of maps with id and name
List<Map<String, String>> get managerMaps {
  if (_managerResponseModelData?.users != null &&
      _managerResponseModelData!.users!.isNotEmpty) {
    return _managerResponseModelData!.users!.map((user) {
      return {
        'id': user.user?.id ?? '',
        'name': '${user.user?.firstName ?? ''} ${user.user?.lastName ?? ''}'.trim(),
      };
    }).toList();
  }
  return [];
}

// Get only manager names as strings
List<String> get managerNames {
  if (_managerResponseModelData?.users != null &&
      _managerResponseModelData!.users!.isNotEmpty) {
    return _managerResponseModelData!.users!
        .map((user) => '${user.user?.firstName ?? ''} ${user.user?.lastName ?? ''}'.trim())
        .where((name) => name.isNotEmpty)
        .toList();
  }
  return [];
}

Future<void> getAllManagerResponse() async {
  try {
    _managerResponseModelData = await leaveRepo.getManagerResponse();
  } catch (e) {
    ToastServices.error("Error", "$e");
  }
}


  // final List<String> managers = [
  //   'John Doe',
  //   'Jane Smith',
  //   'Alex Johnson',
  //   'Sarah Williams'
  // ];

  String? selectedLeaveType;
  String? selectedLeaveTypeId;
  String reason = '';
  DateTime? startDate;
  DateTime? endDate;
  String? selectedManager;
  String? selectedManagerId;

  String leaveTypeError = '';
  String reasonError = '';
  String startDateError = '';
  String endDateError = '';
  String managerError = '';

  void selectLeaveType(String? type) {
    selectedLeaveType = type;

    if (type != null && _leaveResponseData?.leaveConfigs != null) {
      final matchingConfig = _leaveResponseData!.leaveConfigs!.firstWhere(
        (config) => config.name == type,
        orElse: () => LeaveConfig(),
      );
      selectedLeaveTypeId = matchingConfig.name;
      debugPrint('Selected Leave Type ID: $selectedLeaveTypeId');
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

  // void selectManager(String? manager) {
  //   selectedManager = manager;
  //   validateManager();
  //   update(['manager']);
  // }
 void selectManager(String? managerName) {
  if (managerName != null && _managerResponseModelData?.users != null) {
    // Find the user by full name
    final matchingUser = _managerResponseModelData!.users!.firstWhere(
      (user) => '${user.user?.firstName ?? ''} ${user.user?.lastName ?? ''}'.trim() == managerName,
      orElse: () => UserElement(),
    );
    
    selectedManager = managerName;
    selectedManagerId=matchingUser.user?.id;
    debugPrint('Selected Manager Name: $managerName');
    debugPrint('Selected Manager ID: $selectedManager');
  } else {
    selectedManager = null;
  }
  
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
      debugPrint('Leave Type ID: $selectedLeaveTypeId');
      debugPrint('Reason: $reason');
      debugPrint('Start Date: ${DateFormat('yyyy-MM-dd').format(startDate!)}');
      debugPrint('End Date: ${DateFormat('yyyy-MM-dd').format(endDate!)}');
      debugPrint('Manager: $selectedManager');
      leaveCreate();
    } else {
      ToastServices.error(
        'Error',
        'Please fix the errors in the form',
      );
    }
  }

  void leaveCreate() async {
    showLoadingDialog();
    try {
      Map<String, dynamic> data = {
        "leave_type":
            selectedLeaveTypeId.toString(),
        "date_from": DateFormat('yyyy-MM-dd').format(startDate!).toString(),
        "date_to": DateFormat('yyyy-MM-dd').format(endDate!).toString(),
        "leave_reason": reason.toString(),
        "search_approver_array": [selectedManagerId],
        "client_id":
            GetStorage().read(LocalStorageKeyStrings.clientId).toString(),
      };
      debugPrint("payload data : $data");
      final response = await _leaveRepo.applyLeave(data: data);
      if (response['success'] == true) {
        ToastServices.success("Success", response['message'].toString());
        LocalStorageKeyStrings.appNavKey.currentContext?.go(AppRouter.leave);
        getAllLeaveData();
        getAllLeaveRequest();
        clearFormData();
      } else {
        ToastServices.error("Error", response['message'].toString());
      }
    } catch (e) {
      ToastServices.error(
          "Error", "Somethings Wents Wrong Please Try AfterSome Time !");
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
    leaveTypeError = '';
    reasonError = '';
    startDateError = '';
    endDateError = '';
    managerError = '';

    update(['leaveType', 'reason', 'startDate', 'endDate', 'manager']);
  }
}
