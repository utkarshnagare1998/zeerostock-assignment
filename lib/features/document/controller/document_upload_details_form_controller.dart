import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:mime/mime.dart';
import 'package:office_book_app/features/document/widget/document_upload_details_bottom_sheet.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/date_conversion.dart';

import '../../../../utils/networks/toast_services/toast_services.dart';
import '../model/document_model.dart';

class DocumentUploadDetailsFormController extends GetxController {
  DocumentUploadDetailsFormController({
    required this.requirement,
    this.existingDocument,
  });

  final DocumentRequirement requirement;
  final UploadedDocument? existingDocument;

  final TextEditingController documentNumberController = TextEditingController();

  File? selectedFile;
  String? fileName;
  String? mimeType;

  DateTime? issueDate;
  DateTime? expiryDate;

  String? issueDateError;
  String? expiryDateError;
  String? documentNumberError;
  String? fileError;

  bool get expiryRequired =>
      requirement.documentTypes?.expiryRequired == true;
  bool get documentNumberRequired =>
      requirement.documentTypes?.isDocumentNumberRequired == true;

  bool get hasExistingFileReference =>
      (existingDocument?.filePath?.isNotEmpty ?? false) &&
      (existingDocument?.originalFilename?.isNotEmpty ?? false) &&
      (existingDocument?.mimeType?.isNotEmpty ?? false);

  String? get existingFileKey => existingDocument?.filePath;
  String? get existingFileName => existingDocument?.originalFilename;
  String? get existingMimeType => existingDocument?.mimeType;

  List<TextInputFormatter> get documentNumberFormatters => [
        LengthLimitingTextInputFormatter(30),
      ];

  String get issueDateDisplay =>
      issueDate != null ? DateTimeConversion.formatDate(issueDate) : 'Select date';

  String get expiryDateDisplay =>
      expiryDate != null ? DateTimeConversion.formatDate(expiryDate) : 'Select date';

  @override
  void onInit() {
    super.onInit();
    _prefillExistingData();
  }

  @override
  void onClose() {
    documentNumberController.dispose();
    super.onClose();
  }

  void onDocumentNumberChanged(String value) {
    if (documentNumberError != null) {
      documentNumberError = null;
      update();
    }
  }

  Future<void> pickFile() async {
    try {
      final allowedExtensions = _getAllowedExtensions();
      if (allowedExtensions.isEmpty) {
        fileError = 'No allowed file formats specified';
        update();
        return;
      }

      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: allowedExtensions,
        allowMultiple: false,
      );

      if (result?.files.single.path == null) {
        return;
      }

      final file = File(result!.files.single.path!);
      if (!file.existsSync()) {
        fileError = 'Selected file does not exist';
        update();
        return;
      }

      final fileSizeInBytes = file.lengthSync();
      if (fileSizeInBytes == 0) {
        fileError = 'Selected file is empty';
        update();
        return;
      }

      final maxSize = requirement.documentTypes?.maxFileSizeMb;
      if (maxSize != null && maxSize > 0) {
        final fileSizeInMB = fileSizeInBytes / (1024 * 1024);
        if (fileSizeInMB > maxSize) {
          fileError =
              'File size must be less than ${maxSize}MB. Current size: ${fileSizeInMB.toStringAsFixed(2)}MB';
          update();
          return;
        }
      }

      selectedFile = file;
      fileName = result.files.single.name;
      mimeType = lookupMimeType(file.path) ?? 'application/octet-stream';
      fileError = null;
      update();
    } catch (e) {
      ToastServices.error('Error', 'Failed to pick file: $e');
    }
  }

  Future<void> pickIssueDate(BuildContext context) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final picked = await showDatePicker(
      context: context,
      initialDate: issueDate ?? today,
      firstDate: DateTime(1950),
      lastDate: today,
      builder: (ctx, child) => Theme(
        data: ThemeData.dark().copyWith(
          colorScheme: const ColorScheme.dark(
            primary: AppColors.parentBgColor,
            onPrimary: Colors.white,
            surface: AppColors.backgroundColor,
            onSurface: Colors.white,
          ),
          dialogTheme: const DialogThemeData(
            backgroundColor: AppColors.cardBackgroundColor,
          ),
        ),
        child: child!,
      ),
    );

    if (picked != null) {
      issueDate = picked;
      issueDateError = null;
      if (expiryDate != null && expiryDate!.isBefore(picked)) {
        expiryDate = null;
      }
      update();
    }
  }

  Future<void> pickExpiryDate(BuildContext context) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    DateTime initial = expiryDate ?? today;
    if (initial.isBefore(today)) {
      initial = today;
    }

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: today,
      lastDate: DateTime(2100),
      builder: (ctx, child) => Theme(
        data: ThemeData.dark().copyWith(
          colorScheme: const ColorScheme.dark(
            primary: AppColors.parentBgColor,
            onPrimary: Colors.white,
            surface: AppColors.cardBackgroundColor,
            onSurface: Colors.white,
          ),
          dialogTheme: const DialogThemeData(
            backgroundColor: AppColors.cardBackgroundColor,
          ),
        ),
        child: child!,
      ),
    );

    if (picked != null) {
      expiryDate = picked;
      expiryDateError = null;
      update();
    }
  }

  DocumentUploadDetails? validateAndBuildResult() {
    issueDateError = null;
    expiryDateError = null;
    documentNumberError = null;
    fileError = null;

    bool isValid = true;

    final bool mustSelectNewFile = !hasExistingFileReference && selectedFile == null;

    if (mustSelectNewFile) {
      fileError = 'Please select a file to upload';
      isValid = false;
    }

    if (expiryRequired) {
      if (issueDate == null) {
        issueDateError = 'Issue date is required';
        isValid = false;
      }

      if (expiryDate == null) {
        expiryDateError = 'Expiry date is required';
        isValid = false;
      } else if (issueDate != null && !expiryDate!.isAfter(issueDate!)) {
        expiryDateError = 'Expiry date must be after issue date';
        isValid = false;
      }
    }

    final String trimmedDocumentNumber = documentNumberController.text.trim();
    if (documentNumberRequired) {
      if (trimmedDocumentNumber.isEmpty) {
        documentNumberError = 'Document number is required';
        isValid = false;
      } else if (trimmedDocumentNumber.length > 30) {
        documentNumberError = 'Maximum 30 characters allowed';
        isValid = false;
      }
    } else if (trimmedDocumentNumber.length > 30) {
      documentNumberError = 'Maximum 30 characters allowed';
      isValid = false;
    }

    if (!isValid) {
      update();
      return null;
    }

    final documentNumberValue =
        trimmedDocumentNumber.isNotEmpty ? trimmedDocumentNumber : null;

    update();

    return DocumentUploadDetails(
      file: selectedFile,
      issueDate: issueDate,
      expiryDate: expiryDate,
      documentNumber: documentNumberValue,
      existingFileKey: selectedFile == null ? existingFileKey : null,
      existingFileName: selectedFile == null ? (fileName ?? existingFileName) : fileName,
      existingMimeType: selectedFile == null ? (mimeType ?? existingMimeType) : mimeType,
    );
  }

  void _prefillExistingData() {
    if (existingDocument == null) return;

    documentNumberController.text = existingDocument?.documentNumber ?? '';
    issueDate = _parseDynamicDate(existingDocument?.issueDate);
    expiryDate = _parseDynamicDate(existingDocument?.expiryDate);
    fileName = existingDocument?.originalFilename;
    mimeType = existingDocument?.mimeType;
  }

  DateTime? _parseDynamicDate(dynamic date) {
    if (date == null) return null;
    try {
      if (date is DateTime) return date;
      if (date is String && date.isNotEmpty) {
        return DateTime.parse(date);
      }
    } catch (_) {}
    return null;
  }

  List<String> _getAllowedExtensions() {
    final allowedFormats = requirement.documentTypes?.allowedFormats;
    if (allowedFormats == null || allowedFormats.isEmpty) {
      return ['pdf'];
    }

    return allowedFormats.map((format) {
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
        case 'docx':
          return 'docx';
        default:
          return format.toLowerCase();
      }
    }).where((ext) => ext.isNotEmpty).toList();
  }
}

