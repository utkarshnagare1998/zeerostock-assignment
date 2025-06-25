// document_controller.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:file_picker/file_picker.dart';
import 'package:office_book_app/utils/mic/office_book_webluncher.dart';
import 'package:path/path.dart' as path;
import 'package:mime/mime.dart';

import '../../../../utils/constants/local_storage_key_strings.dart';
import '../../../../utils/networks/toast_services/toast_services.dart';
import '../../../../utils/widgets/loader/show_loading_dialog.dart';
import '../../../../utils/logger_service.dart';
import '../../../../utils/networks/end_point.dart';
import '../model/document_model.dart';
import '../repo/document_repo.dart';
import '../widget/upload_dailog_comfirmation_widget.dart';

class DocumentController extends GetxController {
  // GetBuilder keys
  final String documentsListKey = 'documentsListKey';
  final String buttonStatesKey = 'buttonStatesKey';

  // Loading states
  bool isLoading = false;
  final Map<String, bool> uploadingStates = <String, bool>{};

  // Data
  DocumentResponse? documentResponse;

  // Pagination
  int currentPage = 1;
  static const int itemsPerPage = 10;
  bool hasMoreData = true;

  final DocumentRepo _documentRepo = DocumentRepo();

  @override
  void onInit() {
    super.onInit();
    getAllDocuments();
  }

  /// Get all documents with pagination
  Future<void> getAllDocuments({bool isRefresh = false}) async {
    try {
      if (isRefresh) {
        currentPage = 1;
        hasMoreData = true;
      }

      _setLoading(true);

      final clientId = _getClientId();
      final response = await _documentRepo.getAllDocuments(
        clientId: clientId,
        page: currentPage,
        limit: itemsPerPage,
      );

      if (response != null) {
        _handleDocumentsResponse(response, isRefresh);
      }
    } catch (e) {
      LoggerService.error("Failed to fetch documents: $e");
      ToastServices.error('Error', 'Failed to fetch documents: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// Load more documents for pagination
  Future<void> loadMoreDocuments() async {
    if (!hasMoreData || isLoading) return;

    currentPage++;
    await getAllDocuments();
  }

  /// Refresh documents list
  Future<void> refreshData() async {
    await getAllDocuments(isRefresh: true);
  }

  /// Pick and upload file with validation
  Future<void> pickAndUploadFile(DocumentRequirement requirement) async {
    final requirementId = requirement.roleDocumentRequirementId ?? '';

    try {
      _setUploadingState(requirementId, true);

      final allowedExtensions = _getAllowedExtensions(requirement);
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: allowedExtensions,
      );

      if (result?.files.single.path == null) return;

      final file = File(result!.files.single.path!);

      if (!_validateFile(file, requirement.documentTypes)) return;

      final shouldUpload = await UploadConfirmationDialog.show(
        context: LocalStorageKeyStrings.appNavKey.currentContext!,
        fileName: result.files.single.name,
        documentType: requirement.documentTypes?.name ?? 'Unknown',
      );

      if (shouldUpload) {
        await _uploadFile(file, requirement);
      }
    } catch (e) {
      LoggerService.error("Failed to pick file: $e");
      ToastServices.error('Error', 'Failed to pick file: $e');
    } finally {
      _setUploadingState(requirementId, false);
    }
  }

  /// Main upload process
  Future<void> _uploadFile(File file, DocumentRequirement requirement) async {
    try {
      showLoadingDialog();

      final fileName = path.basename(file.path);
      final mimeType = lookupMimeType(file.path) ?? 'application/octet-stream';

      LoggerService.log("Starting upload: $fileName ($mimeType)");

      // Step 1: Get signed URL
      final signedUrlResponse = await _documentRepo.getSignedUrl(
        fileName: fileName,
        public: true,
        action: 'write',
      );

      _validateSignedUrlResponse(signedUrlResponse);

      // Step 2: Upload to S3
      final uploadSuccess = await _documentRepo.uploadFileToS3(
        signedUrl: signedUrlResponse!.signedUrl!,
        file: file,
        mimeType: mimeType,
      );

      if (!uploadSuccess) {
        throw 'Failed to upload file to storage';
      }

      // Step 3: Save metadata
      await _uploadDocumentMetadata(file, requirement, mimeType);

      // Success
      ToastServices.success('Success', 'Document uploaded successfully');
      await getAllDocuments(isRefresh: true);
    } catch (e) {
      LoggerService.error("Upload failed: $e");
      ToastServices.error('Error', e.toString());
    } finally {
      hideLoadingDialog();
      _setUploadingState(requirement.roleDocumentRequirementId ?? '', false);
    }
  }

  /// Upload document metadata to backend
  Future<void> _uploadDocumentMetadata(
      File file, DocumentRequirement requirement, String mimeType) async {
    final fileName = path.basename(file.path);
    final clientId = _getClientId();
    final s3FilePath =
        "${EndPoint.s3BucketUrl}/${Uri.encodeComponent(fileName)}";

    final success = await _documentRepo.uploadDocument(
      clientId: clientId,
      roleDocumentRequirementId: requirement.roleDocumentRequirementId ?? '',
      documentTypeId: requirement.documentTypeId ?? '',
      originalFilename: fileName,
      filePath: s3FilePath,
      mimeType: mimeType,
    );

    if (!success) {
      throw 'Failed to save document metadata';
    }
  }

  /// Delete document with confirmation
  Future<void> deleteDocument(UploadedDocument document) async {
    try {
      // final shouldDelete = await _showDeleteConfirmationDialog(document);
      // if (!shouldDelete) return;

      showLoadingDialog();

      final clientId = _getClientId();
      final success = await _documentRepo.deleteDocument(
        clientId: clientId,
        documentId: document.documentId ?? '',
      );

      if (success) {
        ToastServices.success('Success', 'Document deleted successfully');
        await getAllDocuments(isRefresh: true);
      }
    } catch (e) {
      LoggerService.error("Failed to delete document: $e");
      ToastServices.error('Error', e.toString());
    } finally {
      hideLoadingDialog();
    }
  }

  /// View document (implement as needed)
  Future<void> viewDocument(UploadedDocument document) async {
    LoggerService.log("Opening document: ${document.filePath}");
    try {
      await launchWebUrl(document.filePath.toString());
    } catch (e, stackTrace) {
      LoggerService.log("Failed to open document: $e");
      LoggerService.log(stackTrace.toString());
    }
  }

  void _setLoading(bool loading) {
    isLoading = loading;
    update([documentsListKey]);
  }

  void _setUploadingState(String requirementId, bool uploading) {
    uploadingStates[requirementId] = uploading;
    update([buttonStatesKey]);
  }

  String _getClientId() {
    return GetStorage().read(LocalStorageKeyStrings.clientId) ?? '';
  }

  void _handleDocumentsResponse(DocumentResponse response, bool isRefresh) {
    if (isRefresh || currentPage == 1) {
      documentResponse = response;
    } else {
      // Append for pagination
      documentResponse?.data?.data?.documentRequirements?.addAll(
        response.data?.data?.documentRequirements ?? [],
      );
      documentResponse?.data?.data?.pagination =
          response.data?.data?.pagination;
    }

    hasMoreData =
        currentPage < (response.data?.data?.pagination?.totalPages ?? 1);
  }

  List<String> _getAllowedExtensions(DocumentRequirement requirement) {
    return requirement.documentTypes?.allowedFormats?.map((format) {
          return format == AllowedFormat.JPG ? 'jpg' : 'pdf';
        }).toList() ??
        ['jpg', 'pdf'];
  }

  bool _validateFile(File file, DocumentTypes? documentType) {
    if (documentType == null) return false;

    // Validate file size
    final fileSizeInMB = file.lengthSync() / (1024 * 1024);
    final maxSize = documentType.maxFileSizeMb ?? 5;

    if (fileSizeInMB > maxSize) {
      ToastServices.error(
        'File Too Large',
        'File size must be less than ${maxSize}MB',
      );
      return false;
    }

    // Validate file extension
    final extension =
        path.extension(file.path).toLowerCase().replaceFirst('.', '');
    final allowedFormats = documentType.allowedFormats
            ?.map((e) => e == AllowedFormat.JPG ? 'jpg' : 'pdf')
            .toList() ??
        [];

    if (!allowedFormats.contains(extension)) {
      ToastServices.error(
        'Invalid File Format',
        'Allowed formats: ${allowedFormats.join(', ').toUpperCase()}',
      );
      return false;
    }

    return true;
  }

  void _validateSignedUrlResponse(SignedUrlResponse? response) {
    if (response == null) {
      throw 'Failed to get upload URL - response is null';
    }

    if (response.signedUrl == null || response.signedUrl!.isEmpty) {
      throw 'Failed to get upload URL - signed URL is null or empty';
    }
  }

  /// Get status color for approval status
  Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      case 'pending':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  /// Check if document is currently uploading
  bool isDocumentUploading(String? requirementId) {
    return uploadingStates[requirementId ?? ''] ?? false;
  }

  /// Check if document is uploaded
  bool isDocumentUploaded(DocumentRequirement requirement) {
    return requirement.uploadedDocument != null;
  }

  /// Get requirement status text
  String getRequirementStatusText(DocumentRequirement requirement) {
    if (!isDocumentUploaded(requirement)) return 'Not Uploaded';
    return (requirement.uploadedDocument?.approvalStatus?.name ?? 'unknown')
        .toUpperCase();
  }

  /// Get upload statistics
  /// Get upload statistics - FIXED VERSION
  Map<String, int> getUploadStatistics() {
    final requirements = documentResponse?.data?.data?.documentRequirements;
    if (requirements == null || requirements.isEmpty) {
      return {
        'total': 0,
        'uploaded': 0,
        'pending': 0,
        'approved': 0,
        'rejected': 0
      };
    }

    final total = requirements.length;
    final uploaded = requirements.where(isDocumentUploaded).length;

    // FIX: Check approval status using the enum, not string comparison
    final pending = requirements
        .where((req) =>
            isDocumentUploaded(req) &&
            req.uploadedDocument!.approvalStatus == ApprovalStatus.PENDING)
        .length;

    final approved = requirements
        .where((req) =>
            isDocumentUploaded(req) &&
            req.uploadedDocument!.approvalStatus == ApprovalStatus.APPROVED)
        .length;

    // FIX: Add rejected status handling (if you have REJECTED enum value)
    // Note: Your current model only has APPROVED and PENDING, so rejected will be 0
    final rejected = requirements
        .where((req) =>
            isDocumentUploaded(req) &&
            req.uploadedDocument!.approvalStatus?.name.toLowerCase() ==
                'rejected')
        .length;

    return {
      'total': total,
      'uploaded': uploaded,
      'pending': pending,
      'approved': approved,
      'rejected': rejected,
    };
  }

// ALTERNATIVE VERSION: If you want to handle string comparison properly
  Map<String, int> getUploadStatisticsAlternative() {
    final requirements = documentResponse?.data?.data?.documentRequirements;
    if (requirements == null || requirements.isEmpty) {
      return {
        'total': 0,
        'uploaded': 0,
        'pending': 0,
        'approved': 0,
        'rejected': 0
      };
    }

    final total = requirements.length;
    final uploaded = requirements.where(isDocumentUploaded).length;

    // Using string comparison with proper null safety
    final pending = requirements.where((req) {
      if (!isDocumentUploaded(req)) return false;
      final status = req.uploadedDocument?.approvalStatus?.name?.toLowerCase();
      return status == 'pending';
    }).length;

    final approved = requirements.where((req) {
      if (!isDocumentUploaded(req)) return false;
      final status = req.uploadedDocument?.approvalStatus?.name?.toLowerCase();
      return status == 'approved';
    }).length;

    final rejected = requirements.where((req) {
      if (!isDocumentUploaded(req)) return false;
      final status = req.uploadedDocument?.approvalStatus?.name?.toLowerCase();
      return status == 'rejected';
    }).length;

    return {
      'total': total,
      'uploaded': uploaded,
      'pending': pending,
      'approved': approved,
      'rejected': rejected,
    };
  }

  /// Get allowed formats as string
  String getAllowedFormatsText(DocumentTypes? documentType) {
    if (documentType?.allowedFormats == null) return 'Unknown';

    return documentType!.allowedFormats!.map((format) {
      return format == AllowedFormat.JPG ? 'JPG' : 'PDF';
    }).join(', ');
  }
}
