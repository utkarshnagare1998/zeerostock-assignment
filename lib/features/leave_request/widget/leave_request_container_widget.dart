import 'package:flutter/material.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';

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
                        status.toLowerCase() == "approved"
                            ? MaterialButton(
                                color: AppColors.parentBgColor,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                onPressed: () {},
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 5, horizontal: 12),
                                  child: Text(
                                    "Approved",
                                    style: AppTextStyle.largeHeader.copyWith(
                                      color: Colors.white,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              )
                            : Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  color: AppColors.regularizationPendingColor,
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                child: Text(
                                  status,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyle.largeHeader.copyWith(
                                    color: AppColors.orangeColor,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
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
                    child: showApprovalButtons
                        ? Column(
                            children: [
                              _actionButton(
                                  "Reject",
                                  AppColors.buttonBackgroundColor,
                                  AppColors.redColorDark,
                                  onReject,
                                  context),
                              10.height,
                              _actionButton(
                                  "Approve",
                                  AppColors.buttonBackgroundColor,
                                  AppColors.parentBgColor,
                                  onApprove,
                                  context),
                            ],
                          )
                        : const SizedBox.shrink(), // <-- Show nothing if not pending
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
              Text(
                reason,
                style: AppTextStyle.largeHeader
                    .copyWith(color: Colors.white, fontSize: 16),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _actionButton(String text, Color color, Color buttonTextColor,
      VoidCallback? onPressed, BuildContext context) {
    return SizedBox(
      width: MediaQuery.of(context).size.width * 0.3,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color.withOpacity(0.9),
          elevation: 3,
          padding: const EdgeInsets.symmetric(vertical: 10),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          shadowColor: Colors.black.withOpacity(0.2),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              text,
              style: AppTextStyle.mediumNormalText.copyWith(
                color: buttonTextColor,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 5),
            Icon(Icons.arrow_forward, color: buttonTextColor, size: 16),
          ],
        ),
      ),
    );
  }
}