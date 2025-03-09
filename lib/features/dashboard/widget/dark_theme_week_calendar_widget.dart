
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';
import '../controller/calendar_controller.dart';

class DarkThemeWeekCalendarWidget extends StatelessWidget {
  final CalendarController controller = Get.put(CalendarController());

  DarkThemeWeekCalendarWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: const BoxDecoration(
          color: AppColors.bottomBarBackColor,
          borderRadius: BorderRadius.all(Radius.circular(16))),
      child: Column(
        children: [
          _buildHeader(),
          _buildCalendarBody(),
          // _buildLegend(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return GetBuilder<CalendarController>(
        id: controller.calendarWidgetKey,
        builder: (controller) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                controller.formatHeaderDate(),
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                    onPressed: controller.previousWeek,
                  ),
                  IconButton(
                    icon: const Icon(Icons.arrow_forward_ios,
                        color: Colors.white),
                    onPressed: controller.nextWeek,
                  ),
                ],
              ),
            ],
          );
        });
  }

  Widget _buildCalendarBody() {
    return Container(
      // margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          _buildWeekdayHeader(),
          _buildDatesRow(),
        ],
      ),
    );
  }

  Widget _buildWeekdayHeader() {
    final weekdays = ['Su', 'Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa'];

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: weekdays
            .map((day) => Expanded(
                  child: Text(
                    day,
                    textAlign: TextAlign.center,
                    style: AppTextStyle.mediumNormalText.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                    ),
                  ),
                ))
            .toList(),
      ),
    );
  }

  Widget _buildDatesRow() {
    return GetBuilder<CalendarController>(
        id: controller.calendarWidgetKey,
        builder: (controller) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(7, (index) {
                final date = controller.visibleDates[index];
                final dayNumber = date.day.toString();
                final isSelected = controller.isSelected(date);
                // final isToday = controller.isToday(date);
                final shiftStatus = controller.getShiftStatus(date);
                Color textColor;
                if (isSelected) {
                  textColor = Colors.white;
                } else {
                  switch (shiftStatus) {
                    case "available":
                      textColor = const Color(0xFF4CAF50); // Green
                      break;
                    case "n/a":
                      textColor = const Color(0xFFF6921E); // Orange
                      break;
                    default:
                      textColor = Colors.white;
                  }
                }

                return Expanded(
                  child: GestureDetector(
                    onTap: () => controller.selectDate(date),
                    child: Container(
                      height: 50,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.parentBgColor
                            : AppColors.backgroundColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: Text(
                          dayNumber,
                          style: AppTextStyle.mediumNormalText.copyWith(
                            fontSize: 20,
                            fontWeight: FontWeight.w500,
                            color: textColor,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          );
        });
  }
}
