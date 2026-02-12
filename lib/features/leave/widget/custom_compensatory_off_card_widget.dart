import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/features/leave/controller/leave_controller.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';
import 'package:office_book_app/utils/date_conversion.dart';
import '../model/compensatory_off_response_model.dart';
import 'reason_popup_widget.dart';

class CustomCompensatoryOffCardWidget extends StatelessWidget {
  final CompensatoryOffData compensatoryOffData;
  final int index;
    final bool isExpanded;
final VoidCallback onToggle;

  const CustomCompensatoryOffCardWidget({
    super.key,
    required this.compensatoryOffData,
    required this.index, required this.isExpanded, required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.cardBackgroundColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _getStatusColor(),
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with date and status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                  DateTimeConversion.formatDateStringsWithIST(compensatoryOffData.date),
                    style: AppTextStyle.mediumNormalText.copyWith(
                      color: AppColors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getStatusColor().withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _getStatusColor().withOpacity(0.5),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    _getStatusText(),
                    style: AppTextStyle.smallNormalText.copyWith(
                      color: _getStatusColor(),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            if (compensatoryOffData.cancelReason != null && compensatoryOffData.cancelReason!.isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: onToggle,
                    child: AnimatedCrossFade(
                      duration: const Duration(milliseconds: 300),
                      crossFadeState: isExpanded
                          ? CrossFadeState.showSecond
                          : CrossFadeState.showFirst,
                      firstChild: RichText(
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: "Cancel Reason: ",
                              style: AppTextStyle.smallNormalText.copyWith(
                                color: AppColors.white.withOpacity(0.7),
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            TextSpan(
                              text: compensatoryOffData.cancelReason!,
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
                              style: AppTextStyle.smallNormalText.copyWith(
                                color: AppColors.white.withOpacity(0.7),
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            TextSpan(
                              text: compensatoryOffData.cancelReason!,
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
                ],
              ),

              
            if (compensatoryOffData.status?.toLowerCase() == 'approved' &&
                compensatoryOffData.validityMapping != null &&
                compensatoryOffData.validityMapping!.isNotEmpty)
              
  Row(
    children: [
      Text(
        "Valid Till: ",
        style: AppTextStyle.smallNormalText.copyWith(
          color: AppColors.white.withOpacity(0.7),
          fontSize: 12,
        ),
      ),
      Text(
        compensatoryOffData.validityMapping!.isNotEmpty &&
                compensatoryOffData
                        .validityMapping!
                        .first
                        .validTill !=
                    null
            ? DateTimeConversion.formatBackendDateWithIST(
                compensatoryOffData.validityMapping!.first.validTill.toString(),
              )
            : '--',
        style: AppTextStyle.mediumNormalText.copyWith(
          color: AppColors.white,
          fontSize: 14,
        ),
      ),
    ],
  ),

        10.height,
          // Reason
          if (compensatoryOffData.reason != null && compensatoryOffData.reason!.isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: onToggle,
                    child: AnimatedCrossFade(
                      duration: const Duration(milliseconds: 300),
                      crossFadeState: isExpanded
                          ? CrossFadeState.showSecond
                          : CrossFadeState.showFirst,
                      firstChild: RichText(
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: "Reason: ",
                              style: AppTextStyle.smallNormalText.copyWith(
                                color: AppColors.white.withOpacity(0.7),
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            TextSpan(
                              text: compensatoryOffData.reason!,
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
                              text: "Reason: ",
                              style: AppTextStyle.smallNormalText.copyWith(
                                color: AppColors.white.withOpacity(0.7),
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            TextSpan(
                              text: compensatoryOffData.reason!,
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
                 12.height,
                ],
              ),

            // Approver
          if (compensatoryOffData.approverNames != null && compensatoryOffData.approverNames!.isNotEmpty)
              Row(
                children: [
                  Expanded(
                    child: Text(
                      "Approver: ${compensatoryOffData.approverNames!.join(", ")}",
                      style: AppTextStyle.smallNormalText.copyWith(
                        color: AppColors.white.withOpacity(0.8),
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      );
  }

  Color _getStatusColor() {
    switch (compensatoryOffData.status?.toLowerCase()) {
      case 'approved':
        return AppColors.parentBgColor;
      case 'pending':
        return AppColors.orangeColor;
      case 'rejected':
        return Colors.red;
      default:
        return AppColors.textGreyColor;
    }
  }

  String _getStatusText() {
    switch (compensatoryOffData.status?.toLowerCase()) {
      case 'approved':
        return 'APPROVED';
      case 'pending':
        return 'PENDING';
      case 'rejected':
        return 'REJECTED';
      default:
        return 'UNKNOWN';
    }
  }
}
