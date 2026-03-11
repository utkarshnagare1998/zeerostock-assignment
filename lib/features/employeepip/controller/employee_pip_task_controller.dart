import 'dart:io';

import 'package:dio/dio.dart' as dio;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http_parser/http_parser.dart' as http_parser;
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/date_conversion.dart';
import '../../../utils/dependency_locator.dart';
import '../../../utils/networks/app_interceptor.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../../utils/mic/office_book_webluncher.dart';
import '../../leave/repo/leave_repo.dart';
import '../model/employee_pip_model.dart';
import '../model/employee_pip_task_model.dart' as task_model;
import '../repo/employee_pip_repo.dart';

class PipTaskController extends GetxController {
  static const String assetWidgetKey    = 'assetWidgetKey';
  static const String uploadDialogKey   = 'uploadDialog';
  static const String feedbackDialogKey = 'pipFeedbackDialog';

  static const List<String> _allowedExtensions = ['jpg', 'jpeg', 'png', 'svg', 'gif', 'pdf'];
  static const Map<String, String> _mimeTypeMap = {
    'jpg': 'image/jpeg',
    'jpeg': 'image/jpeg',
    'png': 'image/png',
    'svg': 'image/svg+xml',
    'gif': 'image/gif',
    'pdf': 'application/pdf',
  };

  final EmployeePipRepo _pipRepo = EmployeePipRepo();
  final Pip pip;

  PipTaskController({required this.pip});

  bool isLoading            = false;
  Pip? pipDetail;
  task_model.Data? pipTaskDetail;

  bool _isTaskTitleExpanded       = false;
  bool _isTaskDescriptionExpanded = false;
  String? _expandedTaskKey;

  final Map<String, List<String>>          _attachmentKeysByTaskKey       = {};
  final Map<String, List<String>>          _attachmentProofLinksByTaskKey = {};
  final Map<String, bool>                  _isSubmittingByTaskKey         = {};
  final Map<String, String>                _submittedFeedbackByTaskKey    = {};
  final Map<String, TextEditingController> _responseControllerByTaskKey   = {};

  Task?          _activeFeedbackDialogTask;
  PlatformFile?  selectedFile;
  int            selectedFilesCount = 0;

  bool   isAttachmentUploaded  = false;
  bool   isUploadingAttachment = false;
  String feedbackText          = '';

  bool get canSubmitFeedback =>
      feedbackText.trim().isNotEmpty && isAttachmentUploaded && !isUploadingAttachment;


  String _normalizeStatus(String? rawValue) {
    final s = (rawValue ?? '').trim().toLowerCase();
    if (s == 'done') return 'completed';
    if (s == 'todo') return 'pending';
    return s.replaceAll('_', ' ');
  }

  List<Task> get tasks {
    final detail = pipDetail?.tasks ?? [];
    return detail.isNotEmpty ? detail : pip.tasks;
  }

  int get totalTasks => tasks.length;

  int get completedTasksCount => tasks.where((t) {
        final s = displayStatusForTask(t).trim().toLowerCase();
        return s.contains('complete') || s == 'done';
      }).length;

  String taskStatusText(Task task) {
    final mapped = _taskModelByTask(task);
    if (mapped != null) {
      final s = mapped.taskStatus.statusCategory.isNotEmpty
          ? mapped.taskStatus.statusCategory
          : mapped.taskStatus.name;
      if (s.trim().isNotEmpty) return _normalizeStatus(s.trim());
    }

    final raw = task.taskStatus ?? task.feedbackStatus;
    if (raw is Map) {
      final s = raw['status_category'] ?? raw['name'];
      if (s != null && s.toString().trim().isNotEmpty) {
        return _normalizeStatus(s.toString().trim());
      }
    }

    return _normalizeStatus(raw?.toString() ?? 'pending');
  }

  String displayStatusForTask(Task task) {
    if (_submittedFeedbackByTaskKey.containsKey(_taskKey(task))) return 'COMPLETED';
    return taskStatusText(task).toUpperCase();
  }

  Color statusColorForTask(Task task) {
    final s = displayStatusForTask(task).toLowerCase();
    if (s == 'completed') return AppColors.parentBgColor;
    if (s.contains('progress') || s == 'pending') return AppColors.orangeColor;
    return AppColors.textGreyColor;
  }

  bool isResponseEnabledForTask(Task task) =>
      taskStatusText(task).contains('progress') ||
      _normalizeStatus(pip.status).contains('progress') ||
      _normalizeStatus(pipDetail?.status).contains('progress');


  bool isTaskTitleExpanded(Task task) =>
      _isTaskTitleExpanded && _expandedTaskKey == _taskKey(task);

  void toggleTaskTitle(Task task) {
    final key    = _taskKey(task);
    final isSame = _expandedTaskKey == key;
    _isTaskTitleExpanded = isSame ? !_isTaskTitleExpanded : true;
    _expandedTaskKey     = _isTaskTitleExpanded ? key : null;
    update([assetWidgetKey]);
  }

  bool isTaskDescriptionExpanded(Task task) => _isTaskDescriptionExpanded;

  void toggleTaskDescription(Task task) {
    _isTaskDescriptionExpanded = !_isTaskDescriptionExpanded;
    update([assetWidgetKey]);
  }


  String feedbackForTask(Task task) {
    final key       = _taskKey(task);
    final submitted = _submittedFeedbackByTaskKey[task.id] ?? _submittedFeedbackByTaskKey[key];
    if (submitted != null && submitted.trim().isNotEmpty) return submitted.trim();

    final mapped = _taskModelByTask(task);
    if (mapped != null && mapped.feedback!.isNotEmpty) {
      final valid = mapped.feedback!.where((f) => f.comment.trim().isNotEmpty).toList();
      if (valid.isNotEmpty) return valid.last.comment.trim();
    }

    return '';
  }

  TextEditingController responseControllerForTask(Task task) {
    final taskKey = _taskKey(task);
    _ensureControllerForTask(task);
    return _responseControllerByTaskKey.putIfAbsent(
      taskKey,
      () => TextEditingController(text: _resolveLatestFeedback(task)),
    );
  }

  bool shouldShowResponseInput(Task task) {
    final key = _taskKey(task);
    if (displayStatusForTask(task).toLowerCase().contains('complete')) return false;
    if (_submittedFeedbackByTaskKey.containsKey(task.id) ||
        _submittedFeedbackByTaskKey.containsKey(key)) return false;
    return feedbackForTask(task).isEmpty;
  }

  bool isSubmittingTask(Task task)              => _isSubmittingByTaskKey[_taskKey(task)] == true;
  bool isTaskCompletedByStatusText(String text) => text.trim().toLowerCase().contains('complete');

  bool hasSubmittedFeedbackForTask(Task task, {String currentFeedbackText = ''}) =>
      currentFeedbackText.trim().isNotEmpty || feedbackForTask(task).trim().isNotEmpty;

  bool isSubmitEnabledForTask({
    required Task task,
    required String statusText,
    required bool isSubmitting,
    required String currentFeedbackText,
  }) =>
      !isSubmitting &&
      !isTaskCompletedByStatusText(statusText) &&
      !hasSubmittedFeedbackForTask(task, currentFeedbackText: currentFeedbackText);

  bool shouldShowButtonRowForTask({
    required Task task,
    required bool showResponseInput,
    required String currentFeedbackText,
    required TextEditingController? responseController,
    required String statusText,
  }) =>
      showResponseInput ||
      hasSubmittedFeedbackForTask(task, currentFeedbackText: currentFeedbackText) ||
      (responseController?.text.trim().isNotEmpty ?? false) ||
      isTaskCompletedByStatusText(statusText);

  String taskDaysText(Task task) {
    if (task.startDate == null || task.dueDate == null) return '--';
    return '${task.dueDate!.difference(task.startDate!).inDays.abs()} days';
  }

  String dueDateTextForTask(Task task) {
    if (task.dueDate == null) return '-';
    final d = task.dueDate!;
    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
  }

  void onTaskResponseChanged(Task task, String value) {
  }


  void _ensureControllerForTask(Task task) {
    final key = _taskKey(task);
    if (_responseControllerByTaskKey.containsKey(key)) return;
    final seedText = _resolveLatestFeedback(task);
    _responseControllerByTaskKey[key] = TextEditingController(text: seedText);
  }

  void _patchControllersFromServer() {
    for (final task in tasks) {
      final latest = _resolveLatestFeedback(task);
      if (latest.isEmpty) continue;
      final key        = _taskKey(task);
      final controller = _responseControllerByTaskKey[key];
      if (controller != null && controller.text.trim() != latest) {
        controller.text      = latest;
        controller.selection = TextSelection.collapsed(offset: latest.length);
      }
    }
  }

  String _resolveLatestFeedback(Task task) {
    final key     = _taskKey(task);
    final fromMap = _submittedFeedbackByTaskKey[task.id] ?? _submittedFeedbackByTaskKey[key] ?? '';
    if (fromMap.isNotEmpty) return fromMap;

    try {
      final mapped = _taskModelByTask(task);
      if (mapped != null && mapped.feedback!.isNotEmpty) {
        final valid = mapped.feedback!.where((f) => f.comment.trim().isNotEmpty).toList();
        if (valid.isNotEmpty) return valid.last.comment.trim();
      }
    } catch (_) {}

    return '';
  }


  Future<void> submitTaskResponse(Task task) async {
    final key = _taskKey(task);
    if (_isSubmittingByTaskKey[key] == true) return;

    final responseText = (_responseControllerByTaskKey[key]?.text ?? '').trim();
    if (responseText.isEmpty) return;

    final clientId = GetStorage().read(LocalStorageKeyStrings.clientId)?.toString().trim() ?? '';
    if (clientId.isEmpty || task.id.isEmpty) return;

    _isSubmittingByTaskKey[key] = true;
    update([assetWidgetKey]);

    final result = await _pipRepo.submitTaskFeedback(
      clientId: clientId,
      taskId: task.id,
      feedback: responseText,
      date: DateTimeConversion.formatBackendDateWithIST(DateTime.now().toString()),
      attachments: _attachmentKeysByTaskKey[key] ?? [],
    );

    _isSubmittingByTaskKey.remove(key);

    if (result?['success'] == false) {
      final err = (result?['message'] ?? result?['error'])?.toString().trim();
      if (err != null && err.isNotEmpty) ToastServices.error('Error', err);
      update([assetWidgetKey]);
      return;
    }

    final msg = result?['message']?.toString().trim();
    if (msg != null && msg.isNotEmpty) ToastServices.success('Success', msg);

   
    if (task.id.isNotEmpty) _submittedFeedbackByTaskKey[task.id] = responseText;
    _submittedFeedbackByTaskKey[key] = responseText;

    final controller = _responseControllerByTaskKey[key];
    if (controller != null && controller.text.trim() != responseText) {
      controller.text      = responseText;
      controller.selection = TextSelection.collapsed(offset: responseText.length);
    }

    await _refreshTaskDetailsSilently();
    update([assetWidgetKey]);
  }


  Future<void> handleAttachmentPickAndUpload(Task task) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: _allowedExtensions,
      allowMultiple: true,
      withData: kIsWeb,
    );
    if (result == null || result.files.isEmpty) return;

    final files = result.files;
    final invalid = files.firstWhere(
      (f) => !_allowedExtensions.contains(f.name.toLowerCase().split('.').last),
      orElse: () => PlatformFile(name: '', size: 0),
    );
    if (invalid.name.isNotEmpty) {
      ToastServices.error(
        'Invalid File Type',
        "Only JPG, JPEG, PNG, SVG, GIF and PDF files are allowed.\n\n'${invalid.name}' is not supported.",
      );
      return;
    }

    final clientId = GetStorage().read(LocalStorageKeyStrings.clientId)?.toString().trim() ?? '';
    if (clientId.isEmpty || pip.id.isEmpty) {
      ToastServices.error('Error', 'Unable to upload attachment');
      return;
    }

    selectedFile          = files.first;
    selectedFilesCount    = files.length;
    isUploadingAttachment = true;
    isAttachmentUploaded  = false;
    update([uploadDialogKey]);

    bool anyUploaded = false;
    for (final file in files) {
      final uploaded = kIsWeb
          ? await _uploadFileBytes(taskKey: _taskKey(task), clientId: clientId, file: file)
          : await _uploadFilePath(taskKey: _taskKey(task), clientId: clientId, file: file);
      if (uploaded) anyUploaded = true;
    }

    if (anyUploaded) {
      await _refreshTaskDetailsSilently();
    }

    isUploadingAttachment = false;
    isAttachmentUploaded  = anyUploaded;
    update([uploadDialogKey]);
  }

  Future<bool> _uploadFilePath({
    required String taskKey,
    required String clientId,
    required PlatformFile file,
  }) async {
    if (file.path == null || !await File(file.path!).exists()) {
      ToastServices.error('Error', 'Could not access the selected file');
      return false;
    }

    try {
      final res = await _pipRepo.uploadPipAttachment(
        clientId: clientId,
        pipId: pip.id,
        filePath: file.path,
      );

      if (res == null || res['success'] == false) {
        ToastServices.error('Error',
            (res?['message'] ?? res?['error'] ?? 'Attachment upload failed').toString());
        return false;
      }

      ToastServices.success('Success',
          res['message']?.toString().trim().isNotEmpty == true
              ? res['message'].toString().trim()
              : 'File uploaded successfully');
      return true;
    } catch (e) {
      ToastServices.error('Error', e.toString());
      return false;
    }
  }

  Future<bool> _uploadFileBytes({
    required String taskKey,
    required String clientId,
    required PlatformFile file,
  }) async {
    if (file.bytes == null || file.bytes!.isEmpty) {
      ToastServices.error('Error', 'Could not read file data');
      return false;
    }

    final accessToken = GetStorage().read(LocalStorageKeyStrings.accessToken)?.toString() ?? '';
    if (accessToken.isEmpty) {
      ToastServices.error('Error', 'Access token not found');
      return false;
    }

    try {
      final ext      = file.name.toLowerCase().split('.').last;
      final mimeType = _mimeTypeMap[ext] ?? 'application/octet-stream';

      final uploadDio = dio.Dio(dio.BaseOptions(
        baseUrl: 'https://${EndPoint.appBaseUrl}',
        connectTimeout: const Duration(minutes: 5),
        receiveTimeout: const Duration(minutes: 5),
        sendTimeout: const Duration(minutes: 5),
      ))..interceptors.add(getIt<AppInterceptor>());

      final res = await uploadDio.post(
        '${EndPoint.getAllEmployeePIP}$clientId/pip/${pip.id}/attachments',
        data: dio.FormData.fromMap({
          'file': dio.MultipartFile.fromBytes(
            file.bytes!,
            filename: file.name,
            contentType: http_parser.MediaType.parse(mimeType),
          ),
        }),
        options: dio.Options(
          headers: {'Authorization': 'Bearer $accessToken', 'Accept': '*/*'},
          validateStatus: (s) => s != null && s < 500,
        ),
      );

      final statusCode = res.statusCode ?? 0;
      if (statusCode < 200 || statusCode >= 300) {
        final err = res.data is Map
            ? (res.data['message'] ?? res.data['error'] ?? 'Attachment upload failed')
            : 'Attachment upload failed';
        ToastServices.error('Error', err.toString());
        return false;
      }

      if (res.data is Map && res.data['success'] == false) {
        ToastServices.error('Error',
            (res.data['message'] ?? res.data['error'] ?? 'Attachment upload failed').toString());
        return false;
      }

      final successMsg = res.data is Map
          ? (res.data['message'] ?? 'File uploaded successfully').toString()
          : 'File uploaded successfully';
      ToastServices.success('Success', successMsg);
      return true;
    } on dio.DioException catch (e) {
      final code = e.response?.statusCode;
      final data = e.response?.data;
      final err  = data is Map
          ? (data['message'] ?? data['error'] ?? 'Attachment upload failed').toString()
          : (e.message ?? 'Attachment upload failed');
      ToastServices.error('Error', code == null ? err : '[$code] $err');
      return false;
    } catch (e) {
      ToastServices.error('Error', e.toString());
      return false;
    }
  }

  Future<void> fetchTaskDetails() async {
    isLoading = true;
    update([assetWidgetKey]);

    final clientId = GetStorage().read(LocalStorageKeyStrings.clientId)?.toString().trim() ?? '';
    if (clientId.isEmpty || pip.id.isEmpty) {
      isLoading = false;
      update([assetWidgetKey]);
      return;
    }

    await _fetchAllPipOnTaskOpen(clientId);
    final response = await _fetchPipById(clientId);
    if (response != null) await _applyPipDetail(response);

    isLoading = false;
    update([assetWidgetKey]);
  }

  Future<void> _fetchAllPipOnTaskOpen(String clientId) async {
    final allPipResponse = await _pipRepo.getAllPipForTaskOpen(clientId: clientId);
    final allPips        = allPipResponse?.pip ?? [];
    if (allPips.isEmpty) return;

    final matched = allPips.cast<Pip?>().firstWhere(
      (p) => p?.id == pip.id,
      orElse: () => null,
    );
    if (matched == null) return;
    await _applyPipDetail(matched, updateWidget: false);
  }

  Future<void> _refreshTaskDetailsSilently() async {
    final clientId = GetStorage().read(LocalStorageKeyStrings.clientId)?.toString().trim() ?? '';
    if (clientId.isEmpty || pip.id.isEmpty) return;
    final response = await _fetchPipById(clientId);
    if (response != null) await _applyPipDetail(response, updateWidget: false);
  }

  Future<void> _applyPipDetail(Pip detail, {bool updateWidget = false}) async {
    pipDetail     = detail;
    pipTaskDetail = _mapToTaskModelData(detail);
    _cacheProofLinksFromTasks(detail.tasks);
    _syncTaskFeedback();
    for (final task in tasks) _ensureControllerForTask(task);
    _patchControllersFromServer();
    if (updateWidget) update([assetWidgetKey]);
  }

  Future _fetchPipById(String clientId) =>
      _pipRepo.getPipById(clientId: clientId, pipId: pip.id);

  void _syncTaskFeedback() {
    for (final task in tasks) {
      final key = _taskKey(task);

      final serverFeedback = () {
        final mapped = _taskModelByTask(task);
        if (mapped != null && mapped.feedback!.isNotEmpty) {
          final valid = mapped.feedback!.where((f) => f.comment.trim().isNotEmpty).toList();
          if (valid.isNotEmpty) return valid.last.comment.trim();
        }
        return '';
      }();

      if (serverFeedback.isEmpty) continue;

      if (task.id.isNotEmpty) _submittedFeedbackByTaskKey[task.id] = serverFeedback;
      _submittedFeedbackByTaskKey[key] = serverFeedback;

      final controller = _responseControllerByTaskKey[key];
      if (controller != null && controller.text.trim() != serverFeedback) {
        controller.text      = serverFeedback;
        controller.selection = TextSelection.collapsed(offset: serverFeedback.length);
      }
    }
  }

  void _cacheProofLinksFromTasks(List<Task> sourceTasks) {
    for (final task in sourceTasks) {
      final key      = _taskKey(task);
      final newLinks = <String>[];
      final newKeys  = <String>[];

      for (final item in task.attachments) {
        if (item is String) {
          final trimmed = item.trim();
          if (trimmed.isEmpty) continue;
          if (_isHttpUrl(trimmed)) {
            newLinks.add(trimmed);
          } else {
            newKeys.add(trimmed);
          }
          continue;
        }
        if (item is! Map) continue;
        final map        = Map<String, dynamic>.from(item);
        final directUrl  = (map['presigned_url'] ?? map['url'] ?? '').toString().trim();
        final storageKey = (map['media_url'] ?? map['key'] ?? '').toString().trim();
        if (directUrl.isNotEmpty) newLinks.add(directUrl);
        if (storageKey.isNotEmpty) newKeys.add(storageKey);
      }

      if (newLinks.isNotEmpty) {
        final merged = List<String>.from(_attachmentProofLinksByTaskKey[key] ?? []);
        for (final link in newLinks) {
          if (!merged.contains(link)) merged.add(link);
        }
        _attachmentProofLinksByTaskKey[key] = merged;
      }

      if (newKeys.isNotEmpty) {
        final merged = List<String>.from(_attachmentKeysByTaskKey[key] ?? []);
        for (final link in newKeys) {
          if (!merged.contains(link)) merged.add(link);
        }
        _attachmentKeysByTaskKey[key] = merged;
      }
    }
  }


  String _taskKey(Task task) {
    if (task.id.isNotEmpty) return task.id;
    final s = task.startDate?.millisecondsSinceEpoch ?? 0;
    final d = task.dueDate?.millisecondsSinceEpoch   ?? 0;
    return '${task.title.trim()}_${task.taskDetails.trim()}_${s}_$d';
  }


  task_model.Task? _taskModelByTask(Task task) {
    final list = pipTaskDetail?.tasks;
    if (list == null || list.isEmpty) return null;
    if (task.id.isNotEmpty) {
      for (final t in list) if (t.id == task.id) return t;
    }
    for (final t in list) if (t.title == task.title) return t;
    return null;
  }

  task_model.Data _mapToTaskModelData(Pip s) => task_model.Data(
        id: s.id, clientId: s.clientId, userId: s.userId, reason: s.reason,
        attachments: s.attachments.map((a) => Attachment(key: a.key, presignedUrl: a.presignedUrl)).toList(),
        improvementPlan: s.improvementPlan,
        startDate: s.startDate ?? DateTime.now(),
        endDate: s.endDate ?? DateTime.now(),
        pipDurationDays: s.pipDurationDays ?? 0,
        status: s.status, isDeleted: s.isDeleted, isActive: s.isActive,
        createdBy: s.createdBy, updatedBy: s.updatedBy,
        createdAt: s.createdAt ?? DateTime.now(),
        updatedAt: s.updatedAt ?? DateTime.now(),
        tasks: s.tasks.map(_mapToTaskModelTask).toList(),
      );

  task_model.Task _mapToTaskModelTask(Task task) => task_model.Task(
        id: task.id, title: task.title,
        taskstatusId: task.taskstatusId?.toString() ?? '',
        tasktypeId: task.tasktypeId,
        taskDetails: task.taskDetails,
        startDate: task.startDate ?? DateTime.now(),
        dueDate: task.dueDate ?? DateTime.now(),
        validatorId: task.validatorId,
        feedback: _mapToFeedbackList(task.feedback),
        taskType: task_model.TaskType(id: task.taskType?.id ?? '', name: task.taskType?.name ?? ''),
        taskStatus: task_model.TaskStatus(
          id: _taskStatusValue(task.taskStatus, 'id'),
          name: _taskStatusValue(task.taskStatus, 'name'),
          statusCategory: _taskStatusValue(task.taskStatus, 'status_category'),
          colorCode: _taskStatusValue(task.taskStatus, 'color_code'),
        ),
      );

  List<task_model.Feedback> _mapToFeedbackList(dynamic raw) {
    if (raw is List && raw.isNotEmpty) {
      return raw.where((e) => e != null).map((entry) {
        final comment = entry is Map<String, dynamic>
            ? (entry['comment'] ?? entry['feedback'] ?? '').toString().trim()
            : entry.toString().trim();
        if (comment.isEmpty) return null;
        return task_model.Feedback(
          userId:    entry is Map<String, dynamic> ? entry['user_id']?.toString() ?? '' : '',
          comment:   comment,
          createdAt: entry is Map<String, dynamic>
              ? DateTime.tryParse(entry['created_at']?.toString() ?? '') ?? DateTime.now()
              : DateTime.now(),
        );
      }).whereType<task_model.Feedback>().toList();
    }
    if (raw is String && raw.trim().isNotEmpty) {
      return [task_model.Feedback(userId: '', comment: raw.trim(), createdAt: DateTime.now())];
    }
    return [];
  }

  String _taskStatusValue(dynamic raw, String key) {
    if (raw is Map) return raw[key]?.toString() ?? '';
    if (key == 'name' || key == 'status_category') return raw?.toString() ?? '';
    return '';
  }

  void resetUploadFeedbackState({String initialFeedback = ''}) {
    selectedFile          = null;
    selectedFilesCount    = 0;
    isAttachmentUploaded  = false;
    isUploadingAttachment = false;
    feedbackText          = initialFeedback;
    update([uploadDialogKey]);
  }

  void closeDialogSafely() {
    final ctx = LocalStorageKeyStrings.appNavKey.currentContext;
    if (ctx != null && Navigator.of(ctx).canPop()) {
      LocalStorageKeyStrings.appNavKey.currentState?.pop();
    }
  }

  void setFeedback(String value) {
    feedbackText = value;
    update([uploadDialogKey]);
  }


  Future<void> openFeedbackDialog(Task task) async {
    _activeFeedbackDialogTask = task;
    update([feedbackDialogKey]);

    final clientId = GetStorage().read(LocalStorageKeyStrings.clientId)?.toString().trim() ?? '';
    if (clientId.isEmpty || pip.id.isEmpty) return;

    final response = await _fetchPipById(clientId);
    if (response != null) {
      await _applyPipDetail(response);
      update([feedbackDialogKey]);
    }
  }

  void closeFeedbackDialog() {
    _activeFeedbackDialogTask = null;
    update([feedbackDialogKey]);
  }

  Task _resolvedDialogTask(Task fallback) => _activeFeedbackDialogTask ?? fallback;

  String feedbackDialogTaskTitle(Task fallback) {
    final t = _resolvedDialogTask(fallback);
    return t.title.trim().isEmpty ? 'Task' : t.title.trim();
  }


  List<Map<String, dynamic>> _feedbackEntries(Task task) {
    final raw = task.feedback;
    if (raw is! List) return [];
    return raw.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
  }

  String _latestCommentByUser(Task task, String userId) {
    if (userId.trim().isEmpty) return '';
    final entries = _feedbackEntries(task)
        .where((e) => (e['user_id'] ?? e['userId'] ?? '').toString().trim() == userId.trim())
        .toList();
    if (entries.isEmpty) return '';
    return (entries.last['comment'] ?? '').toString().trim();
  }

  String employeeFeedbackForDialog(Task fallback) {
    final t   = _resolvedDialogTask(fallback);
    final submitted = _submittedFeedbackByTaskKey[_taskKey(t)]?.trim() ?? '';
    if (submitted.isNotEmpty) return submitted;
    final fromApi = _latestCommentByUser(t, pip.userId).trim();
    return fromApi.isNotEmpty ? fromApi : '--';
  }

  String validatorStatusForDialog(Task fallback) {
    final t       = _resolvedDialogTask(fallback);
    final entries = _feedbackEntries(t);
    for (int i = entries.length - 1; i >= 0; i--) {
      final e = entries[i];
      if ((e['user_id'] ?? e['userId'] ?? '').toString().trim() != t.validatorId.trim()) continue;
      final s = _statusFromApiNode(e);
      if (s.isNotEmpty) return s;
    }
    final s = _statusFromApiNode(t.feedbackStatus);
    return s.isNotEmpty ? s : '--';
  }

  String validatorFeedbackForDialog(Task fallback) {
    final t   = _resolvedDialogTask(fallback);
    final vid = t.validatorId.trim();
    if (vid.isEmpty || vid == pip.userId.trim()) return '--';
    final val = _latestCommentByUser(t, vid);
    return val.isEmpty ? '--' : val;
  }

  String managerStatusForDialog(Task fallback) {
    final t = _resolvedDialogTask(fallback);
    final has = _feedbackEntries(t).any((e) {
      final uid = (e['user_id'] ?? '').toString().trim();
      return uid.isNotEmpty && uid != pip.userId && uid != t.validatorId;
    });
    return has ? 'Submitted' : '--';
  }

  String managerFeedbackForDialog(Task fallback) {
    final t       = _resolvedDialogTask(fallback);
    final entries = _feedbackEntries(t).where((e) {
      final uid = (e['user_id'] ?? '').toString().trim();
      return uid.isNotEmpty && uid != pip.userId && uid != t.validatorId;
    }).toList();
    if (entries.isEmpty) return '--';
    final val = (entries.last['comment'] ?? '').toString().trim();
    return val.isEmpty ? '--' : val;
  }

  String _statusFromApiNode(dynamic node) {
    String pick(dynamic v) {
      final s = v?.toString().trim() ?? '';
      if (s.isEmpty) return '';
      final l = s.toLowerCase();
      if (l == 'null' || l == 'n/a' || l == '--') return '';
      return s;
    }
    if (node is Map) {
      final map    = Map<String, dynamic>.from(node);
      final direct = pick(map['status_category'] ?? map['statusCategory'] ??
          map['status'] ?? map['name'] ?? map['feedback_status'] ?? map['feedbackStatus']);
      if (direct.isNotEmpty) return direct;
      for (final v in map.values) {
        final nested = _statusFromApiNode(v);
        if (nested.isNotEmpty) return nested;
      }
    }
    return '';
  }


  bool shouldShowEmployeeProofButton(Task fallback) {
    final t   = _resolvedDialogTask(fallback);
    final key = _taskKey(t);
    if (_attachmentProofLinksByTaskKey[key]?.isNotEmpty == true) return true;
    if (_attachmentKeysByTaskKey[key]?.isNotEmpty == true) return true;
    final s = displayStatusForTask(t).toLowerCase();
    return s.contains('complete') || feedbackForTask(t).trim().isNotEmpty;
  }

  Future<void> openFeedbackProof(Task fallback) async {
    final t = _resolvedDialogTask(fallback);
    final url = await getFeedbackProofUrl(t);
    if (url == null || url.isEmpty) {
      ToastServices.error('Error', 'No attachments available');
      return;
    }
    await launchWebUrl(url);
  }

 

  Future<String?> getFeedbackProofUrl(Task fallback) async {
    final t   = _resolvedDialogTask(fallback);
    final key = _taskKey(t);

    final keys  = _attachmentKeysByTaskKey[key] ?? [];
    final links = _attachmentProofLinksByTaskKey[key] ?? [];

    String pickFirst(List<String> list) =>
        list.firstWhere((p) => p.trim().isNotEmpty, orElse: () => '').trim();

    final rawLink = pickFirst(links);
    if (rawLink.isEmpty) return null;
    if (_isHttpUrl(rawLink)) {
      return rawLink;
    }

    final signed = await LeaveRepo().getPresignedUrl(leaveDocumentUrl: rawLink);
    if (signed != null && signed.trim().isNotEmpty) return signed.trim();

    final rawKey = pickFirst(keys);
    if (rawKey.isEmpty) return null;
    if (_isHttpUrl(rawKey)) return rawKey;
    final signedKey = await LeaveRepo().getPresignedUrl(leaveDocumentUrl: rawKey);
    return (signedKey != null && signedKey.trim().isNotEmpty) ? signedKey.trim() : null;
  }

  bool _isHttpUrl(String value) {
    final uri = Uri.tryParse(value.trim());
    return uri != null && (uri.scheme == 'http' || uri.scheme == 'https');
  }

  @override
  void onClose() {
    for (final c in _responseControllerByTaskKey.values) c.dispose();
    _responseControllerByTaskKey.clear();
    super.onClose();
  }
  
}
