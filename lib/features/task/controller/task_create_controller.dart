import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/features/dashboard/controller/calendar_controller.dart';
import 'package:office_book_app/features/task/model/task_details_model.dart';
import 'package:office_book_app/features/task/repo/task_repo.dart';
import 'package:office_book_app/utils/networks/toast_services/toast_services.dart';

class TaskCreateController extends GetxController {
  final formKey = GlobalKey<FormState>();

  String taskTypeKey = "taskType";
  String statusKey = 'statusState';
  String projectStateKey = "projectState";
  String milestoneSprintKey = "milestoneSprint";
  String tagsStateKey = "tagsKey";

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

  String taskTypeValue = '';
  String statusValues = '';
  String projectValues = '';
  String milestoneSprintValues = '';
  String tagsValues = '';
  String? selectedMilestone;

  @override
  void onInit() {
    super.onInit();
    getTaskResponse();
  }

  void selectTaskType(String value) {
    taskTypeValue = value;
    update([taskTypeKey]);
  }

  void selectStatus(String statusValue) {
    statusValues = statusValue;
    update([statusKey]);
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

  void printFormValues() {
    if (formKey.currentState!.validate()) {
      print("Task Type: $taskTypeValue");
      print("Email Or Name: ${emailController.text}");
      print("Task Title : ${taskTitleController.text}");
      print("Task Details : ${taskDetailsController.text}");
      print("Project : $projectValues");
      print("Status : $statusValues");
      print("Milestone / Sprint: $milestoneSprintValues");
      print("Tags : $tagsValues");
      print("Due Date: ${Get.find<CalendarController>().dateController.text}");
      print("Parent Task: ${parentTaskController.text}");
      print("Observer Person Name and email : ${nameController.text}");
    } else {
      print("Form validation failed.");
    }
  }

  TaskDetailsModel? _taskDetailsModel;
  TaskDetailsModel? get taskdetailModel => _taskDetailsModel;

  final TaskRepo taskRepo = TaskRepo();

  Future<void> getTaskResponse() async {
    try {
      _taskDetailsModel = await taskRepo.getTaskData(data: {});
    } catch (e) {
      ToastServices.error("Error", "$e");
    }
  }
}
