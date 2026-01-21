import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import '../../../../utils/networks/toast_services/toast_services.dart';
import 'package:get_storage/get_storage.dart';
import '../../../../utils/constants/local_storage_key_strings.dart';
import '../../../../utils/logger_service.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/mic/download_utility.dart';
import '../../../utils/mic/office_book_webluncher.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/loader/show_loading_dialog.dart';
import '../model/get_resignation_request_model.dart';
import '../repo/profile_repo.dart';

class ResignationController extends GetxController {
  String discussionStatus = '';
  String? selectedReason;
  TextEditingController commentController = TextEditingController();

  DateTime resignationDate = DateTime.now();
  DateTime lastWorkingDate = DateTime.now();

  final IProfileRepo _profileRepo = ProfileRepo();

  String get noticePeriod {
    final days = lastWorkingDate.difference(resignationDate).inDays;
    return '${days < 0 ? 0 : days} days';
  }

  final List<String> reasons = [
    'Better career opportunity',
    'Personal reasons',
    'Health issues',
    'Relocation',
    'Higher education',
    'Work-life balance',
    'Salary concerns',
    'Job dissatisfaction',
    'Company culture',
    'Other'
  ];

  @override
  void onClose() {
    commentController.dispose();
    super.onClose();
  }

  void setDiscussionStatus(String value) {
    discussionStatus = value;
    update(['resignation_form']);
  }

  void setReason(String value) {
    selectedReason = value;
    update(['resignation_form']);
  }

  void setResignationDate(DateTime date) {
    resignationDate = date;

    if (lastWorkingDate.isBefore(resignationDate)) {
      lastWorkingDate = resignationDate;
    }

    update(['resignation_form']);
  }

  void setLastWorkingDate(DateTime date) {
    if (date.isBefore(resignationDate)) {
      ToastServices.warning(
          "Warning", "Last working date cannot be before resignation date.");
      return;
    }
    lastWorkingDate = date;
    update(['resignation_form']);
  }

  String formatDate(DateTime? date) {
    if (date == null) return '--';
    return DateFormat('dd/MM/yyyy').format(date);
  }

  List<Datum> resignationRequests = [];
  bool isLoadingRequests = false;
  int noticePeriodDays = 0;

  Future<void> submitResignation() async {
    if (discussionStatus.isEmpty) {
      ToastServices.error(
          "Error", "Please select if you had a discussion with your manager.");
      return;
    }

    if (selectedReason == null || selectedReason!.isEmpty) {
      ToastServices.error(
          "Error", "Please select a reason for your resignation.");
      return;
    }

    String userId =
        GetStorage().read(LocalStorageKeyStrings.loggedInUserId).toString();

    final payload = {
      'user_id': userId,
      'is_manager_notified': discussionStatus == 'yes',
      'resignation_reason': selectedReason,
      'additional_comments': commentController.text,
      'resignation_date': resignationDate.toIso8601String().split('T')[0],
      'last_working_date': lastWorkingDate.toIso8601String().split('T')[0],
      'notice_period_days': noticePeriodDays,
      'status': 'pending',
    };

    try {
      final result = await ProfileRepo().submitResignationRequest(payload);

      if (result['success'] == true) {
        LocalStorageKeyStrings.appNavKey.currentContext!.pop();
        ToastServices.success("Success", result['message']);
        getResignationRequests();
      } else {
        ToastServices.error("Error", result['message']);
      }
    } catch (e) {
      ToastServices.error("Error", "Unexpected error occurred");
      LoggerService.log("Error in submitResignation: $e");
    }
  }

  Future<void> getResignationRequests() async {
    try {
      isLoadingRequests = true;
      update(['resignation_list']); 

      final response = await _profileRepo.getResignationRequests();

      if (response != null && response.data != null) {
        resignationRequests = response.data!;
      } else {
        resignationRequests = [];
      }
    } catch (e) {
      LoggerService.log("Error fetching resignation requests: $e");
    } finally {
      isLoadingRequests = false;
      update(['resignation_list']);
    }
  }

  Future<void> getResignationConfiguration() async {
    try {
      final response = await _profileRepo.getResignationConfiguration(
        page: 1,
        limit: 10,
        type: 'resignation_configuration',
      );

      if (response != null && response.data != null) {
        final config = response.data!.firstWhere(
          (element) => element.subType == 'notice_period_day',
        );

        if (config.value != null) {
          final days = int.tryParse(config.value!);
          if (days != null) {
            noticePeriodDays = days;
            LoggerService.log("Fetched notice period days: $days");
          }
        }
      }
    } catch (e) {
      LoggerService.log("Error in getResignationConfiguration controller: $e");
    }
  }

  Future<void> revokeResignation(
    String resignationId,
    String reason,
  ) async {
    if (reason.isEmpty) {
      ToastServices.error("Error", "Please provide a reason for revocation.");
      return;
    }

    final payload = {
      'revoke_reason': reason,
      'status': 'pending',
    };

    try {
      final success =
          await ProfileRepo().updateResignationRequest(resignationId, payload);
      if (success) {
        LocalStorageKeyStrings.appNavKey.currentContext!.pop();
        ToastServices.success(
            "Success", "Resignation request updated successfully");
        getResignationRequests(); 
      } else {
        ToastServices.error("Error", "Failed to update Resignation request.");
      }
    } catch (e) {
      ToastServices.error("Error", "An unexpected error occurred.");
      LoggerService.log("Error in revokeResignation: $e");
    }
  }

  void showRevokeConfirmationDialog(BuildContext context, dynamic request) {
    final reasonController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    String? errorMessage;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              backgroundColor: Colors.transparent,
              contentPadding: EdgeInsets.zero,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              content: Container(
                width: 500,
                decoration: BoxDecoration(
                  color: AppColors.backgroundColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Revoke Resignation Request',
                                    style: AppTextStyle.largeHeader.copyWith(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                      color: AppColors.white,
                                    ),
                                  ),
                                  4.height,
                                  Text(
                                    'Request to withdraw your resignation.',
                                    style:
                                        AppTextStyle.smallNormalText.copyWith(
                                      fontSize: 12,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            InkWell(
                              onTap: () => Navigator.of(context).pop(),
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.close,
                                  color: AppColors.white,
                                  size: 20,
                                ),
                              ),
                            ),
                          ],
                        ),
                        20.height,

                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.cardBackgroundColor,
                            borderRadius: BorderRadius.circular(8),
                            border:
                                Border.all(color: Colors.grey.withOpacity(0.2)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Current Resignation Details",
                                style: AppTextStyle.mediumHeader.copyWith(
                                  color: AppColors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                              16.height,
                              Row(
                                children: [
                                  Expanded(
                                    child: _buildDetailColumn(
                                      "Employee Name",
                                      "${request.user?.firstName ?? ''} ${request.user?.lastName ?? ''}"
                                          .trim(),
                                    ),
                                  ),
                                  12.width,
                                  Expanded(
                                    child: _buildDetailColumn(
                                      "Current Status",
                                      request.status ?? "Pending",
                                      isStatus: true,
                                      statusValue: request.status,
                                    ),
                                  ),
                                ],
                              ),
                              16.height,
                              Row(
                                children: [
                                  Expanded(
                                    child: _buildDetailColumn(
                                      "Resignation Date",
                                      _formatDateForDialog(
                                          request.resignationDate),
                                    ),
                                  ),
                                  12.width,
                                  Expanded(
                                    child: _buildDetailColumn(
                                      "Last Working Date",
                                      _formatDateForDialog(
                                          request.lastWorkingDate),
                                    ),
                                  ),
                                ],
                              ),
                              16.height,
                              _buildDetailColumn(
                                "Original Reason",
                                request.resignationReason ?? "-",
                              ),
                            ],
                          ),
                        ),

                        20.height,

                        RichText(
                          text: TextSpan(
                            text: "Reason for Revocation ",
                            style: AppTextStyle.mediumNormalText.copyWith(
                              color: Colors.grey,
                              fontSize: 13,
                            ),
                            children: const [
                              TextSpan(
                                text: "*",
                                style:
                                    TextStyle(color: Colors.red, fontSize: 14),
                              ),
                            ],
                          ),
                        ),
                        8.height,
                        TextFormField(
                          controller: reasonController,
                          maxLines: 4,
                          style: const TextStyle(
                              color: Colors.white, fontSize: 13),
                          decoration: InputDecoration(
                            hintText:
                                "Please provide a detailed reason for revoking your resignation",
                            hintStyle: TextStyle(
                              color: AppColors.textGreyColor.withOpacity(0.2),
                              fontSize: 12,
                            ),
                            filled: true,
                            fillColor: AppColors.cardBackgroundColor,
                            contentPadding: const EdgeInsets.all(12),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(4),
                              borderSide: BorderSide(
                                color: errorMessage != null
                                    ? Colors.red
                                    : Colors.grey.withOpacity(0.3),
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(4),
                              borderSide: BorderSide(
                                color: errorMessage != null
                                    ? Colors.red
                                    : Colors.grey.withOpacity(0.3),
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(4),
                              borderSide: BorderSide(
                                color: errorMessage != null
                                    ? Colors.red
                                    : AppColors.greyTextColor,
                              ),
                            ),
                          ),
                          onChanged: (value) {
                            if (errorMessage != null) {
                              setState(() {
                                errorMessage = null;
                              });
                            }
                          },
                        ),
                        if (errorMessage != null) ...[
                          8.height,
                          Text(
                            errorMessage!,
                            style: AppTextStyle.smallNormalText.copyWith(
                              color: Colors.red,
                              fontSize: 11,
                            ),
                          ),
                        ],

                        24.height,

                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            TextButton(
                              style: TextButton.styleFrom(
                                backgroundColor: Colors.grey.withOpacity(0.2),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 12,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                              child: Text(
                                'Cancel',
                                style: AppTextStyle.mediumNormalText.copyWith(
                                  color: AppColors.white,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                              onPressed: () {
                                Navigator.of(context).pop(false);
                              },
                            ),
                            12.width,
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.parentBgColor,
                                foregroundColor: AppColors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 12,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                elevation: 0,
                              ),
                              child: Text(
                                'Submit',
                                style: AppTextStyle.mediumNormalText.copyWith(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                  color: AppColors.white,
                                ),
                              ),
                              onPressed: () {
                                if (reasonController.text.trim().isEmpty) {
                                  setState(() {
                                    errorMessage =
                                        "Please provide a detailed reason (minimum 20 characters).";
                                  });
                                  return;
                                }

                                if (reasonController.text.trim().length < 20) {
                                  setState(() {
                                    errorMessage =
                                        "Please provide a detailed reason (minimum 20 characters).";
                                  });
                                  return;
                                }

                                if (request.id != null &&
                                    request.id.toString().isNotEmpty) {
                                  LocalStorageKeyStrings
                                      .appNavKey.currentContext!
                                      .pop();
                                  revokeResignation(
                                    request.id.toString(),
                                    reasonController.text.trim(),
                                  );
                                }
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildDetailColumn(String label, String value,
      {bool isStatus = false, String? statusValue}) {
    Color getStatusColor() {
      if (!isStatus || statusValue == null) return AppColors.white;

      switch (statusValue.toLowerCase()) {
        case 'pending':
          return AppColors.yellowColor;
        case 'approved':
          return Colors.green;
        case 'rejected':
          return Colors.red;
        default:
          return AppColors.white;
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyle.smallNormalText.copyWith(
            color: Colors.grey,
            fontSize: 11,
          ),
        ),
        4.height,
        Text(
          value,
          style: AppTextStyle.mediumNormalText.copyWith(
            color: isStatus ? getStatusColor() : AppColors.white,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  String _formatDateForDialog(DateTime? date) {
    if (date == null) return '--';
    return DateFormat('MM/dd/yyyy').format(date);
  }

  Future<void> viewResignationLetter(
      BuildContext context, String resignationId) async {
    try {
      showLoadingDialog();

      String clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId).toString();

      final bytes = await _profileRepo.getResignationLetterPdfUrl(
        clientId: clientId,
        resignationId: resignationId,
      );

      if (bytes == null || bytes.isEmpty) {
        hideLoadingDialog();
        ToastServices.error("Error", "Unable to load resignation letter");
        return;
      }

      final tempDir = await getTemporaryDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final fileName = 'resignation_letter_$timestamp.pdf';
      final filePath = '${tempDir.path}/$fileName';

      final file = File(filePath);
      await file.writeAsBytes(bytes);

      hideLoadingDialog();

      final result = await OpenFile.open(filePath);

      if (result.type != ResultType.done) {
        if (result.message.toLowerCase().contains('no app')) {
          ToastServices.error(
              "Error", "No PDF viewer app found. Please install a PDF reader.");
        } else if (result.message.isNotEmpty) {
          ToastServices.error("Error", result.message);
        }
      }
    } catch (e) {
      hideLoadingDialog();

      if (e.toString().contains('404')) {
        ToastServices.error("Error", "Resignation letter not found");
      } else if (e.toString().contains('401') || e.toString().contains('403')) {
        ToastServices.error(
            "Error", "You don't have permission to view this letter");
      } else {
        ToastServices.error("Error", "Failed to load resignation letter");
      }
    }
  }

  Future<void> downloadResignationLetter(String resignationId) async {
    try {
      String clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId).toString();

      final formatter = DateFormat('dd-MM-yyyy_HHmmss');
      final formattedDate = formatter.format(DateTime.now());
      final filename = 'resignation_letter_$formattedDate.pdf';

      final url =
          'https://${EndPoint.appBaseUrl}/auth/api/users/client/$clientId/resignation-letter?admission_id=$resignationId&template_type=resignation_letter&type=resignation_letter&client_id=$clientId';

      showLoadingDialog();

      await DownloadUtility.downloadFile(
        url: url,
        filename: filename,
      );
      hideLoadingDialog();
      ToastServices.success("Success", "Download started\n$filename");

    } catch (e) {
      hideLoadingDialog();
      ToastServices.error("Error", "Failed to start download");
    }
  }

  bool shouldShowViewDownloadButtons(String? status) {
    if (status == null) return false;
    return status.toLowerCase() == 'approved';
  }

   String _formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }

  Future<void> selectDate(BuildContext context, ResignationController controller, bool isResignationDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isResignationDate ? controller.resignationDate : controller.lastWorkingDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2101),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppColors.parentBgColor,
              onPrimary: Colors.white,
              surface: AppColors.bottomBarBackColor,
              onSurface: Colors.white,
            ),
            dialogBackgroundColor: AppColors.backgroundColor,
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      if (isResignationDate) {
        controller.setResignationDate(picked);
      } else {
        controller.setLastWorkingDate(picked);
      }
    }
  }
}
