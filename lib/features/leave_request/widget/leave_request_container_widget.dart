import 'package:flutter/material.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';
import '../model/leave_approve_reject_model.dart';
import '../../leave/widget/reason_popup_dialog.dart';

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
  final String approvedBy;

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
    required this.approvedBy,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 5),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.bottomBarBackColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          firstname,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyle.largeHeader.copyWith(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          lastname,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyle.largeHeader.copyWith(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        10.height,
                        Text(
                          "From Date",
                          style: AppTextStyle.largeHeader.copyWith(
                            color: AppColors.textGreyColor,
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          fromDate,
                          style: AppTextStyle.largeHeader.copyWith(
                            color: AppColors.parentBgColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  10.width,
                  Expanded(
                    flex: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildStatusWidget(),
                        20.height,
                        Text(
                          "To Date",
                          style: AppTextStyle.largeHeader.copyWith(
                            color: AppColors.textGreyColor,
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          toDate,
                          style: AppTextStyle.largeHeader.copyWith(
                            color: AppColors.parentBgColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  10.width,
                  SizedBox(
                    width: constraints.maxWidth * 0.3,
                    child: _buildActionButtons(context),
                  ),
                ],
              ),
              10.height,
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Leave Type",
                          style: AppTextStyle.largeHeader.copyWith(
                            color: AppColors.textGreyColor,
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          leaveType,
                          style: AppTextStyle.largeHeader.copyWith(
                            color: AppColors.orangeColor,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "No of Days",
                          style: AppTextStyle.largeHeader.copyWith(
                            color: AppColors.textGreyColor,
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          noOfDays,
                          style: AppTextStyle.largeHeader.copyWith(
                            color: AppColors.orangeColor,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: constraints.maxWidth * 0.3,
                  )
                ],
              ),
              10.height,
              Text(
                "Reason",
                style: AppTextStyle.largeHeader
                    .copyWith(color: AppColors.textGreyColor, fontSize: 13),
              ),
              GestureDetector(
                onTap: () {
                  ReasonPopupDialog.show(
                    context: context,
                    title: 'Leave Reason',
                    reason: reason,
                  );
                },
                child: Text(
                  reason,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyle.largeHeader.copyWith(
                    color: Colors.white,
                    fontSize: 16,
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
                      style: AppTextStyle.largeHeader
                          .copyWith(color: AppColors.textGreyColor, fontSize: 13),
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
                        style: AppTextStyle.largeHeader.copyWith(
                          color: Colors.white,
                          fontSize: 16,
                          decorationColor: AppColors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              10.height,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Approved By",
                    style: AppTextStyle.largeHeader
                        .copyWith(color: AppColors.textGreyColor, fontSize: 13),
                  ),
                  Text(
                    approvedBy ?? '---',
                    style: AppTextStyle.largeHeader.copyWith(
                      color: AppColors.parentBgColor,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          );
        },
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
        // Check if it's a cancellation request
        if (leaveRequest?.cancelReason != null &&
            leaveRequest!.cancelReason!.isNotEmpty) {
          statusColor = AppColors.orangeColor;
          statusText = "Pending Cancel";
        } else {
          statusColor = AppColors.regularizationPendingColor;
          statusText = "Pending";
        }
        break;
      case 'rejected':
        statusColor = AppColors.redColorDark;
        statusText = "Rejected";
        break;
      case 'pending_for_cancel':
        statusColor = Colors.amber;
        statusText = "Pending Cancel";
        break;
      case 'canceled':
        statusColor = Colors.grey;
        statusText = "Canceled";
        break;
      default:
        statusColor = AppColors.regularizationPendingColor;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: statusColor,
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(
        statusText,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTextStyle.largeHeader.copyWith(
          color: Colors.white,
          fontSize: 14,
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    if (status.toLowerCase() == 'canceled') {
      return const SizedBox.shrink();
    }

    if (showCancelIcon) {
    // Show cancel icon for pending_for_cancel status
      return IconButton(
        padding:const EdgeInsets.only(bottom: 20),
        onPressed: onCancelIconPressed,
        icon: const Icon(
          Icons.cancel,
          color: AppColors.redColorDark,
          size: 28,
        ),
        tooltip: 'Cancel Leave Request',
      );
    } else if (showApprovalButtons) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _actionButton(
            "Reject",
            AppColors.backgroundColor,
            AppColors.redColorDark,
            onReject,
            context,
          ),
          10.height,
          ElevatedButton(
                  onPressed: onApprove,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  child:Text("Approve", style:  AppTextStyle.largeHeader.copyWith(fontSize: 12,color: AppColors.white)),
                ),
        ],
      );
    } else if (showCancelButton) {
      return _actionButton(
        "Cancel",
        AppColors.backgroundColor,
        AppColors.redColorDark,
        onCancel,
          context);
    }

    return const SizedBox.shrink();
  }

  Widget _actionButton(String text, Color color, Color buttonTextColor,
      VoidCallback? onPressed, BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        backgroundColor: AppColors.backgroundColor,
        foregroundColor: buttonTextColor,
        side: BorderSide(color: buttonTextColor, ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        minimumSize: const Size(60, 32), 
        tapTargetSize: MaterialTapTargetSize.shrinkWrap, 
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      child: Text(
        text,
        style: AppTextStyle.largeHeader.copyWith(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: buttonTextColor,
        ),
      ),
    );
  }
}