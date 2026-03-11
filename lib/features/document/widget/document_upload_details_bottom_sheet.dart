import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/extension/sized_box_extension.dart';
import '../../../../utils/themes/app_text_style.dart';
import '../controller/document_upload_details_form_controller.dart';
import '../model/document_model.dart';

class DocumentUploadDetails {
  final File? file;
  final DateTime? issueDate;
  final DateTime? expiryDate;
  final String? documentNumber;
  final String? existingFileKey;
  final String? existingFileName;
  final String? existingMimeType;

  const DocumentUploadDetails({
    this.file,
    this.issueDate,
    this.expiryDate,
    this.documentNumber,
    this.existingFileKey,
    this.existingFileName,
    this.existingMimeType,
  });

  bool get shouldReuseExistingFile =>
      file == null &&
      (existingFileKey?.isNotEmpty ?? false) &&
      (existingFileName?.isNotEmpty ?? false) &&
      (existingMimeType?.isNotEmpty ?? false);
}

class DocumentUploadDetailsBottomSheet extends StatelessWidget {
  final DocumentRequirement requirement;
  final UploadedDocument? existingDocument;

  const DocumentUploadDetailsBottomSheet({
    super.key,
    required this.requirement,
    this.existingDocument,
  });

  static Future<DocumentUploadDetails?> show({
    required BuildContext context,
    required DocumentRequirement requirement,
    UploadedDocument? existingDocument,
  }) {
    return showModalBottomSheet<DocumentUploadDetails?>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DocumentUploadDetailsBottomSheet(
        requirement: requirement,
        existingDocument: existingDocument,
      ),
    );
  }

  void _close(BuildContext context) {
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final docName = requirement.documentTypes?.name ?? 'Document';

    return GetBuilder<DocumentUploadDetailsFormController>(
      init: DocumentUploadDetailsFormController(
        requirement: requirement,
        existingDocument: existingDocument,
      ),
      global: false,
      autoRemove: true,
      builder: (controller) {
        return SafeArea(
          child: Container(
            decoration: const BoxDecoration(
              color: AppColors.cardBackgroundColor,
              borderRadius:
                  BorderRadius.vertical(top: Radius.circular(28)),
            ),
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 16,
              bottom: MediaQuery.of(context).viewInsets.bottom + 20,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Upload $docName',
                          style: AppTextStyle.mediumHeader.copyWith(
                            color: AppColors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => _close(context),
                        icon: const Icon(
                          Icons.close,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  16.height,
                  const _FieldLabel('Upload Documents'),
                  8.height,
                  _UploadArea(
                    fileName: controller.fileName,
                    mimeType: controller.mimeType,
                    hasError: controller.fileError != null,
                    onTap: controller.pickFile,
                  ),
                  if (controller.fileError != null) ...[
                    6.height,
                    _ErrorText(controller.fileError!),
                  ],
                  20.height,
                  if (controller.fileName != null) ...[
                    _ReadOnlyField(
                      label: 'Original File Name',
                      value: controller.fileName!,
                    ),
                    16.height,
                  ],
                  if (controller.mimeType != null) ...[
                    _ReadOnlyField(
                      label: 'MIME Type',
                      value: controller.mimeType!,
                    ),
                    20.height,
                  ],
                  if (controller.expiryRequired) ...[
                    const _FieldLabel('Issue Date'),
                    8.height,
                    _DateField(
                      value: controller.issueDateDisplay,
                      hasError: controller.issueDateError != null,
                      onTap: () => controller.pickIssueDate(context),
                    ),
                    if (controller.issueDateError != null) ...[
                      6.height,
                      _ErrorText(controller.issueDateError!),
                    ],
                    16.height,
                    const _FieldLabel('Expiry Date'),
                    8.height,
                    _DateField(
                      value: controller.expiryDateDisplay,
                      hasError: controller.expiryDateError != null,
                      onTap: () => controller.pickExpiryDate(context),
                    ),
                    if (controller.expiryDateError != null) ...[
                      6.height,
                      _ErrorText(controller.expiryDateError!),
                    ],
                    16.height,
                  ],
                  if (controller.documentNumberRequired) ...[
                    const _FieldLabel('Document Number'),
                    8.height,
                    TextField(
                      controller: controller.documentNumberController,
                      maxLength: 30,
                      inputFormatters: controller.documentNumberFormatters,
                      onChanged: controller.onDocumentNumberChanged,
                      style: AppTextStyle.mediumNormalText
                          .copyWith(color: Colors.white),
                      decoration: InputDecoration(
                        counterStyle:
                            AppTextStyle.mediumNormalText.copyWith(
                          fontSize: 12,
                          color: Colors.white.withValues(alpha:0.5),
                        ),
                        hintText:
                            'Enter document number (max 30 characters)',
                        hintStyle: AppTextStyle.mediumNormalText.copyWith(
                          color: Colors.white.withValues(alpha:0.5),
                        ),
                        filled: true,
                        fillColor: Colors.white.withValues(alpha:0.05),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(
                            color: Colors.white.withValues(alpha:0.2),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(
                            color: AppColors.parentBgColor,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(
                            color: Colors.white.withValues(alpha:0.2),
                          ),
                        ),
                        errorText: controller.documentNumberError,
                        errorStyle:
                            AppTextStyle.mediumNormalText.copyWith(
                          color: AppColors.redColorDark,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    12.height,
                  ],
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: BorderSide(
                              color: Colors.white.withValues(alpha:0.3),
                            ),
                            padding:
                                const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: () => _close(context),
                          child: const Text('Cancel'),
                        ),
                      ),
                      16.width,
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.parentBgColor,
                            padding:
                                const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: () {
                            final result = controller.validateAndBuildResult();
                            if (result != null) {
                              Navigator.of(context).pop(result);
                            }
                          },
                          child: const Text(
                            'Save',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _UploadArea extends StatelessWidget {
  final String? fileName;
  final String? mimeType;
  final bool hasError;
  final VoidCallback onTap;

  const _UploadArea({
    this.fileName,
    this.mimeType,
    required this.hasError,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasFile = fileName != null && fileName!.isNotEmpty;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha:0.05),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: hasError
                ? AppColors.redColorDark
                : Colors.white.withValues(alpha:0.2),
            style: BorderStyle.solid,
          ),
        ),
        child: Column(
          children: [
            Icon(
              hasFile ? Icons.check_circle_outline : Icons.cloud_upload_outlined,
              color: hasFile
                  ? AppColors.parentBgColor
                  : AppColors.white.withValues(alpha:0.7),
              size: 32,
            ),
            10.height,
            Text(
              hasFile ? fileName! : 'Click to upload document',
              style: AppTextStyle.mediumNormalText.copyWith(
                color: hasFile ? Colors.white : Colors.white.withValues(alpha:0.6),
                fontWeight: hasFile ? FontWeight.w600 : FontWeight.normal,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            if (!hasFile) ...[
              6.height,
              Text(
                'Tap to select a file',
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: Colors.white.withValues(alpha:0.5),
                  fontSize: 12,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ReadOnlyField extends StatelessWidget {
  final String label;
  final String value;

  const _ReadOnlyField({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyle.mediumNormalText.copyWith(
            color: Colors.white.withValues(alpha:0.7),
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
        8.height,
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha:0.05),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: Colors.white.withValues(alpha:0.2),
            ),
          ),
          child: Text(
            value,
            style: AppTextStyle.mediumNormalText.copyWith(
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String label;

  const _FieldLabel(this.label);

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        style: AppTextStyle.mediumNormalText.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
        children: [
          TextSpan(text: label),
          TextSpan(
            text: ' *',
            style: AppTextStyle.mediumNormalText.copyWith(
              color: AppColors.redColorDark,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _DateField extends StatelessWidget {
  final String value;
  final bool hasError;
  final VoidCallback onTap;

  const _DateField({
    required this.value,
    required this.hasError,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha:0.05),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: hasError ? AppColors.redColorDark : Colors.white.withValues(alpha:0.2),
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.calendar_today_outlined,
              color: hasError
                  ? AppColors.redColorDark
                  : Colors.white.withValues(alpha:0.7),
              size: 18,
            ),
            12.width,
            Expanded(
              child: Text(
                value,
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: value == 'Select date'
                      ? Colors.white.withValues(alpha:0.5)
                      : Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorText extends StatelessWidget {
  final String message;

  const _ErrorText(this.message);

  @override
  Widget build(BuildContext context) {
    return Text(
      message,
      style: AppTextStyle.mediumNormalText.copyWith(
        color: AppColors.redColorDark,
        fontSize: 12,
      ),
    );
  }
}


