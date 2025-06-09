import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/date_conversion.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';
import '../controller/calendar_controller.dart';
import '../controller/dashboard_controller.dart';

class DarkThemeWeekCalendarWidget extends StatelessWidget {
  final CalendarController controller = Get.find<CalendarController>();
  final DashboardController calendarController =
      Get.find<DashboardController>();
  DarkThemeWeekCalendarWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: const BoxDecoration(
          color: AppColors.bottomBarBackColor,
          borderRadius: BorderRadius.all(Radius.circular(16))),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildHeader(context),
          _buildCalendarBody(),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return GetBuilder<CalendarController>(
        id: controller.calendarWidgetKey,
        builder: (controller) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => controller.showMonthYearPicker(context),
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          DateTimeConversion.formatHeaderDate(
                              controller.focusedDate),
                          style: AppTextStyle.mediumNormalText.copyWith(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                    onPressed: controller.previousWeek,
                    iconSize: 20,
                  ),
                  IconButton(
                    icon: const Icon(Icons.arrow_forward_ios,
                        color: Colors.white),
                    onPressed: controller.nextWeek,
                    iconSize: 20,
                  ),
                ],
              ),
            ],
          );
        });
  }

  Widget _buildCalendarBody() {
    return SizedBox(
      height: 95,
      child: PageView.builder(
        controller: controller.pageController,
        onPageChanged: controller.onPageChanged,
        itemBuilder: (context, pageIndex) {
          return GetBuilder<CalendarController>(
              id: controller.calendarWidgetKey,
              builder: (controller) {
                return Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildWeekdayHeader(),
                      _buildDatesRow(),
                    ],
                  ),
                );
              });
        },
      ),
    );
  }

  Widget _buildWeekdayHeader() {
    final weekdays = ['Su', 'Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa'];

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: weekdays
            .map((day) => Expanded(
                  child: Text(
                    day,
                    textAlign: TextAlign.center,
                    style: AppTextStyle.mediumNormalText.copyWith(
                      fontSize: 16,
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
            padding: const EdgeInsets.only(bottom: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(7, (index) {
                final date = controller.visibleDates[index];
                final dayNumber = date.day.toString();
                final isSelected = controller.isSelected(date);
                final isToday = controller.isToday(date);

                // Use the formatted date string to match with API data
                // final formattedDate = DateFormat('yyyy-MM-dd').format(date);
                final attendanceStatus = controller.getShiftStatus(date);

                // Debug print to check what status we're getting

                // Determine color based on attendance status
                Color textColor;
                if (isSelected) {
                  textColor = Colors.white;
                } else {
                  final status = attendanceStatus.toLowerCase();

                  if (status.contains("absent")) {
                    textColor = AppColors.redColorDark.withOpacity(0.7); // Red
                  } else if (status.contains("late-mark")) {
                    textColor = Color(0xff6610f2);
                  } else if (status.contains("Present")) {
                    textColor = Colors.indigo.shade600;
                  } else if (status.contains("pending")) {
                    textColor = AppColors.pendingColor;
                  } else if (status.contains("half_day")) {
                    textColor = Colors.amber.shade700;
                  } else if (status.contains("present")) {
                    textColor = AppColors.parentBgColor;
                  } else if (status.contains("leave")) {
                    textColor = AppColors.yellowColor;
                  } else if (status.contains("holiday")) {
                    textColor = AppColors.blueColor;
                  } else {
                    textColor = Colors.white;
                  } 
                }

                return Expanded(
                  child: GestureDetector(
                    onTap: () {
                      final now = DateTime.now();
                      final today = DateTime(now.year, now.month, now.day);
                      final selected =
                          DateTime(date.year, date.month, date.day);
                      final status = controller.getShiftStatus(date);

                      // Only allow if selected date is today or before
                      if (selected.isBefore(today) ||
                          selected.isAtSameMomentAs(today) ||
                          status.contains('leave') ||
                          status.contains('holiday')) {
                        calendarController.toggleAttendanceView();
                        controller.selectDate(date);
                      }
                    },
                    child: Container(
                      height: 40,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.parentBgColor
                            : AppColors.backgroundColor,
                        borderRadius: BorderRadius.circular(12),
                        // Add a border for today's date if you want
                        border: isToday
                            ? Border.all(
                                color: AppColors.parentBgColor, width: 2)
                            : null,
                      ),
                      child: Center(
                        child: Text(
                          dayNumber,
                          style: AppTextStyle.mediumNormalText.copyWith(
                            fontSize: 18,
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
