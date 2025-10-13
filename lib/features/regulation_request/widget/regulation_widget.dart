import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/features/regulation_request/controller/regulation_controller.dart';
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
  final int index;
  final bool isExpanded;
final VoidCallback onToggle;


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
    this.onReject,
    required this.showInAndOutTime,
    required this.index, required this.isExpanded, required this.onToggle,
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                employeeName,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyle.mediumNormalText.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.white,
                ),
              ),
              _buildTimeColumn("Date", date),

            ],
          ),
          10.height,

          // Date, In, Out Row
          if (showInAndOutTime)
           
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    // _buildTimeColumn("Date", date),
                    Expanded(child: _buildTimeColumn("In", inTime)),
                    _buildTimeColumn("Out", outTime),
                                              14.width,

                  ],
                )
                    else
            _buildTimeColumn("Date", date),
                10.height,

      

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Reason: ",
                style: AppTextStyle.mediumNormalText.copyWith(
                  fontSize: 13,
                  color: Colors.grey[400],
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: 
                  

                     GestureDetector(
                     onTap: onToggle,
                      child: AnimatedCrossFade(
                        firstChild: Text(
                          reason.isNotEmpty ? reason : 'No reason provided',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyle.mediumNormalText.copyWith(
                            fontSize: 14,
                            color: Colors.white,
                          ),
                        ),
                        secondChild: Text(
                          reason.isNotEmpty ? reason : 'No reason provided',
                          style: AppTextStyle.mediumNormalText.copyWith(
                            fontSize: 14,
                            color: Colors.white,
                          ),
                        ),
                        crossFadeState: isExpanded
                            ? CrossFadeState.showSecond
                            : CrossFadeState.showFirst,
                        duration: const Duration(milliseconds: 300),
                      ),
                    ),
                 
              ),
            ],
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


                  ElevatedButton(
                    onPressed: onApprove,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                    ),
                    child: Text("Approve",
                        style: AppTextStyle.largeHeader
                            .copyWith(fontSize: 12, color: AppColors.white)),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildTimeColumn(String label, String time) {
    return Row(
      children: [
        Text(
          '$label: ',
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
  Widget _actionButton(
    String text,
    Color color,
    Color buttonTextColor,
    VoidCallback? onPressed,
  ) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        backgroundColor: AppColors.backgroundColor,
        foregroundColor: buttonTextColor,
        side: BorderSide(
          color: buttonTextColor,
        ),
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