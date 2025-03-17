import 'dart:async';

import 'package:get/get.dart';

class TaskController extends GetxController {
  // Widget update key
  final String taskUiUpdateKey = "leaveUi";

  bool isLoading = true;

  @override
  void onInit() {
    super.onInit();
    Timer(const Duration(seconds: 2), () {
      isLoading = false;
      update([taskUiUpdateKey]);
    });
  }

  // Main handle UI key
  bool isActive = false;
  void toggleTaskUpdateView() {
    isActive = !isActive;
    update([taskUiUpdateKey]);
  }

  final List<String> leaveTypes = [
    'Annual Leave',
    'Sick Leave',
    'Personal Leave',
    'Maternity Leave',
    'Paternity Leave'
  ];
  String? selectedLeaveType;
  String? selectedManager;

  String leaveTypeError = '';
  String managerError = '';

  void updateSelectedLeaveType(String? newValue) {
    selectedLeaveType = newValue;
    update(['leaveType']);
  }

  void updateSelectedManager(String? newValue) {
    selectedManager = newValue;
    update(['manager']);
  }
}
