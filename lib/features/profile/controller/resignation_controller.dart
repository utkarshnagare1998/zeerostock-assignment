import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:office_book_app/features/profile/model/resignation_configuration_model.dart'
    hide Datum;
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
import '../../../utils/widgets/workflow/workflow_custom_widget.dart';
import '../model/get_resignation_request_model.dart';
import '../model/resignation_request_detail_model.dart';
import '../model/workflow_trigger_model.dart' hide Datum;
import '../repo/profile_repo.dart';
import '../model/get_my_own_approval_resignation_request_model.dart'
    as myOwnApproval;

class ResignationController extends GetxController {
  String discussionStatus = '';
  String? selectedReason;
  TextEditingController commentController = TextEditingController();

  ResignationConfigurationModel? resignationConfigurationModel;

  DateTime resignationDate = DateTime.now();
  DateTime lastWorkingDate = DateTime.now();

  final IProfileRepo _profileRepo = ProfileRepo();

  bool isLoading = false;
  WorkflowTriggerModel? workflowData;
  List<Level> levels = [];
  String? errorMessage;

  String? currentTriggerId;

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
void onInit() {
  super.onInit();
  resetForm();
  getResignationConfiguration();
}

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
  bool isResignationRevokeAllowed = false;

  Future<void> fetchProfileUserData() async {
    try {
      showLoadingDialog();
      await _profileRepo.getProfileUserData();
      hideLoadingDialog();
    } catch (e) {
      hideLoadingDialog();
      LoggerService.log("Error fetching profile user data: $e");
    }
  }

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
        ToastServices.success("Success", result['message']);
        LocalStorageKeyStrings.appNavKey.currentContext!.pop();
        _profileRepo.getProfileUserData();
        getResignationRequests();
      } else {
        ToastServices.error("Error", result['message']);
      }
    } catch (e) {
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
            LoggerService.log(" Fetched notice period days: $days");
          }
        }
      }
      isResignationRevokeAllowed = await _profileRepo.getConfigurationValue('allow_resignation_revoke');
      update(['resignation_list']);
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
      'status': 'revoked',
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
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.85,
              ),
              decoration: BoxDecoration(
                color: AppColors.backgroundColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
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
                                    style: AppTextStyle.smallNormalText.copyWith(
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
                            border: Border.all(color: Colors.grey.withOpacity(0.2)),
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
                          minLines: 4,
                          scrollPhysics: const BouncingScrollPhysics(),
                          textAlignVertical: TextAlignVertical.top,
                          style: const TextStyle(color: Colors.white, fontSize: 13),
                          decoration: InputDecoration(
                            hintText: "Please provide a detailed reason for revoking your resignation",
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
    return DateFormat('dd/MM/yyyy').format(date);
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

  List<myOwnApproval.Datum> approvalRequests = [];
  bool isLoadingApprovals = false;

  Future<void> getMyApprovalResignationRequests() async {
    try {
      isLoadingApprovals = true;
      update(['approval_list']);

      final response = await ProfileRepo()
          .getMyOwnApprovalResignationRequests(page: 1, limit: 20);

      if (response != null && response.data != null) {
        approvalRequests = response.data;
      } else {
        approvalRequests = [];
      }
    } catch (e) {
      LoggerService.log("Error fetching approval requests: $e");
    } finally {
      isLoadingApprovals = false;
      update(['approval_list']);
    }
  }

  Future<void> fetchWorkflowDetails(String triggerId) async {
    currentTriggerId = triggerId;
    isLoading = true;
    errorMessage = null;
    update();

    try {
      final clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId)?.toString() ?? '';

      if (clientId.isEmpty) {
        errorMessage = "Client ID not found. Please relogin.";
        return;
      }

      final response = await _profileRepo.getResignationWorkflowTriggerData(
        clientId: clientId,
        triggerId: triggerId,
      );

      if (response != null && response.success == true) {
        workflowData = response;
        if (response.data.isNotEmpty) {
          levels = response.data.first.levels;
          levels.sort((a, b) => (a.placementOrder).compareTo(b.placementOrder));
        } else {
          levels = [];
        }
      } else {
        errorMessage = response?.message ??
            "Failed to load workflow details (Unknown error).";
      }
    } catch (e, stackTrace) {
      errorMessage = "An error occurred: $e";
    } finally {
      isLoading = false;
      update();
    }
  }

  bool isLevelActive(Level level) {
    return (level.status.toLowerCase() == 'pending');
  }

  String getStatusDisplay(String? status) {
    if (status == null) return "Unknown";
    switch (status.toLowerCase()) {
      case 'approved':
        return "Approved";
      case 'rejected':
        return "Rejected";
      case 'pending':
        return "Pending";
      case 'not_started':
        return "Not Started";
      case 'cancelled':
        return "Cancelled";
      default:
        return status;
    }
  }

  Future<void> takeAction({
    required Level level,
    required String status,
    String? reason,
    String? approverId,
  }) async {
    String? finalApproverId = approverId;

    if (finalApproverId == null && level.approvers.isNotEmpty) {
      for (var approver in level.approvers) {
        if (approver.canApprove == true) {
          finalApproverId = approver.id;
          break;
        }
      }
    }

    if (finalApproverId == null) {
      ToastServices.error("Error", "No valid approver found for this level.");
      return;
    }

    isLoading = true;
    update();

    final clientId =
        GetStorage().read(LocalStorageKeyStrings.clientId)?.toString() ?? '';
    final userId =
        GetStorage().read(LocalStorageKeyStrings.loggedInUserId)?.toString() ??
            '';

    if (clientId.isEmpty) {
      isLoading = false;
      update();
      Get.snackbar("Error", "Client ID missing.");
      return;
    }

    final data = {
      "status": status,
    };
    if (reason != null && reason.isNotEmpty) {
      data['reason'] = reason;
      data['rejection_reason'] = reason; // sending both just in case
    }
    final success = await _profileRepo.approveResignationWorkflowTriggerRequest(
      clientId: clientId,
      approverId: finalApproverId,
      data: data,
    );
    if (success != null &&
        (success is Map &&
            (success['success'] == true || success['status'] == true))) {
      Get.snackbar("Success", "Request has been $status successfully.");
      if (currentTriggerId != null) {
        await fetchWorkflowDetails(currentTriggerId!);
      }
    } else if (success != null && success == true) {
      if (currentTriggerId != null) {
        await fetchWorkflowDetails(currentTriggerId!);
      }
    } else {
      ToastServices.error("Error", "Failed to update status.");
    }

    isLoading = false;
    update();
  }
  ResignationRequestDetailsModel? resignationRequestDetails;
  bool isLoadingDetails = false;

  List<WorkflowLevel> workflowLevels = [];
  bool isLoadingWorkflow = false;
  String? workflowErrorMessage;

  Future<void> getResignationRequestDetails(String resignationRequestId) async {
    try {
      isLoadingDetails = true;
      update(['resignation_details']);

    final clientId = GetStorage().read(LocalStorageKeyStrings.clientId).toString();
      final result = await _profileRepo.getResignationRequestDetails(
        clientId,
        resignationRequestId,
      );

      if (result != null) {
        resignationRequestDetails = result;
      } else {
        resignationRequestDetails = null;
        ToastServices.error("error", 'Failed to load resignation details');
      }
    } catch (e) {
      LoggerService.log('Error in getResignationRequestDetails: $e');
      resignationRequestDetails = null;
      ToastServices.error("error", 'An error occurred while loading details');
    } finally {
      isLoadingDetails = false;
      update(['resignation_details']);
    }
  }

  Future<void> getWorkflowData(String resignationRequestId) async {
    try {
      isLoadingWorkflow = true;
      workflowErrorMessage = null;
      update(['resignation_workflow']);

      final clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId).toString();
      final userId =
          GetStorage().read(LocalStorageKeyStrings.loggedInUserId).toString();

      final result = await _profileRepo.getResignationWorkflowTriggerData(
        clientId: clientId,
        triggerId: resignationRequestId,
      );

      if (result != null && result.success && result.data.isNotEmpty) {
        workflowLevels = result.data.first.levels.map((level) {
          return WorkflowLevel(
            id: level.id,
            placementOrder: level.placementOrder,
            roleName: level.recipientType.name,
            status: level.status,
            approvers: level.approvers.map((approver) {
              String? approverUserId = _getApproverUserId(approver);
              return WorkflowApprover(
                  // Ensure we pass the Approver ID from the model, not the User ID
                  id: approver.id,
                  firstName:
                      approver.levelApprover.approverUser?.firstName ?? '',
                  lastName: approver.levelApprover.approverUser?.lastName ?? '',
                  recipientType: level.recipientType.name,
                  status: approver.status,
                  canApprove: approver.canApprove,
                  reason: approver.reason?.toString(),
                  updatedAt: approver.updatedAt,
                  approvedByFirstName: approver.approvedBy.firstName,
                  approvedByLastName: approver.approvedBy.lastName,
                  currentUserId: userId,
                  //userId: approver.userId ?? approver.levelApprover.approverUser?.id, // ← ADD FALLBACK
                  userId: approverUserId);
            }).toList(),
          );
        }).toList();
      } else {
        workflowErrorMessage = 'No workflow data available';
          workflowLevels.clear();
      }
    } catch (e) {
      workflowErrorMessage = 'Failed to load workflow data';
      workflowLevels.clear();
    } finally {
      isLoadingWorkflow = false;
      update(['resignation_workflow']);
    }
  }


  String? _getApproverUserId(Approver approver) {
    if (approver.approvedBy.id.isNotEmpty) {
      return approver.approvedBy.id;
    }
    if (approver.userId != null && approver.userId!.isNotEmpty) {
      LoggerService.log('Using approver.userId: ${approver.userId}');
      return approver.userId;
    }

    if (approver.levelApprover.approverUser?.id != null &&
        approver.levelApprover.approverUser!.id.isNotEmpty) {
      return approver.levelApprover.approverUser!.id;
    }

    if (approver.levelApprover.value != null &&
        approver.levelApprover.value!.isNotEmpty) {
      return approver.levelApprover.value;
    }
    return null;
  }

  Future<void> approveWorkflow(String approverId, {String? requestId}) async {
    try {
      showLoadingDialog();

      final clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId).toString();

      Map<String, dynamic> data = {
        "status": "approved",
      };

      final result = await _profileRepo.approveResignationWorkflowTriggerRequest(
        clientId: clientId,
        approverId: approverId,
        data: data,
      );
      hideLoadingDialog();

      if (result != null) {
        ToastServices.success("Success", "Request approved successfully");

        final id = requestId ?? resignationRequestDetails?.data.id;
        if (id != null) {
          await getWorkflowData(id);
        }
      } else {
        ToastServices.error("Error", "Failed to approve request");
      }

    } catch (e) {
      hideLoadingDialog();
      LoggerService.log('Error in approveWorkflow: $e');
      ToastServices.error("error", 'An error occurred while approving');
    }
  }

  Future<void> rejectWorkflow(String approverId, String reason,
      {String? requestId}) async {
    try {
      showLoadingDialog();

      Map<String, dynamic> data = {"reason": reason, "status": "rejected"};

      final clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId).toString();

      final result = await _profileRepo.approveResignationWorkflowTriggerRequest(
        clientId: clientId,
        approverId: approverId,
        data: data,
      );


      hideLoadingDialog();

      if (result != null) {
        ToastServices.success("Success", "Request rejected successfully");

        final id = requestId ?? resignationRequestDetails?.data.id;
        if (id != null) {
          await getWorkflowData(id);
        }
      } else {
        ToastServices.error("Error", "Failed to reject request");
      }
    } catch (e) {
      hideLoadingDialog();
      LoggerService.log('Error in rejectWorkflow: $e');
      ToastServices.error("error", 'An error occurred while rejecting');
    }
  }

  String formatDateTime(DateTime date) {
    try {
      return DateFormat('dd MMM yyyy, hh:mm a').format(date);
    } catch (e) {
      return 'Invalid Date';
    }
  }

  void resetForm() {
    discussionStatus = '';
    selectedReason = null;
    commentController.clear();
    resignationDate = DateTime.now();
    lastWorkingDate = DateTime.now();
    update(['resignation_form']);
  }
}
