import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/themes/app_text_style.dart';
import '../controller/time_table_calendar_controller.dart';

class TimetableCalendarWidget extends StatelessWidget {
  final TimetableController controller;

  const TimetableCalendarWidget({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBackgroundColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha:0.1),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: TableCalendar<dynamic>(
        firstDay: DateTime.utc(2020, 1, 1),
        lastDay: DateTime.utc(2030, 12, 31),
        focusedDay: controller.focusedDay,
        selectedDayPredicate: (day) {
          return isSameDay(controller.selectedDay, day);
        },
        onDaySelected: (selectedDay, focusedDay) {
          controller.onDaySelected(selectedDay, focusedDay);
        },
        onPageChanged: (focusedDay) {
          controller.onPageChanged(focusedDay);
        },
        calendarStyle: CalendarStyle(
          outsideDaysVisible: false,
          weekendTextStyle:  AppTextStyle.hintStyle.copyWith(color: AppColors.white),
          holidayTextStyle:  AppTextStyle.hintStyle.copyWith(color: AppColors.white),
          selectedDecoration: const BoxDecoration(
            color: AppColors.parentBgColor,
            shape: BoxShape.circle,
          ),
          todayDecoration: BoxDecoration(
            color: AppColors.parentBgColor.withValues(alpha:0.6),
            shape: BoxShape.circle,
          ),
          markerDecoration: const BoxDecoration(
            color: Colors.orange,
            shape: BoxShape.circle,
          ),
          markersMaxCount: 3,
          defaultTextStyle: AppTextStyle.mediumNormalText.copyWith(
            color: AppColors.white,
          ),
        ),
        daysOfWeekStyle: DaysOfWeekStyle(
          weekdayStyle: AppTextStyle.mediumNormalText.copyWith(
            color: AppColors.textGreyColor,
          ),
          weekendStyle: AppTextStyle.mediumNormalText.copyWith(
            color: AppColors.textGreyColor,
          ),
        ),
        headerStyle: const HeaderStyle(
          formatButtonVisible: false,
          titleCentered: true,
          leftChevronIcon: Icon(
            Icons.chevron_left,
            color: AppColors.parentBgColor,
          ),
          rightChevronIcon: Icon(
            Icons.chevron_right,
            color: AppColors.parentBgColor,
          ),
          titleTextStyle: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.white,
          ),
        ),
        // eventLoader: (day) {
        //   return controller.getEventsForDay(day);
        // },
      ),
    );
  }
}
