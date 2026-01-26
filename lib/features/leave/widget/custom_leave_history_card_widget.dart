import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';
import '../controller/leave_controller.dart';
import '../model/leave_request_response_model.dart';
import 'enhanced_cancel_reason_sheet.dart';

class CustomLeaveHistoryCardWidget extends StatelessWidget {
  final String title, days, dateRange, status;
  final String reason;
  final int index;
  final LeaveRequest? leaveRequest;
  final bool isReasonExpanded;
  final bool isCancelExpanded;
  final bool isExpanded;
  final VoidCallback onToggleReason;
  final VoidCallback onToggleCancel;
  final VoidCallback? onCardTap;

  const CustomLeaveHistoryCardWidget({
    super.key,
    required this.title,
    required this.days,
    required this.dateRange,
    required this.status,
    this.reason = '',
    required this.index,
    this.leaveRequest,
    required this.isReasonExpanded,
    required this.isCancelExpanded,
    required this.isExpanded,
    required this.onToggleReason,
    required this.onToggleCancel,
    this.onCardTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GetBuilder<LeaveController>(
        builder: (controller) {
          final String displayReason =
              (leaveRequest?.leaveReason?.trim().isNotEmpty ?? false)
                  ? leaveRequest!.leaveReason!.trim()
                  : reason;

          return GestureDetector(
            onTap: onCardTap ?? onToggleReason,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.bottomBarBackColor,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: controller.getStatusColor(status,
                      cancelReason: leaveRequest?.cancelReason),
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
                      if (status.toLowerCase() == 'pending' &&
                          leaveRequest != null &&
                          (leaveRequest!.cancelReason == null ||
                              leaveRequest!.cancelReason!.isEmpty))
                        Row(
                          children: [
                            GestureDetector(
                              onTap: () {
                                controller.editLeaveRequest(leaveRequest!);
                              },
                              child: Container(
                                padding: const EdgeInsets.all(5),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: AppColors.textGreyColor,
                                    width: 1,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.edit,
                                  color: AppColors.textGreyColor,
                                  size: 16,
                                ),
                              ),
                            ),
                            8.width,
                            GestureDetector(
                              onTap: () {
                                controller.showDeleteConfirmationDialog(
                                  context, 
                                  leaveRequest!.id!
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.all(5),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: AppColors.redColor,
                                    width: 1,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.delete,
                                  color: AppColors.redColor,
                                  size: 16,
                                ),
                              ),
                            ),
                            8.width,
                          ],
                        ),
                      if (leaveRequest != null &&
                          leaveRequest!.cancelReason != null &&
                          leaveRequest!.cancelReason!.isNotEmpty &&
                          (leaveRequest!.status?.toLowerCase() ==
                                  'pending_for_cancel' ||
                              leaveRequest!.status?.toLowerCase() == 'pending'))
                        Row(
                          children: [
                            GestureDetector(
                              onTap: () {
                                controller.editLeaveRequest(leaveRequest!);
                              },
                              child: Container(
                                padding: const EdgeInsets.all(5),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: AppColors.textGreyColor,
                                    width: 1,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.edit,
                                  color: AppColors.textGreyColor,
                                  size: 16,
                                ),
                              ),
                            ),
                            8.width,
                          ],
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
                          (leaveRequest!.status?.toLowerCase() == 'cancelled' ||
               leaveRequest!.status?.toLowerCase() == 'pending_for_cancel' &&
                           leaveRequest!.status?.toLowerCase() == 'pending'||
                              leaveRequest!.status?.toLowerCase() == 'rejected'))
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8.0),
                          child: GestureDetector(
                            onTap: onToggleCancel,
                            child: AnimatedCrossFade(
                              duration: const Duration(milliseconds: 300),
      crossFadeState:
          isCancelExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                              firstChild: RichText(
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                text: TextSpan(
                                  children: [
                                    TextSpan(
                                      text: "Cancel Reason: ",
              style: AppTextStyle.mediumNormalText.copyWith(
                                        color: AppColors.textGreyColor,
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    TextSpan(
                                      text: leaveRequest!.cancelReason!,
              style: AppTextStyle.mediumNormalText.copyWith(
                                        color: AppColors.white,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              secondChild: RichText(
                                text: TextSpan(
                                  children: [
                                    TextSpan(
                                      text: "Cancel Reason: ",
              style: AppTextStyle.mediumNormalText.copyWith(
                                        color: AppColors.textGreyColor,
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    TextSpan(
                                      text: leaveRequest!.cancelReason!,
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
                        ),

                      GestureDetector(
                        onTap: onToggleReason,
                        child: AnimatedCrossFade(
                          duration: const Duration(milliseconds: 300),
                          crossFadeState: isReasonExpanded
                              ? CrossFadeState.showSecond
                              : CrossFadeState.showFirst,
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
                text: displayReason.isNotEmpty ? displayReason : 'No reason provided',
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
                text: displayReason.isNotEmpty ? displayReason : 'No reason provided',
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
                                          text: displayReason.isNotEmpty
                                              ? displayReason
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
                                          text: displayReason.isNotEmpty
                                              ? displayReason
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
                      10.height,
                      if (leaveRequest != null &&
                          controller.shouldShowCancelButton(leaveRequest!))
                        Align(
                          alignment: Alignment.bottomRight,
                          child: ElevatedButton.icon(
                            onPressed: () {
                              if (leaveRequest == null) return;
                              final DateTime? from = leaveRequest!.leaveFrom ?? leaveRequest!.leaveTill;
                              final DateTime? till = leaveRequest!.leaveTill ?? leaveRequest!.leaveFrom ?? from;
                              if (from == null || till == null) {
                                return;
                              }
                              EnhancedCancelReasonSheet.showCancelSheet(
                                leaveType: leaveRequest!.leaveType ?? "Leave",
                                leaveDate: from,
                                leaveFrom: from,
                                leaveTill: till,
                                addCallBack: (reason) async {
                                  if (reason.isNotEmpty && leaveRequest!.id != null) {
                                    await controller.cancelLeave(
                                      leaveRequest!.id!,
                                      reason,
                                      leaveRequest: leaveRequest,
                                    );
                                  }
                                },
                              );
                            },
                            icon: const Icon(Icons.cancel, size: 16),
                            label: const Text('Cancel Leave'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.redColorDark,
                              foregroundColor: AppColors.white,
                              padding: const EdgeInsets.symmetric(
                                  vertical: 10, horizontal: 12),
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
            ),
          );
        },
      ),
    );
  }


}