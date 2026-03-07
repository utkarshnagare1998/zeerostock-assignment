import 'package:flutter/material.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';
import '../model/employee_pip_model.dart';

class PipTaskCardWidget extends StatelessWidget {
  final Task task;
  final TextEditingController? responseController;
  final String statusText;
  final Color statusColor;
  final bool isResponseEnabled;
  final bool isSubmitting;
  final bool showResponseInput;
  final String feedbackText;
  final bool isTitleExpanded;
  final VoidCallback? onTitleTap;
  final VoidCallback? onSendTap;
  final String daysText;

  const PipTaskCardWidget({
    super.key,
    required this.task,
     this.responseController,
    required this.statusText,
    required this.statusColor,
    required this.isResponseEnabled,
    required this.isSubmitting,
    required this.showResponseInput,
    required this.feedbackText,
    required this.isTitleExpanded,
    this.onTitleTap,
    this.onSendTap,
    required this.daysText,
  });

  @override
  Widget build(BuildContext context) {
    final isInProgress = isResponseEnabled;
    final isCompleted = statusText.trim().toLowerCase().contains('complete');
    final normalizedFeedbackText = feedbackText.trim();
    final hasFeedback = normalizedFeedbackText.isNotEmpty;
    final hasControllerText = responseController?.text.trim().isNotEmpty ?? false;
    final showInputRow =
        showResponseInput || hasFeedback || hasControllerText || isCompleted;

    if ((hasFeedback || isCompleted) &&
        responseController != null &&
        responseController!.text.trim().isEmpty) {
      responseController!.text = normalizedFeedbackText;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.textGreyColor.withValues(alpha:0.2),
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
                    task.title.isNotEmpty ? task.title : "Task",
                    maxLines: isTitleExpanded ? null : 1,
                    overflow:
                        isTitleExpanded ? TextOverflow.visible : TextOverflow.ellipsis,
                    style: AppTextStyle.largeHeader.copyWith(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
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
                  ),
                ),
              ),
            ],
          ),
          8.height,
          Text(
            task.taskDetails.isNotEmpty ? task.taskDetails : "-",
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyle.mediumNormalText.copyWith(
              color: AppColors.textGreyColor,
            ),
          ),
          10.height,
          Row(
            children: [
              const Icon(
                Icons.access_time,
                size: 16,
                color: AppColors.textGreyColor,
              ),
              6.width,
              Text(
                daysText,
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: AppColors.textGreyColor,
                ),
              ),
            ],
          ),
          18.height,
          Text(
            "YOUR RESPONSE",
            style: AppTextStyle.mediumNormalText.copyWith(
              color: AppColors.textGreyColor.withValues(alpha:
                isInProgress ? 0.9 : 0.45,
              ),
              fontWeight: FontWeight.w600,
            ),
          ),
          10.height,
          if (showInputRow)
            Opacity(
              opacity: isInProgress ? 1 : 0.5,
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.bottomBarBackColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.textGreyColor.withValues(alpha:0.2),
                          width: 1,
                        ),
                      ),
                      child: TextFormField(
                        controller: responseController,
                        enabled: isInProgress &&
                            !isSubmitting &&
                            !hasFeedback &&
                            !isCompleted,
                        style: AppTextStyle.mediumNormalText.copyWith(
                          color: Colors.white,
                        ),
                        decoration: InputDecoration(
                          hintText: "Add your response here...",
                          hintStyle: AppTextStyle.mediumNormalText.copyWith(
                            color: AppColors.textGreyColor,
                          ),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                        ),
                      ),
                    ),
                  ),
                  10.width,
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.bottomBarBackColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: InkWell(
                      onTap: (isInProgress &&
                              !isSubmitting &&
                              !hasFeedback &&
                              !isCompleted)
                          ? onSendTap
                          : null,
                      borderRadius: BorderRadius.circular(12),
                      child: SizedBox(
                        width: 52,
                        height: 52,
                        child: isSubmitting
                            ? const Padding(
                                padding: EdgeInsets.all(14),
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Icon(
                                Icons.send_outlined,
                                color: (isInProgress && !isCompleted)
                                    ? Colors.white
                                    : Colors.white.withValues(alpha:0.5),
                                size: 22,
                              ),
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            const SizedBox.shrink(),
        ],
      ),
    );
  }
}
