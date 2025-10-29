import 'package:flutter/material.dart';
import 'package:get/get.dart';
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

  const DatePickerField({
    super.key,
    required this.id,
    required this.hint,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final ProfileController profileController = Get.find<ProfileController>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
          decoration: BoxDecoration(
            color: const Color(0xFF383A40),
            borderRadius: BorderRadius.circular(8),
          ),
          child: GetBuilder<LeaveController>(
            id: id,
            builder: (_) {
              DateTime? date =
                  id == 'startDate' ? controller.startDate : controller.endDate;

              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    date != null
                        ? DateTimeConversion.formatDateTime(date)
                        : hint,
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
                  20.width,
                  IconButton(
                      icon: const Icon(Icons.calendar_today,
                          color: AppColors.textGreyColor),
                      onPressed: () async {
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

                        DateTime initialDate = date ?? DateTime.now();

                        DateTime effectiveFirstDate = firstSelectableDate;
                        DateTime effectiveLastDate = DateTime(2030);

                        final DateTime? startDate = controller.startDate;
                        final bool isEndDatePicker = id == 'endDate';

                        final DateTime? picked = await showDatePicker(
                          context: context,
                          initialDate: initialDate,
                          firstDate: effectiveFirstDate,
                          lastDate: effectiveLastDate,
                          selectableDayPredicate: (day) {
                            if (joiningDate != null) {
                              final d = DateTime(day.year, day.month, day.day);
                              final j = DateTime(joiningDate.year,
                                  joiningDate.month, joiningDate.day);
                              if (d.isBefore(j)) return false;
                            }

                            if (isEndDatePicker && startDate != null) {
                              final dayDate =
                                  DateTime(day.year, day.month, day.day);
                              final startDateOnly = DateTime(startDate.year,
                                  startDate.month, startDate.day);
                              if (dayDate.isBefore(startDateOnly)) {
                                return false;
                              }
                            }

                            final now = DateTime.now();
                            final dayDate =
                                DateTime(day.year, day.month, day.day);

                            final dayMonth = DateTime(day.year, day.month);
                            final currentMonth = DateTime(now.year, now.month);
                            if (dayMonth.isAfter(currentMonth)) {
                              return true;
                            }
                            final isCurrentMonth =
                                day.year == now.year && day.month == now.month;
                            final isPreviousMonth = (day.year == now.year &&
                                    day.month == now.month - 1) ||
                                (now.month == 1 &&
                                    day.year == now.year - 1 &&
                                    day.month == 12);

                            if (isCurrentMonth || isPreviousMonth) {
                              return true;
                            }
                            return false;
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
              );
            },
          ),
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
