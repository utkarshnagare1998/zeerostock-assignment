import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:office_book_app/features/profile/controller/profile_controller.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/date_conversion.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';

import '../controller/leave_controller.dart';

class DatePickerField extends StatelessWidget {
  final String id;
  final String hint;
  final LeaveController controller;
  final bool disabled;
  final bool allowFutureDates;
  final String? displayFormat;

  const DatePickerField({
    super.key,
    required this.id,
    required this.hint,
    required this.controller,
    this.disabled = false,
    this.allowFutureDates = false,
    this.displayFormat,
  });

  @override
  Widget build(BuildContext context) {
    final ProfileController profileController = Get.find<ProfileController>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GetBuilder<LeaveController>(
          id: id,
          builder: (_) {
            DateTime? date =
                id == 'startDate' ? controller.startDate : controller.endDate;
            String errorText = id == 'startDate'
                ? controller.startDateError
                : controller.endDateError;

            String getFormattedDate(DateTime date) {
              if (displayFormat != null) {
                return DateFormat(displayFormat!).format(date);
              }
              return DateTimeConversion.formatBackendDateWithIST(date.toString());
            }

            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: errorText.isNotEmpty
                      ? AppColors.redColor
                      : AppColors.textGreyColor.withValues(alpha:0.4),
                  width: 1.5,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    date != null ? getFormattedDate(date) : hint,
                    style: date == null
                        ? AppTextStyle.hintStyle.copyWith(
                            color: disabled 
                                ? AppColors.textGreyColor.withValues(alpha:0.5)
                                : AppColors.textGreyColor,
                          )
                        : AppTextStyle.mediumNormalText.copyWith(
                            color: disabled 
                                ? AppColors.white.withValues(alpha:0.5)
                                : AppColors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                  ),
                  20.width,
                  IconButton(
                      icon: Icon(Icons.calendar_today,
                          color: disabled ? AppColors.textGreyColor.withValues(alpha:0.5) : AppColors.textGreyColor),
                    onPressed: disabled ? null : () async {
                      final String? joiningDateStr = profileController
                          .profileUserDataResponse
                          ?.user
                          ?.userMappings
                          ?.first
                          .joiningDate
                          ?.toString();

                      DateTime? joiningDate;
                        if (joiningDateStr != null &&
                            joiningDateStr.isNotEmpty) {
                        try {
                          joiningDate = DateTime.parse(joiningDateStr);
                        } catch (_) {
                          joiningDate = null;
                        }
                      }

                      final DateTime firstSelectableDate =
                          joiningDate ?? DateTime(2020);

                      final DateTime today = DateTime.now();
                      final DateTime lastSelectableDate = allowFutureDates
                          ? DateTime(today.year + 5)
                          : DateTime(today.year, today.month, today.day);

                      DateTime initialDate = date ?? DateTime.now();
                      if (!allowFutureDates && initialDate.isAfter(lastSelectableDate)) {
                        initialDate = lastSelectableDate;
                      }

                      final DateTime? startDate = controller.startDate;
                      final bool isEndDatePicker = id == 'endDate';

                      final DateTime? picked = await showDatePicker(
                        context: context,
                        initialDate: initialDate,
                        firstDate: firstSelectableDate,
                        lastDate: lastSelectableDate,
                        selectableDayPredicate: (day) {
                          if (joiningDate != null) {
                            final j = DateTime(
                                joiningDate.year, joiningDate.month, joiningDate.day);

                            if (day.isBefore(j)) {
                              return false;
                            }
                          }

                          if (isEndDatePicker && startDate != null) {
                            final startDateOnly =
                                DateTime(startDate.year, startDate.month, startDate.day);
                            if (day.isBefore(startDateOnly)) {
                              return false;
                            }
                          }

                          if (!allowFutureDates && day.isAfter(lastSelectableDate)) {
                            return false;
                          }

                          return true;
                        },
                        builder: (BuildContext context, Widget? child) {
                          return Theme(
                            data: ThemeData.dark().copyWith(
                              colorScheme: const ColorScheme.dark(
                                primary: AppColors.parentBgColor,
                                surface: AppColors.bottomBarBackColor,
                                onSurface: Colors.white,
                              ),
                              dialogTheme: const DialogThemeData(
                                backgroundColor: AppColors.backgroundColor,
                              ),
                            ),
                            child: child!,
                          );
                        },
                      );

                      if (picked != null) {
                        if (id == 'startDate') {
                          controller.setStartDate(picked);
                        } else {
                          controller.setEndDate(picked);
                        }
                      }
                      }),
                ],
              ),
            );
          },
        ),
        GetBuilder<LeaveController>(
          id: '${id}Error',
          builder: (_) {
            String errorText = id == 'startDate'
                ? controller.startDateError
                : controller.endDateError;

            return errorText.isNotEmpty
                ? Padding(
                    padding: const EdgeInsets.only(top: 8.0, left: 0),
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
