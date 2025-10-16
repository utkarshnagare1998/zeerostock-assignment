import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';
import '../controller/leave_controller.dart';
import '../model/leave_request_response_model.dart';
import 'enhanced_cancel_reason_sheet.dart';
import 'reason_popup_dialog.dart';

class CustomLeaveHistoryCardWidget extends StatelessWidget {
  final String title, days, dateRange, status;
  final String reason;
  final int index; // Add index to identify which card this is
  final LeaveRequest? leaveRequest;
    final bool isExpanded;
final VoidCallback onToggle;

  const CustomLeaveHistoryCardWidget({
    super.key,
    required this.title,
    required this.days,
    required this.dateRange,
    required this.status,
    this.reason = '',
    required this.index,
    this.leaveRequest, required this.isExpanded, required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    // Get reference to the controller
    Get.find<LeaveController>();

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GetBuilder<LeaveController>(
        builder: (controller) {

          return GestureDetector(
          onTap: onToggle,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.bottomBarBackColor,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: controller.getStatusColor(status, cancelReason: leaveRequest?.cancelReason),
                  width: 1,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          days.isEmpty ? title : '$title ($days)',
                          style: AppTextStyle.mediumNormalText.copyWith(
                            color: AppColors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: controller
                              .getStatusColor(status,
                                  cancelReason: leaveRequest?.cancelReason)
                              .withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: controller.getStatusColor(status,
                                cancelReason: leaveRequest?.cancelReason),
                            width: 1,
                          ),
                        ),
                        child: Text(
                          controller
                              .getStatusLable(status,
                                  cancelReason: leaveRequest?.cancelReason)
                              .toUpperCase(),
                          style: AppTextStyle.smallNormalText.copyWith(
                            color: controller.getStatusColor(status,
                                cancelReason: leaveRequest?.cancelReason),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    
                    ],
                  ),
                  10.height,
                
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        dateRange,
                        style: AppTextStyle.mediumNormalText.copyWith(
                          color: AppColors.white,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  10.height,
                  Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    if (leaveRequest != null &&
        leaveRequest!.cancelReason != null &&
        leaveRequest!.cancelReason!.isNotEmpty &&
        (leaveRequest!.status?.toLowerCase() == 'canceled' ||
            leaveRequest!.status?.toLowerCase() == 'pending_for_cancel' ||
            leaveRequest!.status?.toLowerCase() == 'pending' ||
            leaveRequest!.status?.toLowerCase() == 'rejected'))
      Padding(
        padding: const EdgeInsets.only(bottom: 8.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Cancel Reason: ",
              style: AppTextStyle.mediumNormalText.copyWith(
                color: AppColors.textGreyColor,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            Expanded(
              child: GestureDetector(
                onTap: () {
                  ReasonPopupDialog.show(
                    context: context,
                    title: 'Cancel Reason',
                    reason: leaveRequest!.cancelReason!,
                  );
                },
                child: Text(
                  leaveRequest!.cancelReason!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyle.mediumNormalText.copyWith(
                    color: AppColors.white,
                    fontSize: 14,
                    decorationColor: AppColors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),

    GestureDetector(
      onTap: () {
        controller.toggleCardExpansion(index);
      },
      child: AnimatedCrossFade(
        duration: const Duration(milliseconds: 300),
        crossFadeState:
            isExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
        firstChild: RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: 'Reason: ',
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: AppColors.textGreyColor,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextSpan(
                text: reason.isNotEmpty ? reason : 'No reason provided',
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: AppColors.white,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        secondChild: RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: 'Reason: ',
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: AppColors.textGreyColor,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextSpan(
                text: reason.isNotEmpty ? reason : 'No reason provided',
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: AppColors.white,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
     if (leaveRequest != null &&
                          (leaveRequest!.status?.toLowerCase() == 'rejected') &&
                          (leaveRequest!.cancelReason != null &&
                              leaveRequest!.cancelReason!.isNotEmpty))
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            12.height,
                            if (leaveRequest == null ||
                                leaveRequest!.status?.toLowerCase() !=
                                    'rejected')
                              GestureDetector(
                                onTap: () {
                                  controller.toggleCardExpansion(index);
                                },
                                child: AnimatedCrossFade(
                                  duration: const Duration(milliseconds: 300),
                                  crossFadeState: isExpanded
                                      ? CrossFadeState.showSecond
                                      : CrossFadeState.showFirst,
                                  firstChild: RichText(
                                    text: TextSpan(
                                      children: [
                                        TextSpan(
                                          text: 'Reason: ',
                                          style: AppTextStyle.mediumNormalText
                                              .copyWith(
                                            color: AppColors.textGreyColor,
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        TextSpan(
                                          text: reason.isNotEmpty
                                              ? reason
                                              : 'No reason provided',
                                          style: AppTextStyle.mediumNormalText
                                              .copyWith(
                                            color: AppColors.white,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ],
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  secondChild: RichText(
                                    text: TextSpan(
                                      children: [
                                        TextSpan(
                                          text: 'Reason: ',
                                          style: AppTextStyle.mediumNormalText
                                              .copyWith(
                                            color: AppColors.textGreyColor,
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        TextSpan(
                                          text: reason.isNotEmpty
                                              ? reason
                                              : 'No reason provided',
                                          style: AppTextStyle.mediumNormalText
                                              .copyWith(
                                            color: AppColors.white,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
    if (leaveRequest != null && controller.shouldShowCancelButton(leaveRequest!))
      Column(
        children: [
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                if (controller.hasSelfLeaveApproverPermission) {
                                              controller.cancelLeave(leaveRequest!.id!, "Self-cancelled", leaveRequest: leaveRequest);
                } else {
                  EnhancedCancelReasonSheet.showCancelSheet(
                    leaveType: leaveRequest!.leaveType ?? "Leave",
                    leaveDate: leaveRequest!.leaveFrom!,
                    addCallBack: (reason) async {
                      if (reason.isNotEmpty && leaveRequest?.id != null) {
                                                    await controller.cancelLeave(leaveRequest!.id!, reason, leaveRequest: leaveRequest);
                      }
                    },
                  );
                }
              },
              icon: const Icon(Icons.cancel, size: 18),
              label: const Text('Cancel Leave'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.redColorDark,
                foregroundColor: AppColors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
        ],
      ),
  ],
),

                ],
              ),
            ),
          );
        },
      ),
    );
  }


}