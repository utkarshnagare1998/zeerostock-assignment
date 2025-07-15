import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:file_picker/file_picker.dart';
import 'package:office_book_app/utils/mic/office_book_webluncher.dart';
import 'package:office_book_app/features/assignment/model/assignment_model.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../repo/assignment_repo.dart';
import 'package:go_router/go_router.dart';

class UploadedFile {
  final String name;
  final String type;
  final int size;
  final String url;
  final String key;

  UploadedFile({
    required this.name,
    required this.type,
    required this.size,
    required this.url,
    required this.key,
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'type': type,
    'size': size,
    'key': key, 
  };
}

class AssignmentController extends GetxController {
  final String assignmentUiChangeKey = 'assignmentUiChangeKey';
  final String assignmentDetailUiChangeKey = 'assignmentDetailUiChangeKey';

  final List<AssignmentModel> assignments = [];
  bool isLoading = true;
  int currentPage = 1;
  int pageSize = 10;
  int totalAssignments = 0;

  // Date filter properties
  DateTime? selectedStartDate;
  DateTime? selectedEndDate;
  bool hasDateFilter = false;

  final AssignmentRepo _repo = AssignmentRepo();
  AssignmentResponseModel? _assignmentResponseData;

  AssignmentModel? currentAssignment;
  final TextEditingController notesController = TextEditingController();
  final List<UploadedFile> uploadedFiles = [];
  bool isUploading = false;
  bool isSubmitting = false;
  double uploadProgress = 0.0;

  AssignmentResponseModel? get assignmentDataResponse =>
      _assignmentResponseData;
  // bool get canSubmit => notesController.text.trim().isNotEmpty && !isUploading && !isSubmitting;
  bool get canSubmit =>
      !isAlreadySubmitted &&
      notesController.text.trim().isNotEmpty &&
      !isUploading &&
      !isSubmitting;

  // Get formatted date range text for UI
  String get dateRangeText {
    if (!hasDateFilter) return '';
    if (selectedStartDate != null && selectedEndDate != null) {
      return '${_formatDate(selectedStartDate!)} - ${_formatDate(selectedEndDate!)}';
    } else if (selectedStartDate != null) {
      return 'From ${_formatDate(selectedStartDate!)}';
    } else if (selectedEndDate != null) {
      return 'Until ${_formatDate(selectedEndDate!)}';
    }
    return '';
  }

  // Helper method to format date for display
  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  @override
  void onInit() {
    super.onInit();
    getAllAssignments(page: 1);
  }

  @override
  void onClose() {
    notesController.dispose();
    super.onClose();
  }

  void initializeForAssignment(AssignmentModel assignment) {
    currentAssignment = assignment;
    notesController.clear();
    uploadedFiles.clear();
    isUploading = false;
    isSubmitting = false;
    uploadProgress = 0.0;
    update([assignmentDetailUiChangeKey]);
  }

  // Set date filter and refresh data
  void setDateFilter(DateTime? startDate, DateTime? endDate) {
    selectedStartDate = startDate;
    selectedEndDate = endDate;
    hasDateFilter = startDate != null || endDate != null;

    // Reset pagination and reload data
    currentPage = 1;
    getAllAssignments(page: 1);
    update([assignmentUiChangeKey]);
  }

  // Clear date filter
  void clearDateFilter() {
    selectedStartDate = null;
    selectedEndDate = null;
    hasDateFilter = false;

    // Reset pagination and reload data
    currentPage = 1;
    getAllAssignments(page: 1);
    update([assignmentUiChangeKey]);
  }

  Future<void> getAllAssignments({
    int page = 1,
    int? pageSize,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      isLoading = true;
      update([assignmentUiChangeKey]);

      final clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      if (clientId == null) throw Exception("Client ID not found");

      _assignmentResponseData = await _repo.getAssignmentData(
        clientId: clientId,
        page: page,
        pageSize: pageSize ?? this.pageSize,
        startDate: startDate ?? selectedStartDate,
        endDate: endDate ?? selectedEndDate,
      );

      currentPage = page;
      this.pageSize = pageSize ?? this.pageSize;

      if (_assignmentResponseData?.data?.assignments != null) {
        if (page == 1) assignments.clear();
        assignments.addAll(_assignmentResponseData!.data!.assignments!);
        totalAssignments =
            _assignmentResponseData?.data?.pagination?.totalItems ?? 0;
      }
    } catch (e) {
      ToastServices.error(
          "Error", "Something went wrong! Please try again later.");
    } finally {
      isLoading = false;
      update([assignmentUiChangeKey]);
    }
  }

  Future<void> pickAndUploadFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.any,
        allowMultiple: false,
      );

      if (result?.files.single.path != null) {
        final file = result!.files.single;

        if (file.size > 10 * 1024 * 1024) {
          ToastServices.error("Error", "File size should not exceed 10MB");
          return;
        }

        await _uploadFile(File(file.path!), file.name, file.size);
      }
    } catch (e) {
      ToastServices.error("Error", "Failed to pick file");
    }
  }

  Future<void> _uploadFile(File file, String fileName, int fileSize) async {
    try {
      isUploading = true;
      uploadProgress = 0.0;
      update([assignmentDetailUiChangeKey]);

      final clientId = GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      if (clientId == null || currentAssignment == null) {
        throw Exception("Client ID or Assignment not found");
      }

      // For now, using assignment ID as submission ID
      final submissionId = currentAssignment!.assignmentId!;

      final uploadResponse = await _repo.uploadFile(
        clientId: clientId,
        submissionId: submissionId,
        file: file,
        onProgress: (progress) {
          uploadProgress = progress;
          update([assignmentDetailUiChangeKey]);
        },
      );

      if (uploadResponse == null) throw Exception("Upload failed");

      final extension = fileName.split('.').last.toLowerCase();
      final typeMap = {
        'jpg': 'image/jpeg', 'jpeg': 'image/jpeg', 'png': 'image/png',
        'pdf': 'application/pdf', 'doc': 'application/msword',
        'docx': 'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
        'mp4': 'video/mp4', 'txt': 'text/plain',
      };

      uploadedFiles.add(UploadedFile(
        name: uploadResponse.filename ?? fileName,
        type: uploadResponse.mimetype ?? typeMap[extension] ?? 'application/octet-stream',
        size: fileSize,
        url: uploadResponse.url ?? '',
        key: uploadResponse.key ?? '',
      ));

      ToastServices.success("Success", "File uploaded successfully");
    } catch (e) {
      ToastServices.error("Upload Error", "Failed to upload file: ${e.toString()}");
    } finally {
      isUploading = false;
      uploadProgress = 0.0;
      update([assignmentDetailUiChangeKey]);
    }
  }

//   Future viewAssignement(UploadedDocument document) async {
//   LoggerService.log("Opening document: ${document.filePath}");
//   try {
//     final presignedUrl = await _documentRepo.getPresignedUrl(documentKey: document.filePath.toString());

//     if (presignedUrl != null && presignedUrl is String && presignedUrl.isNotEmpty) {
//       LoggerService.log("Presigned URL to launch: $presignedUrl");
//       await launchWebUrl(presignedUrl);
//     } else {
//       LoggerService.log("Invalid or empty presigned URL");
//     }
//   } catch (e, stackTrace) {
//     LoggerService.log("Failed to open document: $e");
//     LoggerService.log(stackTrace.toString());
//   }
// }

  void removeUploadedFile(UploadedFile file) {
    uploadedFiles.remove(file);
    update([assignmentDetailUiChangeKey]);
  }

  bool get isAlreadySubmitted {
    final submissions = currentAssignment?.assignmentSubmissions;
    return submissions != null &&
        submissions.isNotEmpty &&
        submissions.first.status == 'S';
  }

  Future<void> submitAssignment() async {
    if (!canSubmit || currentAssignment == null) return;

    try {
      isSubmitting = true;
      update([assignmentDetailUiChangeKey]);

      final clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      final userId =
          GetStorage().read(LocalStorageKeyStrings.loggedInUserId.toString());

      if (clientId == null || userId == null) {
        throw Exception("Client ID or User ID not found");
      }

      final submissionData = {
        'assignment_id': currentAssignment!.assignmentId,
        'user_id': userId,
        'notes': notesController.text.trim(),
        'submitted_files': uploadedFiles.map((file) => file.toJson()).toList(),
      };

      final success = await _repo.submitAssignment(clientId, submissionData);

      if (success) {
        ToastServices.success("Success", "Assignment submitted successfully");
        LocalStorageKeyStrings.appNavKey.currentContext?.pop();
        getAllAssignments(page: 1);
      } else {
        throw Exception("Submission failed");
      }
    } catch (e) {
      ToastServices.error("Error", "Failed to submit assignment: ${e.toString()}");
    } finally {
      isSubmitting = false;
      update([assignmentDetailUiChangeKey]);
    }
  }

  Future<void> openLink(String? url) async {
    if (url?.isNotEmpty == true) {
      try {
        launchWebUrl(url.toString());
      } catch (e) {
        ToastServices.error("Error", "Cannot open link");
      }
    }
  }

  Color getStatusColor(String? status) {
    switch (status?.toUpperCase()) {
      case 'A':
        return Colors.green;
      case 'P':
        return Colors.orange;
      case 'C':
        return Colors.blue;
      case 'I':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String getStatusText(String? status) {
    switch (status?.toUpperCase()) {
      case 'A':
        return 'Active';
      case 'P':
        return 'Pending';
      case 'C':
        return 'Completed';
      case 'I':
        return 'Inactive';
      default:
        return 'Unknown';
    }
  }
}
