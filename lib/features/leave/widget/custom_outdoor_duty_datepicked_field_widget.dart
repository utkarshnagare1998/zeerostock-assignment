import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';
import '../controller/leave_controller.dart';

class CustomOutdoorDutyDatePickerField extends StatelessWidget {
  final String id;
  final String hint;
  final LeaveController controller;
  final bool disabled;

  const CustomOutdoorDutyDatePickerField({
    super.key,
    required this.id,
    required this.hint,
    required this.controller,
    this.disabled = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GetBuilder<LeaveController>(
          id: LeaveController.outdoorDutyFormKey,
          builder: (_) {
            DateTime? date =
                id == 'startDate' ? controller.outdoorDutyStartDate : controller.outdoorDutyEndDate;
            String errorText = id == 'startDate'
                ? controller.outdoorDutyStartDateError
                : controller.outdoorDutyEndDateError;

            return InkWell(
              onTap: disabled ? null : () => controller.selectOutdoorDutyDate(context, id == 'startDate'),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: errorText.isNotEmpty
                        ? AppColors.redColor
                        : AppColors.textGreyColor.withValues(alpha: 0.4),
                    width: 1.5,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      date != null ? DateFormat('dd/MM/yyyy').format(date) : hint,
                      style: date == null
                          ? AppTextStyle.hintStyle.copyWith(
                              color: AppColors.textGreyColor,
                            )
                          : AppTextStyle.mediumNormalText.copyWith(
                              color: AppColors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                    ),
                    const Icon(Icons.calendar_today, color: AppColors.textGreyColor),
                  ],
                ),
              ),
            );
          },
        ),
        GetBuilder<LeaveController>(
          id: LeaveController.outdoorDutyFormKey,
          builder: (_) {
            String errorText = id == 'startDate'
                ? controller.outdoorDutyStartDateError
                : controller.outdoorDutyEndDateError;

            return errorText.isNotEmpty
                ? Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      errorText,
                      style: AppTextStyle.hintStyle.copyWith(
                        color: AppColors.redColor,
                        fontSize: 14,
                      ),
                    ),
                  )
                : const SizedBox.shrink();
          },
        ),
      ],
    );
  }
}
