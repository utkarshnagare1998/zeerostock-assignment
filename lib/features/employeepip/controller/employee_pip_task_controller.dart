import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../model/employee_pip_model.dart';
import '../model/employee_pip_task_model.dart' as task_model;
import '../repo/employee_pip_repo.dart';

class PipTaskController extends GetxController {
  final String assetWidgetKey = "assetWidgetKey";
  final EmployeePipRepo _pipRepo = EmployeePipRepo();
  final Pip pip;

  PipTaskController({required this.pip});

  bool isLoading = false;
  Pip? pipDetail;
  Task? task;
  task_model.Data? pipTaskDetail;

  bool _isTaskTitleExpanded = false;
  String? _expandedTaskKey;

  final Map<String, bool> _submittingByTaskKey = {};
  final Map<String, String> _submittedFeedbackByTaskKey = {};
  final Map<String, TextEditingController> _taskControllers = {};


  String _normalizeStatus(String? value) {
    final status = (value ?? '').trim().toLowerCase();
    if (status == 'done') return 'completed';
    if (status == 'todo') return 'pending';
    return status.replaceAll('_', ' ');
  }


  List<Task> get tasks {
    final detailedTasks = pipDetail?.tasks ?? [];
    return detailedTasks.isNotEmpty ? detailedTasks : pip.tasks;
  }

  int get totalTasks => tasks.length;

  int get completedTasks {
    int count = 0;
    for (final task in tasks) {
      final status = displayStatusForTask(task).trim().toLowerCase();
      if (status.contains('complete') || status == 'done') count++;
    }
    return count;
  }

  
  TextEditingController responseControllerForTask(Task task) {
    _ensureControllerForTask(task);
    return _taskControllers[_taskKey(task)]!;
  }


  String taskStatusText(Task task) {
    final mappedTask = _taskModelByTask(task);
    if (mappedTask != null) {
      final statusText = mappedTask.taskStatus.statusCategory.isNotEmpty
          ? mappedTask.taskStatus.statusCategory
          : mappedTask.taskStatus.name;
      if (statusText.trim().isNotEmpty) {
        return _normalizeStatus(statusText.trim());
      }
    }

    final rawStatus = task.taskStatus ?? task.feedbackStatus;
    if (rawStatus is Map) {
      final statusText = rawStatus['status_category'] ?? rawStatus['name'];
      if (statusText != null && statusText.toString().trim().isNotEmpty) {
        return _normalizeStatus(statusText.toString().trim());
      }
    }

    return _normalizeStatus(rawStatus?.toString() ?? 'pending');
  }

  String displayStatusForTask(Task task) {
    if (_submittedFeedbackByTaskKey.containsKey(_taskKey(task))) {
      return 'COMPLETED';
    }
    return taskStatusText(task).toUpperCase();
  }

  Color statusColorForTask(Task task) {
    final status = displayStatusForTask(task).toLowerCase();
    if (status == 'completed') return AppColors.parentBgColor;
    if (status.contains('progress') || status == 'pending') {
      return AppColors.orangeColor;
    }
    return AppColors.textGreyColor;
  }

  bool isResponseEnabledForTask(Task task) {
    final taskStatus = taskStatusText(task);
    final pipStatus = _normalizeStatus(pip.status);
    final pipDetailStatus = _normalizeStatus(pipDetail?.status);
    return taskStatus.contains('progress') ||
        pipStatus.contains('progress') ||
        pipDetailStatus.contains('progress');
  }


  bool isTaskTitleExpanded(Task task) =>
      _isTaskTitleExpanded && _expandedTaskKey == _taskKey(task);

  void toggleTaskTitle(Task task) {
    final taskKey = _taskKey(task);
    final isSameTask = _expandedTaskKey == taskKey;
    _isTaskTitleExpanded = isSameTask ? !_isTaskTitleExpanded : true;
    _expandedTaskKey = _isTaskTitleExpanded ? taskKey : null;
    update([assetWidgetKey]);
  }


  String feedbackForTask(Task task) {
  final taskKey = _taskKey(task);

  final submitted = _submittedFeedbackByTaskKey[task.id] ??
      _submittedFeedbackByTaskKey[taskKey];
  if (submitted != null && submitted.trim().isNotEmpty) {
    return submitted.trim();
  }

  final mappedTask = _taskModelByTask(task);
  if (mappedTask != null && mappedTask.feedback!.isNotEmpty) {
    final validFeedbacks = mappedTask.feedback!
        .where((f) => f.comment.trim().isNotEmpty)
        .toList();
    if (validFeedbacks.isNotEmpty) {
      return validFeedbacks.last.comment.trim();
    }
  }

  return _readResponseDraft(task).trim();
}

  bool shouldShowResponseInput(Task task) {
    final taskKey = _taskKey(task);
    final status = displayStatusForTask(task).toLowerCase();
    if (status.contains('complete')) return false;
    if (_submittedFeedbackByTaskKey.containsKey(task.id) ||
        _submittedFeedbackByTaskKey.containsKey(taskKey)) {
      return false;
    }
    return feedbackForTask(task).isEmpty;
  }

  bool isSubmittingTask(Task task) =>
      _submittingByTaskKey[_taskKey(task)] == true;

  void onTaskResponseChanged(Task task, String value) {
   
    _writeResponseDraft(task, value);
  }



void _ensureControllerForTask(Task task) {
  final key = _taskKey(task);
  if (_taskControllers.containsKey(key)) return;

  final submitted = _submittedFeedbackByTaskKey[task.id] ??
      _submittedFeedbackByTaskKey[key] ??
      '';

  final serverText = () {
    final mappedTask = _taskModelByTask(task);
    if (mappedTask != null && mappedTask.feedback!.isNotEmpty) {
      final validFeedbacks = mappedTask.feedback!
          .where((f) => f.comment.trim().isNotEmpty)
          .toList();
      if (validFeedbacks.isNotEmpty) {
        return validFeedbacks.last.comment.trim();
      }
    }
    return '';
  }();

  final draftText = _readResponseDraft(task).trim();

  final seedText = submitted.isNotEmpty
      ? submitted
      : serverText.isNotEmpty
          ? serverText
          : draftText;

  _taskControllers[key] = TextEditingController(text: seedText);
}

  Future<void> submitTaskResponse(Task task) async {
    final taskKey = _taskKey(task);
    if (!isResponseEnabledForTask(task) ||
        _submittingByTaskKey[taskKey] == true) return;

    final responseText = (_taskControllers[taskKey]?.text ?? '').trim();
    if (responseText.isEmpty) {
      ToastServices.error('Error', 'Please enter feedback');
      return;
    }

    final String? clientId =
        GetStorage().read(LocalStorageKeyStrings.clientId);
    if (clientId == null || clientId.isEmpty || task.id.isEmpty) {
      ToastServices.error('Error', 'Unable to submit response');
      return;
    }

    _submittingByTaskKey[taskKey] = true;
    update([assetWidgetKey]);

    final isFeedbackSubmitted = await _pipRepo.submitTaskFeedback(
      clientId: clientId,
      taskId: task.id,
      feedback: responseText,
      date: DateFormat('yyyy-MM-dd').format(DateTime.now()),
    );

    _submittingByTaskKey.remove(taskKey);
    if (!isFeedbackSubmitted) {
      ToastServices.error('Error', 'Failed to submit feedback');
      update([assetWidgetKey]);
      return;
    }

    if (task.id.isNotEmpty) _submittedFeedbackByTaskKey[task.id] = responseText;
    _submittedFeedbackByTaskKey[taskKey] = responseText;
    _writeResponseDraft(task, responseText);

    final controller = _taskControllers[taskKey];
    if (controller != null && controller.text.trim() != responseText) {
      controller.text = responseText;
      controller.selection =
          TextSelection.collapsed(offset: controller.text.length);
    }

    await _refreshTaskDetailsSilently();
    update([assetWidgetKey]);
  }


  String taskDaysText(Task task) {
    if (task.startDate == null || task.dueDate == null) return '--';
    final totalDays = task.dueDate!.difference(task.startDate!).inDays.abs();
    return '$totalDays days';
  }



void _patchControllersFromServer() {
  for (final task in tasks) {
    final taskKey = _taskKey(task);

    String feedbackText = '';

    feedbackText = _submittedFeedbackByTaskKey[task.id] ??
        _submittedFeedbackByTaskKey[taskKey] ??
        '';

    if (feedbackText.isEmpty) {
      try {
        final mappedTask = _taskModelByTask(task);
        if (mappedTask != null && mappedTask.feedback!.isNotEmpty) {
          final validComments = mappedTask.feedback!
              .where((f) => f.comment.trim().isNotEmpty)
              .toList();
          if (validComments.isNotEmpty) {
            feedbackText = validComments.last.comment.trim();
          }
        }
      } catch (_) {}
    }

    if (feedbackText.isEmpty) {
      feedbackText = _readResponseDraft(task).trim();
    }

    if (feedbackText.isEmpty) continue;

    final controller = _taskControllers[taskKey];
    if (controller != null && controller.text.trim() != feedbackText) {
      controller.text = feedbackText;
      controller.selection =
          TextSelection.collapsed(offset: controller.text.length);
    }

    _writeResponseDraft(task, feedbackText);
  }
}
  Future<void> fetchTaskDetails() async {
  isLoading = true;
  update([assetWidgetKey]);

  final String? clientId = _getClientId();
  if (clientId == null || clientId.isEmpty || pip.id.isEmpty) {
    isLoading = false;
    update([assetWidgetKey]);
    return;
  }

  final response = await _fetchPipTaskDetails(clientId);
  if (response != null) {
    pipDetail = response;
    pipTaskDetail = _mapToTaskModelData(response);

    _syncTaskFeedback();

    for (final task in tasks) {
      _ensureControllerForTask(task);
    }

    _patchControllersFromServer();
  }

  isLoading = false;
  update([assetWidgetKey]);
}
 Future<void> _refreshTaskDetailsSilently() async {
  final String? clientId = _getClientId();
  if (clientId == null || clientId.isEmpty || pip.id.isEmpty) return;

  final response = await _fetchPipTaskDetails(clientId);
  if (response != null) {
    pipDetail = response;
    pipTaskDetail = _mapToTaskModelData(response);
    _syncTaskFeedback();
    for (final task in tasks) {
      _ensureControllerForTask(task);
    }
    _patchControllersFromServer(); 
  }
}

  String? _getClientId() =>
      GetStorage().read(LocalStorageKeyStrings.clientId);

  Future _fetchPipTaskDetails(String clientId) =>
      _pipRepo.getPipById(clientId: clientId, pipId: pip.id);


 void _syncTaskFeedback() {
  for (final task in tasks) {
    final taskKey = _taskKey(task);

    String serverText = '';
    final mappedTask = _taskModelByTask(task);
    if (mappedTask != null && mappedTask.feedback!.isNotEmpty) {
      final validFeedbacks = mappedTask.feedback!
          .where((f) => f.comment.trim().isNotEmpty)
          .toList();
      if (validFeedbacks.isNotEmpty) {
        serverText = validFeedbacks.last.comment.trim();
      }
    }

    final draftText = _readResponseDraft(task).trim();
    final feedbackText = serverText.isNotEmpty ? serverText : draftText;
    if (feedbackText.isEmpty) continue; 

    if (task.id.isNotEmpty) {
      _submittedFeedbackByTaskKey[task.id] = feedbackText;
    }
    _submittedFeedbackByTaskKey[taskKey] = feedbackText;

    final existingController = _taskControllers[taskKey];
    if (existingController != null &&
        existingController.text.trim() != feedbackText) {
      existingController.text = feedbackText;
      existingController.selection =
          TextSelection.collapsed(offset: existingController.text.length);
    }

    if (serverText.isNotEmpty && serverText != draftText) {
      _writeResponseDraft(task, serverText);
    }
  }
}


  String _taskKey(Task task) {
    if (task.id.isNotEmpty) return task.id;
    if (task.title.isNotEmpty) return task.title;
    return '${task.taskDetails}_'
        '${task.startDate?.millisecondsSinceEpoch ?? 0}_'
        '${task.dueDate?.millisecondsSinceEpoch ?? 0}';
  }

  String _responseDraftKey(Task task) =>
      'pip_task_draft_${pip.id}_${_taskKey(task)}';

  String _readResponseDraft(Task task) =>
      GetStorage().read(_responseDraftKey(task))?.toString() ?? '';

  void _writeResponseDraft(Task task, String text) =>
      GetStorage().write(_responseDraftKey(task), text);


  task_model.Task? _taskModelByTask(Task task) {
    final taskList = pipTaskDetail?.tasks;
    if (taskList == null || taskList.isEmpty) return null;

    if (task.id.isNotEmpty) {
      for (final t in taskList) {
        if (t.id == task.id) return t;
      }
    }
    for (final t in taskList) {
      if (t.title == task.title) return t;
    }
    return null;
  }

  task_model.Data _mapToTaskModelData(Pip source) {
    return task_model.Data(
      id: source.id,
      clientId: source.clientId,
      userId: source.userId,
      reason: source.reason,
      attachments: source.attachments
          .map((a) => Attachment(
                key: a.key,
                presignedUrl: a.presignedUrl,
              ))
          .toList(),
      improvementPlan: source.improvementPlan,
      startDate: source.startDate ?? DateTime.now(),
      endDate: source.endDate ?? DateTime.now(),
      pipDurationDays: source.pipDurationDays ?? 0,
      status: source.status,
      isDeleted: source.isDeleted,
      isActive: source.isActive,
      createdBy: source.createdBy,
      updatedBy: source.updatedBy,
      createdAt: source.createdAt ?? DateTime.now(),
      updatedAt: source.updatedAt ?? DateTime.now(),
      tasks: source.tasks.map(_mapToTaskModelTask).toList(),
    );
  }

  task_model.Task _mapToTaskModelTask(Task task) {
    return task_model.Task(
      id: task.id,
      title: task.title,
      taskstatusId: task.taskstatusId?.toString() ?? '',
      tasktypeId: task.tasktypeId,
      taskDetails: task.taskDetails,
      startDate: task.startDate ?? DateTime.now(),
      dueDate: task.dueDate ?? DateTime.now(),
      validatorId: task.validatorId,
      feedback: _mapToFeedbackList(task.feedback),
      taskType: task_model.TaskType(
        id: task.taskType?.id ?? '',
        name: task.taskType?.name ?? '',
      ),
      taskStatus: task_model.TaskStatus(
        id: _taskStatusValue(task.taskStatus, 'id'),
        name: _taskStatusValue(task.taskStatus, 'name'),
        statusCategory: _taskStatusValue(task.taskStatus, 'status_category'),
        colorCode: _taskStatusValue(task.taskStatus, 'color_code'),
      ),
    );
  }
List<task_model.Feedback> _mapToFeedbackList(dynamic rawFeedback) {
  if (rawFeedback is List && rawFeedback.isNotEmpty) {
    return rawFeedback
        .where((entry) => entry != null) 
        .map((entry) {
          if (entry is Map<String, dynamic>) {
            final comment = (entry['comment'] ?? entry['feedback'] ?? '').toString().trim();
            if (comment.isEmpty) return null; 
            return task_model.Feedback(
              userId: entry['user_id']?.toString() ?? '',
              comment: comment,
              createdAt:
                  DateTime.tryParse(entry['created_at']?.toString() ?? '') ??
                      DateTime.now(),
            );
          }
          final comment = entry.toString().trim();
          if (comment.isEmpty) return null;
          return task_model.Feedback(
            userId: '',
            comment: comment,
            createdAt: DateTime.now(),
          );
        })
        .whereType<task_model.Feedback>() 
        .toList();
  }

  if (rawFeedback is String && rawFeedback.trim().isNotEmpty) {
    return [
      task_model.Feedback(
        userId: '',
        comment: rawFeedback.trim(),
        createdAt: DateTime.now(),
      )
    ];
  }

  return []; 
}

  String _taskStatusValue(dynamic rawStatus, String key) {
    if (rawStatus is Map) {
      return rawStatus[key]?.toString() ?? '';
    }
    if (key == 'name' || key == 'status_category') {
      return rawStatus?.toString() ?? '';
    }
    return '';
  }


  @override
  void onClose() {
    for (final c in _taskControllers.values) {
      c.dispose();
    }
    _taskControllers.clear();
    super.onClose();
  }
}
