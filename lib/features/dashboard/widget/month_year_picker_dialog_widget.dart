import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/features/dashboard/controller/calendar_controller.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/constants/app_strings.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';

class MonthYearPickerDialog extends StatelessWidget {
  final DateTime initialDate;
  final CalendarController controller = Get.find<CalendarController>();

  MonthYearPickerDialog({
    super.key,
    required this.initialDate,
  }) {
    controller.init(initialDate);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.backgroundColor,
      title: Text(
        AppStrings.selectMonthYearText,
        style: AppTextStyle.mediumNormalText
            .copyWith(color: AppColors.whiteColor, fontSize: 20),
      ),
      content: SizedBox(
        width: 300,
        height: 300,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildYearPicker(),
            const SizedBox(height: 20),
            _buildMonthGrid(),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(
            'Cancel',
            style: AppTextStyle.mediumNormalText
                .copyWith(color: AppColors.whiteColor),
          ),
        ),
        TextButton(
          onPressed: () {
            Navigator.of(context).pop(controller.getSelectedDate());
          },
          child: Text(
            'OK',
            style: AppTextStyle.mediumNormalText
                .copyWith(color: AppColors.whiteColor),
          ),
        ),
      ],
    );
  }

  Widget _buildYearPicker() {
    return GetBuilder<CalendarController>(
        id: controller.monthYearPickerKey,
        builder: (controller) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_ios),
                onPressed: controller.decrementYear,
              ),
              Text(
                '${controller.currentYear}',
                style: AppTextStyle.mediumHeader.copyWith(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.white,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.arrow_forward_ios),
                onPressed: controller.incrementYear,
              ),
            ],
          );
        });
  }

  Widget _buildMonthGrid() {
    return GetBuilder<CalendarController>(
        id: controller.monthYearPickerKey,
        builder: (controller) {
          return Expanded(
            child: GridView.builder(
              shrinkWrap: true,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                childAspectRatio: 2,
              ),
              itemCount: 12,
              itemBuilder: (context, index) {
                final month = index + 1;
                final isSelected = month == controller.currentMonth;

                return InkWell(
                  onTap: () => controller.selectMonth(month),
                  child: Container(
                    margin: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.parentBgColor : null,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.parentBgColor
                            : AppColors.textGreyColor,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        controller.months[index].substring(0, 3),
                        style: AppTextStyle.mediumNormalText.copyWith(
                          color: AppColors.whiteColor,
                          fontWeight: isSelected ? FontWeight.bold : null,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        });
  }
}
