import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/navigation/app_routes.dart';
import 'package:go_router/go_router.dart';

import '../../bottom_nav_bar/bottom_nav_bar_controller.dart';


class TaskCreateController extends GetxController {
  final formKey = GlobalKey<FormState>();

  final BottomNavBarController bottomNavBarController=Get.find<BottomNavBarController>();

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
            bottomNavBarController.updateBottomNavIndex(3);
      LocalStorageKeyStrings.appNavKey.currentContext
          ?.go(AppRoutes.visitorScreen);

    } else {
    }
  }

}
