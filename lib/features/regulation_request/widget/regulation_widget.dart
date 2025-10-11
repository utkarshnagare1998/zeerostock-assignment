import 'package:flutter/material.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';

class RegulationWidget extends StatelessWidget {
  final String employeeName;
  final String? status;
  final String date;
  final String inTime;
  final String outTime;
  final String reason;
  final bool isApproved;
  final VoidCallback? onApprove;
  final VoidCallback? onReject;
  final bool showInAndOutTime;

  const RegulationWidget({
    super.key,
    required this.employeeName,
     this.status,
    required this.date,
    required this.inTime,
    required this.outTime,
    required this.reason,
    required this.isApproved,
    this.onApprove,
    this.onReject, required this.showInAndOutTime,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.bottomBarBackColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min, // Add this to constrain the Column
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  employeeName,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyle.mediumNormalText.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.white,
                  ),
                ),
              ),
              10.width,
              // Container(
              //   padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              //   decoration: BoxDecoration(
              //     color: isApproved
              //         ? AppColors.parentBgColor
              //         : AppColors.regularizationPendingColor,
              //     borderRadius: BorderRadius.circular(5),
              //   ),
              //   child: Text(
              //     status ?? "",
              //     style: AppTextStyle.mediumNormalText.copyWith(
              //       fontSize: 14,
              //       color: isApproved ? AppColors.white : AppColors.black,
              //       fontWeight: FontWeight.bold,
              //     ),
              //   ),
              // ),
            ],
          ),
          10.height,

          // Date, In, Out Row
          if(showInAndOutTime)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildTimeColumn("Date", date),
              _buildTimeColumn("In", inTime),
              _buildTimeColumn("Out", outTime),
            ],
          )
           else
            _buildTimeColumn("Date", date), 
          12.height,

          // Reason Section - single reason section only
          Text(
            "Reason",
            style: AppTextStyle.mediumNormalText.copyWith(
              fontSize: 13,
              color: Colors.grey[400],
            ),
          ),
          4.height,
          InkWell(
            onTap: () {
              showDialog(
                context: context,
                builder: (context) {
                  return AlertDialog(
                    backgroundColor: AppColors.bottomBarBackColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    title: Text(
                      'Reason',
                      style: AppTextStyle.mediumNormalText.copyWith(
                        color: AppColors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    content: SingleChildScrollView(
                      child: Text(
                        reason,
                        style: AppTextStyle.mediumNormalText.copyWith(
                          color: AppColors.white,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child:  Text('Close',style: AppTextStyle.hintStyle.copyWith(color: AppColors.redColorDark),),
                      ),
                    ],
                  );
                },
              );
            },
            child: Text(
              reason,
              style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 14,
                color: Colors.white,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          12.height,

          // Approve / Reject Buttons
          if (onApprove != null || onReject != null)
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (onReject != null)
                  _actionButton(
                    "Reject",
                    AppColors.buttonBackgroundColor,
                    AppColors.redColorDark,
                    onReject,
                  ),
                if (onReject != null) 10.width,
                if (onApprove != null)
                  _actionButton(
                    "Approve",
                    AppColors.buttonBackgroundColor,
                    AppColors.parentBgColor,
                    onApprove,
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildTimeColumn(String label, String time) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyle.mediumNormalText.copyWith(
            fontSize: 13,
            color: AppColors.textGreyColor,
          ),
        ),
        Text(
          time,
          style: AppTextStyle.mediumNormalText.copyWith(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: AppColors.parentBgColor,
          ),
        ),
      ],
    );
  }

  Widget _actionButton(String text, Color bgColor, Color textColor, VoidCallback? onPressed) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: bgColor,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      child: Row(
        children: [
          Text(
            text,
            style: AppTextStyle.mediumNormalText.copyWith(
              color: textColor,
              fontWeight: FontWeight.bold,
            ),
          ),
          5.width,
          // Icon(
          //   Icons.arrow_forward,
          //   color: textColor,
          //   size: 16,
          // ),
        ],
      ),
    );
  }
}