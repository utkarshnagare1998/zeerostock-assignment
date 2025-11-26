// document_controller.dart
// ignore_for_file: depend_on_referenced_packages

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
import '../model/document_model.dart';
import '../repo/document_repo.dart';
import '../widget/upload_dailog_comfirmation_widget.dart';
import '../widget/document_upload_details_bottom_sheet.dart';

class DocumentController extends GetxController {
  // GetBuilder keys
  final String documentsListKey = 'documentsListKey';
  final String buttonStatesKey = 'buttonStatesKey';
  final String uploadProgressKey = 'uploadProgressKey';

  // Loading states
  bool isLoading = false;
  final Map<String, bool> uploadingStates = <String, bool>{};
  final Map<String, double> uploadProgress = <String, double>{};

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

  /// Pick and upload file with validation - ENHANCED VERSION
  Future<void> pickAndUploadFile(DocumentRequirement requirement) async {
    final requirementId = requirement.roleDocumentRequirementId ?? '';

    try {
      final bool expiryRequired =
          requirement.documentTypes?.expiryRequired == true;
      final bool documentNumberRequired =
          requirement.documentTypes?.isDocumentNumberRequired == true;

      DocumentUploadDetails? uploadDetails;

      if (expiryRequired || documentNumberRequired) {
        final context = LocalStorageKeyStrings.appNavKey.currentContext;
        if (context == null) {
          ToastServices.error(
              'Error', 'Unable to open document form. Please try again.');
          return;
        }

        final existingDocument = requirement.uploadedDocument;

        uploadDetails = await DocumentUploadDetailsBottomSheet.show(
          context: context,
          requirement: requirement,
          existingDocument: existingDocument,
        );

        if (uploadDetails == null) {
          LoggerService.log('Document upload cancelled from details form');
          return;
        }

        final bool hasNewFile = uploadDetails.file != null;
        final bool reuseExistingFile = uploadDetails.shouldReuseExistingFile;

        if (!hasNewFile && !reuseExistingFile) {
          ToastServices.error(
            'Missing File',
            'Please select a document to continue.',
          );
          return;
        }

        if (hasNewFile &&
            !_validateFile(uploadDetails.file!, requirement.documentTypes)) {
          LoggerService.log("File validation failed");
          return;
        }

        _setUploadingState(requirementId, true);
        try {
          if (hasNewFile) {
            await _uploadFile(
              uploadDetails.file!,
              requirement,
              issueDate: uploadDetails.issueDate,
              expiryDate: uploadDetails.expiryDate,
              documentNumber: uploadDetails.documentNumber,
            );
          } else if (reuseExistingFile) {
            await _saveMetadataWithExistingFile(
              requirement,
              uploadDetails,
            );
          }
        } finally {
          _setUploadingState(requirementId, false);
        }
      } else {
        final allowedExtensions = _getAllowedExtensions(requirement);
        
        if (allowedExtensions.isEmpty) {
          ToastServices.error('Error', 'No allowed file formats specified');
          return;
        }

        LoggerService.log("Allowed extensions: $allowedExtensions");

        final result = await FilePicker.platform.pickFiles(
          type: FileType.custom,
          allowedExtensions: allowedExtensions,
          allowMultiple: false,
        );

        if (result?.files.single.path == null) {
          LoggerService.log("File picking cancelled by user");
          return;
        }

        final file = File(result!.files.single.path!);
        final fileName = result.files.single.name;

        LoggerService.log("File selected: $fileName");

        if (!_validateFile(file, requirement.documentTypes)) {
          LoggerService.log("File validation failed");
          return;
        }

        final shouldUpload = await UploadConfirmationDialog.show(
          context: LocalStorageKeyStrings.appNavKey.currentContext!,
          fileName: fileName,
          documentType: requirement.documentTypes?.name ?? 'Unknown',
        );

        if (shouldUpload) {
          _setUploadingState(requirementId, true);
          try {
            await _uploadFile(file, requirement);
          } finally {
            _setUploadingState(requirementId, false);
          }
        }
      }
    } catch (e) {
      LoggerService.error("Failed to pick file: $e");
      ToastServices.error('Error', 'Failed to pick file: $e');
      _setUploadingState(requirementId, false);
    }
  }

  /// Main upload process - Updated to use direct upload
  Future<void> _uploadFile(
    File file,
    DocumentRequirement requirement, {
    DateTime? issueDate,
    DateTime? expiryDate,
    String? documentNumber,
  }) async {
    final requirementId = requirement.roleDocumentRequirementId ?? '';
    try {
      showLoadingDialog();
      _setUploadProgress(requirementId, 0.0);

      final fileName = path.basename(file.path);
      final mimeType = lookupMimeType(file.path) ?? 'application/octet-stream';
      final clientId = _getClientId();

      LoggerService.log("Starting direct upload: $fileName ($mimeType)");

      // Get the document ID from requirement (you might need to adjust this based on your model)
      final documentId = requirement.roleDocumentRequirementId ?? '';

      // Step 1: Upload file directly to server
      final uploadResponse = await _documentRepo.uploadDocumentWithFile(
        clientId: clientId,
        documentId: documentId,
        filePath: file.path,
        onProgress: (progress) {
          _setUploadProgress(requirementId, progress);
        },
      );

      if (uploadResponse?.success != true || uploadResponse?.data == null) {
        throw 'Failed to upload file to server';
      }

      // Step 2: Save metadata using the returned file key
      await _uploadDocumentMetadata(
        requirement: requirement,
        originalFilename: fileName,
        mimeType: mimeType,
        fileKey: uploadResponse!.data!.key,
        issueDate: issueDate,
        expiryDate: expiryDate,
        documentNumber: documentNumber,
      );

      // Success
      ToastServices.success('Success', 'Document uploaded successfully');
      await getAllDocuments(isRefresh: true);
    } catch (e) {
      LoggerService.error("Upload failed: $e");
      ToastServices.error('Error', e.toString());
    } finally {
      hideLoadingDialog();
      _setUploadProgress(requirementId, 0.0);
    }
  }

  Future<void> _saveMetadataWithExistingFile(
    DocumentRequirement requirement,
    DocumentUploadDetails uploadDetails,
  ) async {
    try {
      showLoadingDialog();
      await _uploadDocumentMetadata(
        requirement: requirement,
        originalFilename: uploadDetails.existingFileName!,
        mimeType: uploadDetails.existingMimeType!,
        fileKey: uploadDetails.existingFileKey!,
        issueDate: uploadDetails.issueDate,
        expiryDate: uploadDetails.expiryDate,
        documentNumber: uploadDetails.documentNumber,
      );
      ToastServices.success(
        'Success',
        'Document details updated successfully',
      );
      await getAllDocuments(isRefresh: true);
    } catch (e) {
      LoggerService.error("Metadata update failed: $e");
      ToastServices.error('Error', e.toString());
    } finally {
      hideLoadingDialog();
    }
  }

  Future<void> _uploadDocumentMetadata({
    required DocumentRequirement requirement,
    required String originalFilename,
    required String mimeType,
    required String fileKey,
    DateTime? issueDate,
    DateTime? expiryDate,
    String? documentNumber,
  }) async {
    final clientId = _getClientId();

    final success = await _documentRepo.uploadDocumentMetadata(
      clientId: clientId,
      roleDocumentRequirementId: requirement.roleDocumentRequirementId ?? '',
      documentTypeId: requirement.documentTypeId ?? '',
      originalFilename: originalFilename,
      fileKey: fileKey,
      mimeType: mimeType,
      issueDate: issueDate,
      expiryDate: expiryDate,
      documentNumber: documentNumber,
    );

    if (!success) {
      throw 'Failed to save document metadata';
    }
  }

  /// Delete document with confirmation
  Future<void> deleteDocument(UploadedDocument document) async {
    try {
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

  /// View document
  Future viewDocument(UploadedDocument document) async {
    LoggerService.log("Opening document: ${document.filePath}");
    try {
      final presignedUrl = await _documentRepo.getPresignedUrl(
          documentKey: document.filePath.toString());

      if (presignedUrl != null &&
          presignedUrl is String &&
          presignedUrl.isNotEmpty) {
        LoggerService.log("Presigned URL to launch: $presignedUrl");
        await launchWebUrl(presignedUrl);
      } else {
        LoggerService.log("Invalid or empty presigned URL");
      }
    } catch (e, stackTrace) {
      LoggerService.log("Failed to open document: $e");
      LoggerService.log(stackTrace.toString());
    }
  }

  // Helper methods
  void _setLoading(bool loading) {
    isLoading = loading;
    update([documentsListKey]);
  }

  void _setUploadingState(String requirementId, bool uploading) {
    uploadingStates[requirementId] = uploading;
    update([buttonStatesKey]);
  }

  void _setUploadProgress(String requirementId, double progress) {
    uploadProgress[requirementId] = progress;
    update([uploadProgressKey]);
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

  /// ENHANCED: Get allowed extensions from API response
  List<String> _getAllowedExtensions(DocumentRequirement requirement) {
    final allowedFormats = requirement.documentTypes?.allowedFormats;
    if (allowedFormats == null || allowedFormats.isEmpty) {
      LoggerService.log("No allowed formats found, using default");
      return ['pdf']; // Default fallback
    }

    // Convert API formats to file extensions
    final extensions = allowedFormats.map((format) {
      return _convertFormatToExtension(format.toLowerCase());
    }).where((ext) => ext.isNotEmpty).toList();

    LoggerService.log("Converted extensions: $extensions");
    return extensions;
  }

  /// ENHANCED: Convert API format strings to file extensions
  String _convertFormatToExtension(String format) {
    switch (format.toLowerCase()) {
      case 'pdf':
        return 'pdf';
      case 'jpg':
      case 'jpeg':
        return 'jpg';
      case 'png':
        return 'png';
      case 'doc':
        return 'doc';
     
      default:
        LoggerService.log("Unknown format: $format");
        return format; // Return as-is for unknown formats
    }
  }

  /// ENHANCED: Validate file with comprehensive error handling
  bool _validateFile(File file, DocumentTypes? documentType) {
    try {
      // 1. Check if document type is provided
      if (documentType == null) {
        ToastServices.error('Error', 'Document type not specified');
        return false;
      }

      // 2. Check if file exists and is accessible
      if (!file.existsSync()) {
        ToastServices.error('Error', 'Selected file does not exist or is not accessible');
        return false;
      }

      // 3. Check if file is empty
      final fileSizeInBytes = file.lengthSync();
      if (fileSizeInBytes == 0) {
        ToastServices.error('Error', 'Selected file is empty. Please choose a valid file.');
        return false;
      }

      // 4. Validate file size
      final fileSizeInMB = fileSizeInBytes / (1024 * 1024);
      final maxSize = documentType.maxFileSizeMb;
      
      // Check if max size is provided by API
      if (maxSize == null || maxSize <= 0) {
        ToastServices.error('Error', 'Maximum file size not specified by server or invalid');
        return false;
      }

      LoggerService.log("File size validation: ${fileSizeInMB.toStringAsFixed(2)}MB / ${maxSize}MB max");

      if (fileSizeInMB > maxSize) {
        // Enhanced error message with better formatting
        String errorMessage;
        if (maxSize == 1) {
          errorMessage = 'File size must be less than 1MB. Current size: ${fileSizeInMB.toStringAsFixed(2)}MB';
        } else if (fileSizeInMB > maxSize * 2) {
          errorMessage = 'File is too large! Maximum allowed: ${maxSize}MB, Current: ${fileSizeInMB.toStringAsFixed(2)}MB (${(fileSizeInMB / maxSize).toStringAsFixed(1)}x larger)';
        } else {
          errorMessage = 'File size must be less than ${maxSize}MB. Current size: ${fileSizeInMB.toStringAsFixed(2)}MB';
        }
        
        ToastServices.error('File Too Large', errorMessage);
        return false;
      }

      // 5. Validate file extension and format
      final extension = path.extension(file.path).toLowerCase().replaceFirst('.', '');
      final allowedFormats = documentType.allowedFormats ?? [];
      
      if (allowedFormats.isEmpty) {
        ToastServices.error('Error', 'No allowed file formats specified for this document type');
        return false;
      }

      // Check if the file extension matches any allowed format
      final isAllowed = allowedFormats.any((format) {
        final allowedExt = _convertFormatToExtension(format.toLowerCase());
        return extension == allowedExt || 
               (allowedExt == 'jpg' && extension == 'jpeg') || 
               (allowedExt == 'jpeg' && extension == 'jpg');   
      });

      if (!isAllowed) {
        final allowedExtensions = allowedFormats.map((format) => 
          _convertFormatToExtension(format.toLowerCase()).toUpperCase()
        ).join(', ');
        
        ToastServices.error(
          'Invalid File Format',
          'File extension ".$extension" is not allowed.\n\nAllowed formats: $allowedExtensions\n\nPlease select a file with one of the supported formats.',
        );
        return false;
      }

      // 6. Additional validation for specific file types
      if (!_validateFileContent(file, extension)) {
        return false;
      }

      LoggerService.log("✅ File validation passed for extension: $extension, size: ${fileSizeInMB.toStringAsFixed(2)}MB");
      return true;

    } catch (e) {
      LoggerService.error("File validation error: $e");
      ToastServices.error('Validation Error', 'Failed to validate file. Please try again or contact support.');
      return false;
    }
  }

  /// Additional file content validation
  bool _validateFileContent(File file, String extension) {
    try {
      // Check for corrupted files or invalid content
      final bytes = file.readAsBytesSync();
      
     
      if (extension == 'pdf' && bytes.length >= 4) {
       
        final header = String.fromCharCodes(bytes.take(4));
        if (!header.startsWith('%PDF')) {
          ToastServices.error('Invalid File', 'The selected file does not appear to be a valid PDF document');
          return false;
        }
      } else if (['jpg', 'jpeg'].contains(extension) && bytes.length >= 2) {
       
        if (bytes[0] != 0xFF || bytes[1] != 0xD8) {
          ToastServices.error('Invalid File', 'The selected file does not appear to be a valid JPEG image');
          return false;
        }
      } 
      // else if (extension == 'png' && bytes.length >= 8) {
     
      //   final pngSignature = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A];
      //   for (int i = 0; i < 8; i++) {
      //     if (bytes[i] != pngSignature[i]) {
      //       ToastServices.error('Invalid File', 'The selected file does not appear to be a valid PNG image');
      //       return false;
      //     }
      //   }
      // }
      
      return true;
    } catch (e) {
      LoggerService.error("File content validation error: $e");
      ToastServices.error('File Error', 'Unable to read file content. The file may be corrupted or inaccessible.');
      return false;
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

  /// Get upload progress for a requirement
  double getUploadProgress(String? requirementId) {
    return uploadProgress[requirementId ?? ''] ?? 0.0;
  }

  /// Check if document is uploaded
  bool isDocumentUploaded(DocumentRequirement requirement) {
    return requirement.uploadedDocument != null;
  }

  /// Get requirement status text
  String getRequirementStatusText(DocumentRequirement requirement) {
    if (!isDocumentUploaded(requirement)) return 'Not Uploaded';
    return (requirement.uploadedDocument?.approvalStatus ?? 'unknown')
        .toUpperCase();
  }

  /// Get upload statistics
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

    final pending = requirements.where((req) {
      if (!isDocumentUploaded(req)) return false;
      final status = req.uploadedDocument?.approvalStatus?.toLowerCase();
      return status == 'pending';
    }).length;

    final approved = requirements.where((req) {
      if (!isDocumentUploaded(req)) return false;
      final status = req.uploadedDocument?.approvalStatus?.toLowerCase();
      return status == 'approved';
    }).length;

    final rejected = requirements.where((req) {
      if (!isDocumentUploaded(req)) return false;
      final status = req.uploadedDocument?.approvalStatus?.toLowerCase();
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

  /// ENHANCED: Get allowed formats as display text
  String getAllowedFormatsText(DocumentTypes? documentType) {
    if (documentType?.allowedFormats == null || documentType!.allowedFormats!.isEmpty) {
      return 'No formats specified';
    }

    return documentType.allowedFormats!.map((format) => format.toUpperCase()).join(', ');
  }
}