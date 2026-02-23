import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../../utils/constants/local_storage_key_strings.dart';
import '../model/employee_pip_model.dart';
import '../repo/employee_pip_repo.dart';

class PipTaskController extends GetxController {
  final String assetWidgetKey = "assetWidgetKey";
  final EmployeePipRepo _repo = EmployeePipRepo();
  final Pip pip;

  PipTaskController({required this.pip});

  bool isLoading = false;
  Pip? pipDetail;

  TextEditingController responseControllers = TextEditingController();

  List<Task> get tasks {
    final detailedTasks = pipDetail?.tasks ?? [];
    if (detailedTasks.isNotEmpty) {
      return detailedTasks;
    }
    return pip.tasks;
  }

  String taskStatusText(Task task) {
    final dynamic rawStatus = task.taskStatus ?? task.feedbackStatus;
    if (rawStatus is Map) {
      final name = rawStatus['name']?.toString();
      if (name != null && name.isNotEmpty) {
        return name;
      }
    }
    final text = rawStatus?.toString() ?? "pending";
    return text.replaceAll('_', ' ');
  }

  String taskDaysText(Task task) {
    if (task.startDate != null && task.dueDate != null) {
      final days = task.dueDate!.difference(task.startDate!).inDays.abs();
      return "$days days";
    }
    return "--";
  }

  String _taskKey(Task task) {
    if (task.id.isNotEmpty) return task.id;
    if (task.title.isNotEmpty) return task.title;
    return task.hashCode.toString();
  }

  Future<void> fetchTaskDetails() async {
    isLoading = true;
    update([assetWidgetKey]);

    final String? clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
    if (clientId == null || clientId.isEmpty || pip.id.isEmpty) {
      isLoading = false;
      update([assetWidgetKey]);
      return;
    }

    final response = await _repo.getPipById(clientId: clientId, pipId: pip.id);
    if (response != null) {
      pipDetail = response as Pip?;
    }

    isLoading = false;
    update([assetWidgetKey]);
  }

  @override
  void onClose() {
    responseControllers.dispose();
    super.onClose();
  }
}
