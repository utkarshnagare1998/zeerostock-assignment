import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/themes/app_text_style.dart';
import '../controller/employee_pip_task_controller.dart';
import '../model/employee_pip_model.dart';

class PipTaskCardWidget extends StatelessWidget {
  final PipTaskController controller;
  final Task task;
  final TextEditingController? responseController;
  final String statusText;
  final Color statusColor;
  final bool isResponseEnabled;
  final bool isSubmitting;
  final bool showResponseInput;
  final String feedbackText;
  final bool isTitleExpanded;
  final bool isDescriptionExpanded;
  final VoidCallback? onTitleTap;
  final VoidCallback? onDescriptionTap;
  final ValueChanged<String?>? onSendTap;
  final String daysText;

  const PipTaskCardWidget({
    super.key,
    required this.controller,
    required this.task,
    this.responseController,
    required this.statusText,
    required this.statusColor,
    required this.isResponseEnabled,
    required this.isSubmitting,
    required this.showResponseInput,
    required this.feedbackText,
    required this.isTitleExpanded,
    required this.isDescriptionExpanded,
    this.onTitleTap,
    this.onDescriptionTap,
    this.onSendTap,
    required this.daysText,
  });

  Future<void> _showSubmitTaskDialog(BuildContext context) async {
    final TextEditingController feedbackController =
        TextEditingController(text: '');
    controller.resetUploadFeedbackState(initialFeedback: '');

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return GetBuilder<PipTaskController>(
          init: controller,
          id: PipTaskController.uploadDialogKey,
          builder: (state) {
            return Dialog(
              backgroundColor: AppColors.cardBackgroundColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Submit Task Progress',
                      style: AppTextStyle.largeHeader.copyWith(
                        color: AppColors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    12.height,
                    RichText(
                      text: TextSpan(
                        style: AppTextStyle.mediumNormalText.copyWith(
                          color: AppColors.white,
                          fontWeight: FontWeight.w600,
                        ),
                        children: const [
                          TextSpan(text: 'Add Feedback '),
                          TextSpan(
                            text: '*',
                            style: TextStyle(color: AppColors.redColorDark),
                          ),
                        ],
                      ),
                    ),
                    8.height,
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: AppColors.textGreyColor.withValues(alpha: 0.3),
                        ),
                      ),
                      child: TextField(
                        controller: feedbackController,
                        onChanged: state.setFeedback,
                        minLines: 4,
                        maxLines: 4,
                        style: AppTextStyle.mediumNormalText.copyWith(
                          color: AppColors.white,
                        ),
                        decoration: InputDecoration(
                          contentPadding: const EdgeInsets.all(12),
                          border: InputBorder.none,
                          hintText: 'Describe the progress or work done',
                          hintStyle: AppTextStyle.mediumNormalText.copyWith(
                            color: AppColors.textGreyColor,
                          ),
                        ),
                      ),
                    ),
                    14.height,
                    RichText(
                      text: TextSpan(
                        style: AppTextStyle.mediumNormalText.copyWith(
                          color: AppColors.white,
                          fontWeight: FontWeight.w600,
                        ),
                        children: const [
                          TextSpan(text: 'Upload Attachment '),
                          TextSpan(
                            text: '*',
                            style: TextStyle(color: AppColors.redColorDark),
                          ),
                        ],
                      ),
                    ),
                    8.height,
                    InkWell(
                      onTap: () async => state.handleAttachmentPickAndUpload(task),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AppColors.textGreyColor.withValues(alpha: 0.35),
                            style: BorderStyle.solid,
                          ),
                        ),
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.textGreyColor.withValues(alpha: 0.5),
                                ),
                              ),
                              child: const Icon(
                                Icons.cloud_upload_outlined,
                                color: AppColors.white,
                                size: 20,
                              ),
                            ),
                            10.height,
                            Text(
                              state.isUploadingAttachment
                                  ? 'Uploading attachment...'
                                  : state.selectedFile == null
                                      ? 'Click to upload proof of completion'
                                      : state.selectedFilesCount > 1
                                          ? '${state.selectedFilesCount} files selected'
                                          : state.selectedFile!.name,
                              style: AppTextStyle.mediumNormalText.copyWith(
                                color: AppColors.white,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            4.height,
                            Text(
                              state.selectedFile == null
                                  ? 'PDF, JPG, PNG (Max 5MB)'
                                  : state.isAttachmentUploaded
                                      ? 'Uploaded'
                                      : state.selectedFilesCount > 1
                                          ? '${state.selectedFilesCount} files'
                                          : '${(state.selectedFile!.size / (1024 * 1024)).toStringAsFixed(2)} MB',
                              style: AppTextStyle.smallNormalText.copyWith(
                                color: AppColors.textGreyColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    14.height,
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: controller.closeDialogSafely,
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 10,
                            ),
                            side: BorderSide(
                              color: AppColors.textGreyColor.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Text(
                            'Cancel',
                            style: AppTextStyle.mediumNormalText.copyWith(
                              color: AppColors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        10.width,
                        ElevatedButton(
                          onPressed: state.canSubmitFeedback
                              ? () {
                                  if (responseController != null) {
                                    responseController!.text =
                                        feedbackController.text.trim();
                                  }
                                  controller.closeDialogSafely();
                                  onSendTap?.call(null);
                                }
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                (state.feedbackText.trim().isNotEmpty ||
                                        state.selectedFile != null)
                                    ? AppColors.parentBgColor
                                    : AppColors.buttonBackgroundColor,
                            disabledBackgroundColor:
                                (state.feedbackText.trim().isNotEmpty ||
                                        state.selectedFile != null)
                                    ? AppColors.parentBgColor
                                    : AppColors.buttonBackgroundColor,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 22,
                              vertical: 10,
                            ),
                          ),
                          child: Text(
                            'Submit',
                            style: AppTextStyle.mediumNormalText.copyWith(
                              color: AppColors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _showFeedbackDialog(BuildContext context) async {
    await controller.openFeedbackDialog(task);

    void closeDialogSafely(BuildContext dialogContext) {
      LocalStorageKeyStrings.appNavKey.currentContext?.pop();
    }

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return GetBuilder<PipTaskController>(
          init: controller,
          global: false,
          autoRemove: false,
          id: 'pip_feedback_dialog',
          builder: (state) {
            return Dialog(
              insetPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 24),
              backgroundColor: AppColors.cardBackgroundColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Manager Task Feedback',
                              style: AppTextStyle.largeHeader.copyWith(
                                color: AppColors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          InkWell(
                            onTap: () => closeDialogSafely(dialogContext),
                            child: const Icon(
                              Icons.close,
                              color: AppColors.white,
                              size: 20,
                            ),
                          ),
                        ],
                      ),
                      4.height,
                      Text(
                        state.feedbackDialogTaskTitle(task),
                        style: AppTextStyle.mediumNormalText.copyWith(
                          color: AppColors.textGreyColor,
                        ),
                      ),
                      12.height,
                      _feedbackSectionCard(
                        title: 'Employee Feedback',
                        status: null,
                        feedback: state.employeeFeedbackForDialog(task),
                        showProof: state.shouldShowEmployeeProofButton(task),
                        onViewProofTap: state.shouldShowEmployeeProofButton(task)
                            ? () => state.openFeedbackProof(task)
                            : null,
                      ),
                      10.height,
                      _feedbackSectionCard(
                        title: 'Validator Feedback',
                        status: state.validatorStatusForDialog(task),
                        feedback: state.validatorFeedbackForDialog(task),
                      ),
                      10.height,
                      _feedbackSectionCard(
                        title: 'Manager Feedback',
                        status: state.managerStatusForDialog(task),
                        feedback: state.managerFeedbackForDialog(task),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    controller.closeFeedbackDialog();
  }

  Widget _feedbackSectionCard({
    required String title,
    required String? status,
    required String feedback,
    bool showProof = false,
    VoidCallback? onViewProofTap,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.bottomBarBackColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: AppColors.textGreyColor.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTextStyle.mediumNormalText.copyWith(
              color: AppColors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
          10.height,
          if (status != null) ...[
            Text(
              'Status :  $status',
              style: AppTextStyle.mediumNormalText.copyWith(
                color: AppColors.white,
              ),
            ),
            6.height,
          ],
          Text(
            'Feedback :  $feedback',
            style: AppTextStyle.mediumNormalText.copyWith(
              color: AppColors.white,
            ),
          ),
          if (showProof) ...[
            6.height,
            Row(
              children: [
                ElevatedButton(
                  onPressed: onViewProofTap,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.parentBgColor,
                    disabledBackgroundColor:
                        AppColors.textGreyColor.withValues(alpha: 0.35),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    'View Proof',
                    style: AppTextStyle.mediumNormalText.copyWith(
                      color: AppColors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final normalizedStatus = statusText.trim().toLowerCase();
    final shouldShowGreenSubmit =
        normalizedStatus == 'pending' || normalizedStatus.contains('progress');

    final isSubmitEnabled = controller.isSubmitEnabledForTask(
      task: task,
      statusText: statusText,
      isSubmitting: isSubmitting,
      currentFeedbackText: feedbackText,
    );
    final canTapSubmit = isSubmitEnabled || shouldShowGreenSubmit;
    final showButtonRow = controller.shouldShowButtonRowForTask(
      task: task,
      showResponseInput: showResponseInput,
      currentFeedbackText: feedbackText,
      responseController: responseController,
      statusText: statusText,
    );
    final dueDateText = controller.dueDateTextForTask(task);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.textGreyColor.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: onTitleTap,
                  behavior: HitTestBehavior.opaque,
                  child: Text(
                    task.title.isNotEmpty ? task.title : 'Task',
                    maxLines: isTitleExpanded ? null : 1,
                    overflow: isTitleExpanded
                        ? TextOverflow.visible
                        : TextOverflow.ellipsis,
                    style: AppTextStyle.largeHeader.copyWith(
                      color: AppColors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  border: Border.all(color: statusColor),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text(
                  statusText.toUpperCase(),
                  style: AppTextStyle.mediumNormalText.copyWith(
                    color: statusColor,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          8.height,
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Days:',
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: AppColors.textGreyColor,
                ),
              ),
              6.width,
              Text(
                daysText,
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: AppColors.white,
                ),
              ),
              const Spacer(),
              Text(
                'Due Date:',
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: AppColors.textGreyColor,
                ),
              ),
              6.width,
              Text(
                dueDateText,
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: AppColors.white,
                ),
              ),
            ],
          ),
          10.height,
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Description: ',
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: AppColors.textGreyColor,
                ),
              ),
              Expanded(
                child: GestureDetector(
                  onTap: onDescriptionTap,
                  behavior: HitTestBehavior.opaque,
                  child: Text(
                    task.taskDetails.isNotEmpty ? task.taskDetails : '-',
                    maxLines: isDescriptionExpanded ? null : 1,
                    softWrap: true,
                    overflow: isDescriptionExpanded
                        ? TextOverflow.visible
                        : TextOverflow.ellipsis,
                    style: AppTextStyle.mediumNormalText.copyWith(
                      color: AppColors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (showButtonRow) ...[
            10.height,
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                InkWell(
                  onTap: () => _showFeedbackDialog(context),
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.buttonBackgroundColor,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Text(
                      'Feedback',
                      style: AppTextStyle.mediumNormalText.copyWith(
                        color: AppColors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                8.width,
                InkWell(
                  onTap: canTapSubmit
                      ? () => _showSubmitTaskDialog(context)
                      : null,
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: canTapSubmit
                          ? AppColors.parentBgColor
                          : AppColors.textGreyColor.withValues(alpha: 0.30),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Text(
                      'Submit',
                      style: AppTextStyle.mediumNormalText.copyWith(
                        color: AppColors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
