import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';
import '../controller/hostel_attendance_data_controller.dart';
import '../model/hostel_attendance_response_model.dart';

class MonthlyHostelCalendarWidget extends StatelessWidget {
  const MonthlyHostelCalendarWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<HostelAttendanceDataController>(
      id: HostelAttendanceDataController.calendarKey,
      builder: (controller) {
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(
            color: AppColors.bottomBarBackColor,
            borderRadius: BorderRadius.all(Radius.circular(16)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
             GetBuilder<HostelAttendanceDataController>(
                        id: HostelAttendanceDataController.calendarKey,
                        builder: (ctrl) {
                          return _buildMonthYearSelector(ctrl, context);
                        },
                      ),
              10.height,
              _buildColorStatus(controller),
              10.height,
              _buildWeekdayHeader(),
              10.height,
              Expanded(
                child: controller.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : controller.errorMessage != null
                        ? _buildErrorWidget(controller)
                        : _buildCalendarGrid(controller),
              ),
            ],
          ),
        );
      },
    );
  }
Widget _buildMonthYearSelector(HostelAttendanceDataController controller, BuildContext context) {
  return IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(vertical: 2), 
          decoration: BoxDecoration(
            color: AppColors.backgroundColor,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.divideColor.withOpacity(0.1)),
          ),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left, color: AppColors.white, size: 20),
                onPressed: () async {
                  await controller.previousMonth();
                },
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 20, minHeight: 20), 
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  DateFormat('MMMM').format(DateTime(controller.currentYear, controller.currentMonth)),
                  style: AppTextStyle.mediumHeader.copyWith(
                    color: AppColors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right, color: AppColors.white, size: 20),
                onPressed: () async {
                  await controller.nextMonth();
                },
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 20, minHeight: 20), // Reduced from 32
              ),
            ],
          ),
        ),
        16.width,
        
        PopupMenuButton<int>(
          initialValue: controller.currentYear,
          onSelected: (int year) async {
            controller.updateYear(year);
          },
          color: AppColors.cardBackgroundColor,
          itemBuilder: (context) {
            return List.generate(3, (index) {
              final y = 2025 + index;
              return PopupMenuItem(
                value: y,
                height: 40, 
                child: Text('$y', style: AppTextStyle.mediumNormalText.copyWith(color: AppColors.white)),
              );
            });
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.backgroundColor,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.divideColor.withOpacity(0.1)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${controller.currentYear}',
                  style: AppTextStyle.mediumHeader.copyWith(
                    color: AppColors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 14, 
                  ),
                ),
                4.width,
                const Icon(Icons.keyboard_arrow_down, color: AppColors.white, size: 16),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
  Widget _buildHeader(HostelAttendanceDataController controller) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          DateFormat('MMMM yyyy').format(controller.focusedDate),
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
              onPressed: () async {
                await controller.previousMonth();
              },
              iconSize: 20,
            ),
            IconButton(
              icon: const Icon(Icons.arrow_forward_ios, color: Colors.white),
              onPressed: () async {
                await controller.nextMonth();
              },
              iconSize: 20,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildWeekdayHeader() {
    final weekdays = ['Su', 'Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa'];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: weekdays
          .map((day) => Expanded(
                child: Text(
                  day,
                  textAlign: TextAlign.center,
                  style: AppTextStyle.mediumNormalText.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white70,
                  ),
                ),
              ))
          .toList(),
    );
  }

  Widget _buildCalendarGrid(HostelAttendanceDataController controller) {
    final daysInMonth = DateTime(
      controller.currentYear,
      controller.currentMonth + 1,
      0,
    ).day;

    final firstDayOfMonth = DateTime(
      controller.currentYear,
      controller.currentMonth,
      1,
    );

    int firstWeekday = firstDayOfMonth.weekday;
    if (firstWeekday == 7) firstWeekday = 0;

    int totalGridItems = daysInMonth + firstWeekday;

    return GridView.builder(
      physics: NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: totalGridItems,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 0.8,
      ),
      itemBuilder: (context, index) {
        if (index < firstWeekday) {
          return const SizedBox.shrink();
        }

        final day = index - firstWeekday + 1;
        final date = DateTime(
          controller.currentYear,
          controller.currentMonth,
          day,
        );

        return _buildDateCell(controller, date, day);
      },
    );
  }

  Widget _buildDateCell(
    HostelAttendanceDataController controller,
    DateTime date,
    int day,
  ) {
    final status = controller.getAttendanceStatus(date);
    
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final currentDate = DateTime(date.year, date.month, date.day);
    final isFutureDate = currentDate.isAfter(today);
    final isToday = currentDate.isAtSameMomentAs(today);

    Color bgColor = AppColors.backgroundColor;
    Color textColor = AppColors.textGreyColor;
    Color borderColor = AppColors.backgroundColor.withOpacity(0.5);

    if (isFutureDate) {
      textColor = AppColors.textGreyColor;
    } else {
      if (status == Status.P) {
        textColor = const Color(0xff3fe817);
      } else if (status == Status.FH) {
        textColor = const Color(0xffFFC107);
      } else if (status == Status.SH) {
        textColor = const Color(0xff2196F3);
      } else if (status == Status.A) {
        textColor = const Color(0xffDC3545);
      } else {
        textColor = AppColors.textGreyColor;
      }
    }

    if (isToday) {
      bgColor = const Color(0xff3fe817);
      borderColor = const Color(0xff3fe817);
      textColor = Colors.white;
    }

    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: borderColor.withOpacity(isToday ? 1.0 : 0.5),
          width: 2,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            "$day",
            style: AppTextStyle.mediumNormalText.copyWith(
              fontSize: 15,
              fontWeight: FontWeight.w400,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
   Widget _buildColorStatus(HostelAttendanceDataController controller) {
    final List<Map<String, dynamic>> statusList = [
      {
        'label': 'Present',
        'color': const Color(0xff3fe817),
        'count': controller.getTotalPresentDays(),
      },
      {
        'label': 'Absent',
        'color': const Color(0xffDC3545),
        'count': controller.getTotalAbsentDays(),
      },
      {
        'label': 'Full Holiday',
        'color': const Color(0xffFFC107),
        'count': controller.getTotalFullHolidays(),
      },
      {
        'label': 'Second Holiday',
        'color': const Color(0xff4fc3f7),
        'count': controller.getTotalShortHolidays(),
      },
    ];

    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.backgroundColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: 
        Wrap(
          spacing: 12,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: statusList.map((status) {
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: status['color'],
                    shape: BoxShape.circle,
                  ),
                ),
                6.width,
                Text(
                  '${status['label']}',
                  style: AppTextStyle.mediumNormalText.copyWith(
                    fontSize: 12,
                    color: Colors.white70,
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }


  Widget _buildErrorWidget(HostelAttendanceDataController controller) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            controller.errorMessage ?? 'Error loading data',
            style: AppTextStyle.mediumNormalText.copyWith(
              color: Colors.white70,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}