import 'package:get/get.dart';

class TaskController extends GetxController {
  // Widget update key
  final String taskUiUpdateKey = "leaveUi";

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
