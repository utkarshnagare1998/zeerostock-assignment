import 'dart:async';

import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/features/task/model/task_details_model.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../repo/task_repo.dart';

class TaskController extends GetxController {
  final String taskUiUpdateKey = "leaveUi";
  static const String taskDataWidgetKey = 'taskDataWidgetKey';
  
  bool isLoading = true;

  @override
  void onInit() {
    getAllTaskData();
    super.onInit();
    Timer(const Duration(seconds: 2), () {
      isLoading = false;
      update([taskUiUpdateKey]);
    });
  }

  TaskDetailsModel? _taskResponseData;
  TaskDetailsModel? get taskDataResponse => _taskResponseData;
  TaskRepo _taskRepo = TaskRepo();

  Future<void> getAllTaskData() async {
    try {
      isLoading = true;
      update([taskDataWidgetKey]);
      String? clientId = GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      if (clientId == null) {
        throw Exception("Client ID not found");
      }
      Map<String, dynamic> data = {"client_id": clientId};
      _taskResponseData = await _taskRepo.getTaskData(data: data);
    } finally {
      isLoading = false;
      update([taskDataWidgetKey]);
    }
  }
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
