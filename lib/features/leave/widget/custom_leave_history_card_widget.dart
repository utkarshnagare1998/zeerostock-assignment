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

  const CustomLeaveHistoryCardWidget({
    super.key,
    required this.title,
    required this.days,
    required this.dateRange,
    required this.status,
    this.reason = '',
    required this.index,
    this.leaveRequest,
  });

  @override
  Widget build(BuildContext context) {
    // Get reference to the controller
    Get.find<LeaveController>();
    
    return Padding(
              padding: const EdgeInsets.only(bottom: 10),
      child: GetBuilder<LeaveController>(
        id: LeaveController.leaveHistoryCardKey,
        builder: (controller) {
          final bool isExpanded = controller.isCardExpanded(index);
          
          return GestureDetector(
            onTap: () {
              controller.toggleCardExpansion(index);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.bottomBarBackColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: AppTextStyle.mediumNormalText.copyWith(
                            color: AppColors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Icon(
                        isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                        color: AppColors.white,
                      ),
                    ],
                  ),
                  Text(
                    days,
                    style: AppTextStyle.mediumNormalText.copyWith(
                      color: AppColors.textGreyColor,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        dateRange,
                        style: AppTextStyle.mediumNormalText.copyWith(
                          color: AppColors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: controller.getStatusColor(status, cancelReason: leaveRequest?.cancelReason),
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Text(
                          controller.getStatusLable(status, cancelReason: leaveRequest?.cancelReason),
                          style: AppTextStyle.mediumNormalText.copyWith(
                            color: AppColors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  // Animated expandable section
                  AnimatedSize(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                    child: SizedBox(
                      height: isExpanded ? null : 0,
                      child: isExpanded
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Divider(
                                  color: AppColors.textGreyColor,
                                  height: 24,
                                ),
                                Text(
                                  'Reason:',
                                  style: AppTextStyle.mediumNormalText.copyWith(
                                    color: AppColors.textGreyColor,
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                GestureDetector(
                                  onTap: () {
                                    ReasonPopupDialog.show(
                                      context: context,
                                      title: 'Leave Reason',
                                      reason: reason,
                                    );
                                  },
                                  child: Text(
                                    reason.isNotEmpty ? reason : 'No reason provided',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyle.mediumNormalText.copyWith(
                                      color: AppColors.white,
                                      fontSize: 14,
                                      decorationColor: AppColors.white,
                                    ),
                                  ),
                                ),
                                if (leaveRequest != null &&
                                    leaveRequest!.cancelReason != null &&
                                    leaveRequest!.cancelReason!.isNotEmpty &&
                                    (leaveRequest!.status?.toLowerCase() == 'canceled' ||
                                     leaveRequest!.status?.toLowerCase() == 'pending_for_cancel' ||
                                     leaveRequest!.status?.toLowerCase() == 'pending'))
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const SizedBox(height: 12),
                                      Text(
                                        "Cancel Reason",
                                        style: AppTextStyle.mediumNormalText.copyWith(
                                          color: AppColors.textGreyColor,
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      GestureDetector(
                                        onTap: () {
                                          ReasonPopupDialog.show(
                                            context: context,
                                            title: 'Cancel Reason',
                                            reason: leaveRequest!.cancelReason!,
                                          );
                                        },
                                        child: Text(
                                          leaveRequest!.cancelReason!,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppTextStyle.mediumNormalText.copyWith(
                                            color: AppColors.white,
                                            fontSize: 14,
                                            decorationColor: AppColors.white,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                if (leaveRequest != null &&
                                    (leaveRequest!.status?.toLowerCase() == 'rejected') &&
                                    (leaveRequest!.cancelReason != null && leaveRequest!.cancelReason!.isNotEmpty))
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const SizedBox(height: 12),
                                      Text(
                                        'Rejection Reason',
                                        style: AppTextStyle.mediumNormalText.copyWith(
                                          color: AppColors.textGreyColor,
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      4.height,
                                      GestureDetector(
                                        onTap: () {
                                          ReasonPopupDialog.show(
                                            context: context,
                                            title: 'Rejection Reason',
                                            reason: leaveRequest!.cancelReason!,
                                          );
                                        },
                                        child: Text(
                                          leaveRequest!.cancelReason!,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppTextStyle.mediumNormalText.copyWith(
                                            color: AppColors.white,
                                            fontSize: 14,
                                            decorationColor: AppColors.white,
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
                                                leaveDate: leaveRequest!.dateFrom!,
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
                            )
                          : const SizedBox.shrink(),
                    ),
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