import 'package:flutter/material.dart';
import 'package:office_book_app/features/dashboard/controller/dashboard_controller.dart';
import 'package:get/get.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';
import '../../../utils/constants/app_colors.dart';

class CalendarWidget extends StatelessWidget {
  CalendarWidget({super.key});

  final DashboardController calendarController =
      Get.find<DashboardController>();

  @override
  Widget build(BuildContext context) {
    return GetBuilder<DashboardController>(
      id: 'calendar',
      builder: (controller) => buildCalendar(controller),
    );
  }

  Widget buildCalendar(DashboardController controller) {
    DateTime date = controller.selectedDate;
    DateTime firstDay = DateTime(date.year, date.month, 1);
    int totalDays = DateTime(date.year, date.month + 1, 0).day;
    int startWeekday = firstDay.weekday % 7;

    DateTime prevMonth = DateTime(date.year, date.month - 1, 1);
    int prevMonthDays = DateTime(prevMonth.year, prevMonth.month + 1, 0).day;

    List<TableRow> rows = [];
    List<Widget> rowChildren = [];

    // **Add previous month faded dates**
    for (int i = startWeekday - 1; i >= 0; i--) {
      rowChildren.add(buildDateBox(prevMonthDays - i, isFaded: true));
    }

    // **Add current month dates**
    for (int day = 1; day <= totalDays; day++) {
      rowChildren.add(buildDateBox(day, isCurrentMonth: true));
      if (rowChildren.length == 7) {
        rows.add(TableRow(children: List.from(rowChildren)));
        rowChildren.clear();
      }
    }

    // **Add next month faded dates**
    int nextMonthDay = 1;
    while (rowChildren.length < 7) {
      rowChildren.add(buildDateBox(nextMonthDay++, isFaded: true));
    }
    rows.add(TableRow(children: rowChildren));

    return Table(
      children: [
        TableRow(
          children: ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
              .map((day) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Center(
                      child: Text(
                        day,
                        style: AppTextStyle.largeNormalText.copyWith(
                            color: AppColors.white,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                  ))
              .toList(),
        ),
        ...rows,
      ],
    );
  }

  Widget buildDateBox(int day, {bool isFaded = false, bool isCurrentMonth = false}) {
    String formattedDay = day.toString().padLeft(2, '0'); 
    // String currentDateKey =
    //     "${calendarController.selectedDate.year}-${calendarController.selectedDate.month.toString().padLeft(2, '0')}-$formattedDay";

    // String? status = calendarController.attendanceStatus[currentDateKey];
    // Color statusColor = _getStatusColor(status);

    return Padding(
      padding: const EdgeInsets.all(3),
      child: GestureDetector(
        onTap: isCurrentMonth ? calendarController.toggleAttendanceView : null, 
        child: Container(
          height: 47,
          decoration: BoxDecoration(
            color: isFaded ? AppColors.bottomBarBackColor : AppColors.bottomBarBackColor,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Text(
              formattedDay,
              style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 14,
                color: isFaded ? AppColors.textGreyColor : AppColors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }

}
