import 'package:flutter/material.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';

class RegulationWidget extends StatelessWidget {
  final String employeeName;
  final String status;
  final String date;
  final String inTime;
  final String outTime;
  final String reason;
  final bool isApproved;
  final VoidCallback? onApprove;
  final VoidCallback? onReject;

  const RegulationWidget({
    Key? key,
    required this.employeeName,
    required this.status,
    required this.date,
    required this.inTime,
    required this.outTime,
    required this.reason,
    required this.isApproved,
    this.onApprove,
    this.onReject,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.bottomBarBackColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Employee Name & Status
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                flex: 3,
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          employeeName,
                          style: AppTextStyle.mediumNormalText.copyWith(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.white),
                        ),
                        10.width,
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: isApproved ? AppColors.parentBgColor : AppColors.regularizationPendingColor,
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Text(
                            status,
                            style: AppTextStyle.mediumNormalText.copyWith(
                                fontSize: 14,
                                color:isApproved? AppColors.white : AppColors.black,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                    10.height,
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Date",
                              style: AppTextStyle.mediumNormalText.copyWith(
                                  fontSize: 13, color: AppColors.textGreyColor),
                            ),
                            Text(
                              date,
                              style: AppTextStyle.mediumNormalText.copyWith(
                                  fontSize: 14  ,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.parentBgColor),
                            ),
                          ],
                        ),
                        _buildTimeColumn("In", inTime),
                        _buildTimeColumn("Out", outTime),
                      ],
                    ),
                  ],
                ),
              ),
              20.width,
             isApproved == false ?
                Expanded(
                  flex: 2,
                  child: Column(
                    children: [
                      _actionButton("Reject", AppColors.buttonBackgroundColor, AppColors.redColorDark, onReject,),
                      const SizedBox(width: 10),
                      _actionButton("Approve", AppColors.buttonBackgroundColor, AppColors.parentBgColor,onApprove),
                    ],
                  ),
                ) : SizedBox.shrink(),
            ],
          ),
          10.height,

 
          10.height,

          // Reason
          Text(
            "Reason",
            style: AppTextStyle.mediumNormalText
                .copyWith(fontSize: 12, color: Colors.grey[500]),
          ),
          Text(
            reason,
            style: AppTextStyle.mediumNormalText
                .copyWith(fontSize: 14, color: Colors.white),
          ),
        ],
      ),
    );
  }

  // Widget for displaying time columns
  Widget _buildTimeColumn(String label, String time) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyle.mediumNormalText
              .copyWith(fontSize: 13, color: AppColors.textGreyColor),
        ),
        Text(
          time,
          style: AppTextStyle.mediumNormalText.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: AppColors.parentBgColor),
        ),
      ],
    );
  }

  // Approve/Reject Buttons
  Widget _actionButton(String text, Color color,Color buttonTextColor, VoidCallback? onPressed) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      child: Row(
        children: [
          Text(text,
              style: AppTextStyle.mediumNormalText
                  .copyWith(color:buttonTextColor, fontWeight: FontWeight.bold)),
          5.width,
          Icon(Icons.arrow_forward, color: buttonTextColor, size: 16),
        ],
      ),
    );
  }
}
