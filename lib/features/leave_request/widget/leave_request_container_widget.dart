import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/features/leave_request/controller/leave_request_controller.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';
import '../model/leave_approve_reject_model.dart';

class LeaveRequestContainerWidget extends StatelessWidget {
  final String firstname;
  final String lastname;
  final String leaveType;
  final String fromDate;
  final String toDate;
  final String reason;
  final bool showApprovalButtons;
  final bool isApproved;
  final VoidCallback? onApprove;
  final VoidCallback? onReject;
  final String status;
  final String noOfDays;
  final LeaveRequest? leaveRequest;
  final VoidCallback? onCancel;
  final bool showCancelButton;
  final bool showCancelIcon;
  final VoidCallback? onCancelIconPressed;
  // final String? approvedBy;
  final int index;
  final bool isReasonExpanded;
  final bool isCancelExpanded;
  final bool isLeaveTypeExpanded;
  final VoidCallback onToggleReason;
  final VoidCallback onToggleCancel;
  final VoidCallback onToggleLeaveType;
  final bool showSelection;
  final bool isSelected;
  final ValueChanged<bool?>? onSelectionChanged;

  final VoidCallback? onViewAttachment;
  final bool showViewButton;
  const LeaveRequestContainerWidget({
    super.key,
    required this.leaveType,
    required this.fromDate,
    required this.toDate,
    required this.reason,
    this.onApprove,
    this.onReject,
    this.showApprovalButtons = true,
    this.isApproved = false,
    required this.firstname,
    required this.lastname,
    required this.status,
    required this.noOfDays,
    this.leaveRequest,
    this.onCancel,
    this.showCancelButton = false,
    this.showCancelIcon = false,
    this.onCancelIconPressed,
    //  this.approvedBy,
    required this.index,
    required this.isReasonExpanded,
    required this.isCancelExpanded,
    required this.isLeaveTypeExpanded,
    required this.onToggleReason,
    required this.onToggleCancel,
    required this.onToggleLeaveType,
    this.showSelection = false,
    this.isSelected = false,
    this.onSelectionChanged,
    this.onViewAttachment,
    this.showViewButton = false,
    this.onTap,
    this.showWorkflowIndicator = false,
  });

  final VoidCallback? onTap;
  final bool showWorkflowIndicator;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.bottomBarBackColor,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: showSelection && isSelected
                ? Border.all(color: AppColors.parentBgColor, width: 2)
                : null,
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                Row(
                  children: [
                    if (showSelection) ...[
                      GestureDetector(
                        onTap: () => onSelectionChanged?.call(!isSelected),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          curve: Curves.easeInOut,
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: isSelected ? AppColors.parentBgColor : Colors.transparent,
                            border: Border.all(
                              color: isSelected ? AppColors.parentBgColor : Colors.grey.shade600,
                              width: 2,
                            ),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: isSelected
                              ? Icon(
                                  Icons.check_rounded,
                                  size: 16,
                                  color: Colors.white,
                                )
                              : null,
                        ),
                      ),
                      10.width,
                    ],
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        child: Text(
                          "$firstname $lastname",
                          style: AppTextStyle.largeHeader.copyWith(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    if (showWorkflowIndicator)
                      Padding(
                        padding: const EdgeInsets.only(left: 8.0),
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: AppColors.parentBgColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.parentBgColor.withOpacity(0.3)),
                          ),
                          child: const Icon(
                            Icons.account_tree_outlined,
                            color: AppColors.parentBgColor,
                            size: 18,
                          ),
                        ),
                      ),
                  ],
                ),
                Row(
                  children: [
                    Expanded(
                      child: _buildLabeledText("Leave from", fromDate, AppColors.parentBgColor),
                    ),
                    16.width,
                    Expanded(
                      child: _buildLabeledText("Leave till", toDate, AppColors.parentBgColor),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: onToggleLeaveType,
                        child: RichText(
                          maxLines: isLeaveTypeExpanded ? null : 1,
                          overflow: isLeaveTypeExpanded ? TextOverflow.visible : TextOverflow.ellipsis,
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: "Leave Type: ",
                                style: AppTextStyle.largeHeader.copyWith(
                                  color: AppColors.textGreyColor,
                                  fontSize: 13,
                                ),
                              ),
                              TextSpan(
                                text: leaveType,
                                style: AppTextStyle.largeHeader.copyWith(
                                  color: AppColors.orangeColor,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    16.width,
                    Expanded(
                      child: _buildLabeledText("No of Days", noOfDays, AppColors.orangeColor),
                    ),
                  ],
                ),

                // _buildLabeledText("Approved By", approvedBy??"", AppColors.parentBgColor),

                if (leaveRequest != null &&
                    leaveRequest!.cancelReason != null &&
                    leaveRequest!.cancelReason!.isNotEmpty)
                    // (leaveRequest!.status?.toLowerCase() == 'canceled' ||
                    //       leaveRequest!.status?.toLowerCase() == 'cancelled' ||
                    //       leaveRequest!.status?.toLowerCase() == 'pending_for_cancel' ||
                    //       leaveRequest!.status?.toLowerCase() == 'pending'))

                  GestureDetector(
                    onTap: onToggleCancel,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 6.0, top: 6.0),
                      child: RichText(
                        maxLines: isCancelExpanded ? null : 1,
                        overflow: isCancelExpanded ? TextOverflow.visible : TextOverflow.ellipsis,
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: "Cancel Reason: ",
                              style: AppTextStyle.largeHeader.copyWith(
                                color: AppColors.textGreyColor, 
                                fontSize: 13,
                              ),
                            ),
                            TextSpan(
                              text: leaveRequest!.cancelReason!,
                              style: AppTextStyle.largeHeader.copyWith(
                                color: Colors.white, 
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                GestureDetector(
                  onTap: onToggleReason,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 2.0, bottom: 2.0),
                    child: RichText(
                      maxLines: isReasonExpanded ? null : 1,
                      overflow: isReasonExpanded ? TextOverflow.visible : TextOverflow.ellipsis,
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: "Reason: ",
                            style: AppTextStyle.largeHeader.copyWith(
                              color: AppColors.textGreyColor,
                              fontSize: 13,
                            ),
                          ),
                          TextSpan(
                            text: reason.isNotEmpty ? reason : 'No reason provided',
                            style: AppTextStyle.largeHeader.copyWith(
                              color: Colors.white, 
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                10.height,

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Align(alignment: Alignment.centerLeft, child: _buildStatusWidget()),
                    Align(alignment: Alignment.centerRight, child: Row(
                      children: [
                        if (showViewButton && onViewAttachment != null)
                          Row(
                            children: [
                              ElevatedButton.icon(
                                onPressed: onViewAttachment,
                                label: Text(
                                  'View',
                                  style: AppTextStyle.largeHeader.copyWith(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.parentBgColor,
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  minimumSize: Size.zero,
                                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        8.width,
                        _buildActionButtons(context),
                      ],
                    )),
                  ],
                ),
            ],
          );
        },
      ),
        ),
      ),
    );
  }

  Widget _buildLabeledText(String label, String value, Color valueColor,
      {int maxLines = 1, bool ellipsis = true}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "$label: ",
            style: AppTextStyle.largeHeader.copyWith(
              color: AppColors.textGreyColor,
              fontSize: 13,
            ),
          ),
          Expanded(
            child: Text(
              value,
              overflow: ellipsis ? TextOverflow.ellipsis : TextOverflow.visible,
              maxLines: maxLines,
              style: AppTextStyle.largeHeader.copyWith(
                color: valueColor,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusWidget() {
    Color statusColor;
    String statusText = status;

    switch (status.toLowerCase()) {
      case 'approved':
        statusColor = AppColors.parentBgColor;
        statusText = "Approved";
        break;
      case 'pending':
        statusColor = AppColors.orangeColor;
        statusText = "Pending";
        break;
      case 'rejected':
        statusColor = AppColors.redColorDark;
        statusText = "Rejected";
        break;
      case 'pending_for_cancel':
        statusColor = AppColors.orangeColor;
        statusText = "Pending";
        break;
      case 'canceled':
        statusColor = Colors.grey;
        statusText = "Canceled";
        break;
      case 'cancelled':
        statusColor = Colors.grey;
        statusText = "Cancelled";
        break;
      default:
        statusColor = AppColors.regularizationPendingColor;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: statusColor, width: 1),
      ),
      child: Text(
        statusText.toUpperCase(),
        style: AppTextStyle.smallNormalText.copyWith(
          color: statusColor,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    if (status.toLowerCase() == 'canceled' || status.toLowerCase() == 'cancelled') {
      return const SizedBox.shrink();
    }
     bool hideApproveButton =
    leaveRequest?.cancelReason != null &&
    leaveRequest!.cancelReason!.isNotEmpty;


    if (showCancelIcon) {
      if (hideApproveButton) {
          return const SizedBox.shrink(); 
        }

       return  ElevatedButton(
            onPressed: onCancelIconPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              "Approve",
              style: AppTextStyle.largeHeader.copyWith(
                fontSize: 12,
                color: AppColors.white,
              ),
            ),
          );
      // OutlinedButton(
      //   onPressed: onCancelIconPressed,
      //   style: OutlinedButton.styleFrom(
      //     backgroundColor: AppColors.redColorDark,
      //     foregroundColor: AppColors.redColorDark,
      //     side: BorderSide(color: AppColors.redColorDark),
      //     padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      //     minimumSize: const Size(60, 32),
      //     tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      //     shape: RoundedRectangleBorder(
      //       borderRadius: BorderRadius.circular(8),
      //     ),
      //   ),
      //   child: Text(
      //     "Cancel",
      //     style: AppTextStyle.largeHeader.copyWith(
      //       fontSize: 12,
      //       fontWeight: FontWeight.bold,
      //       color: AppColors.white,
      //     ),
      //   ),
      // );
    } else if (showApprovalButtons) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          _actionButton(
            "Reject",
            AppColors.redColorDark,
            AppColors.redColorDark,
            onReject,
            context,
          ),
          10.width,
          ElevatedButton(
            onPressed: onApprove,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              "Approve",
              style: AppTextStyle.largeHeader.copyWith(
                fontSize: 12,
                color: AppColors.white,
              ),
            ),
          ),
        ],
      );
    } else if (showCancelButton) {
      return _actionButton(
        "Cancel",
        AppColors.redColorDark,
        AppColors.redColorDark,
        onCancel,
        context,
      );
    }

    return const SizedBox.shrink();
  }

  Widget _actionButton(
    String text,
    Color color,
    Color buttonTextColor,
    VoidCallback? onPressed,
    BuildContext context,
  ) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: color,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      child: Text(
        text,
        style: AppTextStyle.largeHeader.copyWith(
          fontSize: 12,
          color: AppColors.white,
        ),
      ),
    );
  }
}