
import 'package:flutter/material.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/themes/app_text_style.dart';
import '../controller/time_table_calendar_controller.dart';
import 'timetable_schedule_card.dart';

class TimetableScheduleWidget extends StatelessWidget {
  final TimetableController controller;

  const TimetableScheduleWidget({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final scheduleData = controller.getScheduleForSelectedDay();
    final selectedDate = controller.selectedDay;
    final today = DateTime.now();
    final isToday = selectedDate.year == today.year &&
        selectedDate.month == today.month &&
        selectedDate.day == today.day;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isToday)
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              "Today's Schedule",
              style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textGreyColor,
              ),
            ),
          ),
        10.height,
        if (scheduleData.isEmpty)
          _buildEmptyScheduleWithRefresh(context)
        else SizedBox(
            height: MediaQuery.of(context).size.height * 0.5,
            child: RefreshIndicator.adaptive(
              color: AppColors.parentBgColor,
              backgroundColor: AppColors.cardBackgroundColor,
              onRefresh: () async {
                await controller.refreshTimetable();
              },
              child: ListView.builder(
                itemCount: scheduleData.length,
                itemBuilder: (context, index) {
                  final schedule = scheduleData[index];
                  return TimetableScheduleCard(schedule: schedule);
                },
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildEmptyScheduleWithRefresh(BuildContext context) {
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.5,
      child: RefreshIndicator.adaptive(
        color: AppColors.parentBgColor,
        backgroundColor: AppColors.cardBackgroundColor,
        onRefresh: () async {
          await controller.refreshTimetable();
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(), 
          children: [
            _buildEmptySchedule(),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptySchedule() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: AppColors.cardBackgroundColor,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          Icon(
            Icons.event_busy,
            size: 60,
            color: AppColors.textGreyColor.withOpacity(0.5),
          ),
          15.height,
          Text(
            "No lectures scheduled",
            style: AppTextStyle.mediumNormalText.copyWith(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: AppColors.textGreyColor,
            ),
          ),
          5.height,
          Text(
            "Enjoy your free day!",
            style: AppTextStyle.mediumNormalText.copyWith(
              fontSize: 14,
              color: AppColors.textGreyColor.withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }
}
