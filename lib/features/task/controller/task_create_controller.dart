import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/features/dashboard/controller/calendar_controller.dart';


class TaskCreateController extends GetxController {
  final formKey = GlobalKey<FormState>();

  String taskTypeKey = "taskType";
  String statusKey = 'statusState';
  String projectStateKey = "projectState";
  String milestoneSprintKey = "milestoneSprint";
  String tagsStateKey = "tagsKey";
  String nameKey = "nameKey";
  String emailKey = "emailKey";
  String parentTaskKey = "parentTask";

  final taskTypeController = TextEditingController();
  final emailController = TextEditingController();
  final nameController = TextEditingController();
  final taskTitleController = TextEditingController();
  final taskDetailsController = TextEditingController();
  final projectController = TextEditingController();
  final statusController = TextEditingController();
  final milestoneSprintController = TextEditingController();
  final tagsController = TextEditingController();
  final dueDateController = TextEditingController();
  final parentTaskController = TextEditingController();
  final observerController = TextEditingController();

  List<String> taskTypeOptions = ['Controller', 'screen', 'widgets'];
  List<String> statusOptions = ['Avalable', 'UnAvailable'];
  List<String> projectOptions = ['Baap Project', 'Comsense Project'];
  List<String> milestoneSprintOptions = ['Sprint 1', 'Sprint 2'];
  List<String> tagsOptions = ['Tag 1', 'Tag 2'];
  List<String> emailNameOptions = ['Alia', 'John', 'Jerry'];
  List<String> parentTaskOptions = ['Task 1', 'Task 2'];
  List<String> nameOptions = ['Alia', 'John'];

  String taskTypeValue = '';
  String statusValues = '';
  String projectValues = '';
  String milestoneSprintValues = '';
  String tagsValues = '';
  String managerError = '';
  String emailNameValues = '';
  String nameValues = '';
  String parentTaskValues = '';
  String? selectedMilestone;

  // String? selectedManager;
  // String? selectedManagerId;

  @override
  void onInit() {
    super.onInit();
    // getTaskResponse();
  }

  void selectTaskType(String value) {
    taskTypeValue = value;
    update([taskTypeKey]);
  }

  void selectStatus(String statusValue) {
    statusValues = statusValue;
    update([statusKey]);
  }

  void selectEmailName(String emailValue) {
    emailNameValues = emailValue;
    update([emailKey]);
  }

  void selectName(String nameValue) {
    nameValues = nameValue;
    update([nameKey]);
  }

  void selectProject(String projectValue) {
    projectValues = projectValue;
    update([projectStateKey]);
  }

  void selectMilestoneSprint(String milestoneSprintValue) {
    milestoneSprintValues = milestoneSprintValue;
    update([milestoneSprintKey]);
  }

  void selectTags(String tagsValue) {
    tagsValues = tagsValue;
    update([tagsStateKey]);
  }

  void selectname(String value) {
    update([nameKey]);
  }

  void selectemail(String value) {
    update([emailKey]);
  }

  void selectParetTask(String value) {
    parentTaskValues = value;
    update([parentTaskKey]);
  }

  void printFormValues() {
    if (formKey.currentState!.validate()) {
      print("Task Type: $taskTypeValue");
      print("Email Or Name: $emailNameValues");
      print("Task Title : ${taskTitleController.text}");
      print("Task Details : ${taskDetailsController.text}");
      print("Project : $projectValues");
      print("Status : $statusValues");
      print("Milestone / Sprint: $milestoneSprintValues");
      print("Tags : $tagsValues");
      print("Due Date: ${Get.find<CalendarController>().dateController.text}");
      print("Parent Task: $parentTaskValues");
      print("Observer Person Name and email : $nameValues");
    } else {
      print("Form validation failed.");
    }
  }

  // search Functionality

  // TaskDetailsModel? _taskDetailsModel;
  // TaskDetailsModel? get taskdetailModel => _taskDetailsModel;

  // GetManagerResponseModel? _managerResponseModelData;
  // GetManagerResponseModel? get managerResponseModelData =>
  //     _managerResponseModelData;

  // final TaskRepo taskRepo = TaskRepo();

  // Future<void> getTaskResponse() async {
  //   try {
  //     _taskDetailsModel = await taskRepo.getTaskData(data: {});
  //   } catch (e) {
  //     ToastServices.error("Error", "$e");
  //   }
  // }

  // List<String> get managerNames {
  //   if (_managerResponseModelData?.users != null &&
  //       _managerResponseModelData!.users!.isNotEmpty) {
  //     return _managerResponseModelData!.users!
  //         .map((user) =>
  //             '${user.user?.firstName ?? ''} ${user.user?.lastName ?? ''}'
  //                 .trim())
  //         .where((name) => name.isNotEmpty)
  //         .toList();
  //   }
  //   return [];
  // }

  // void selectManager(String? managerName) {
  //   if (managerName != null && _managerResponseModelData?.users != null) {
  //     final matchingUser = _managerResponseModelData!.users!.firstWhere(
  //       (user) =>
  //           '${user.user?.firstName ?? ''} ${user.user?.lastName ?? ''}'
  //               .trim() ==
  //           managerName,
  //       orElse: () => UserElement(),
  //     );

  //     selectedManager = managerName;
  //     selectedManagerId = matchingUser.user?.id;
  //     debugPrint('Selected Manager Name: $managerName');
  //     debugPrint('Selected Manager ID: $selectedManager');
  //   } else {
  //     selectedManager = null;
  //   }

  //   validateManager();
  //   update(['manager']);
  // }

  // bool validateManager() {
  //   if (selectedManager == null) {
  //     managerError = 'Please select a manager';
  //     update(['managerError']);
  //     return false;
  //   }
  //   managerError = '';
  //   update(['managerError']);
  //   return true;
  // }
}
