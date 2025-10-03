import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/features/profile/controller/profile_controller.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/date_conversion.dart';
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
                        final DateTime initialDate = date ?? DateTime.now();

                        final DateTime? picked = await showDatePicker(
                          context: context,
                          initialDate: initialDate.isBefore(firstSelectableDate)
                              ? firstSelectableDate
                              : initialDate,
                          firstDate: firstSelectableDate,
                          lastDate: DateTime(2030),
                          selectableDayPredicate: (day) {
                            if (joiningDate != null &&
                                DateTime(day.year, day.month, day.day).isBefore(
                                    DateTime(joiningDate.year,
                                        joiningDate.month, joiningDate.day))) {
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
                              dialogTheme:const  DialogThemeData(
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
