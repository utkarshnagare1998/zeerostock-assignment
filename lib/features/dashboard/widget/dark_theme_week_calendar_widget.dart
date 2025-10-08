import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/date_conversion.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../profile/controller/profile_controller.dart';
import '../controller/calendar_controller.dart';
import '../controller/dashboard_controller.dart';
import 'attendance_details_widget.dart';

class DarkThemeWeekCalendarWidget extends StatelessWidget {
  final CalendarController controller = Get.find<CalendarController>();
  final DashboardController calendarController = Get.find<DashboardController>();
  final RxBool isExpanded = false.obs; // Observable for expand/collapse state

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
          Obx(() => AnimatedSize(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                child: isExpanded.value
                    ? _buildFullMonthCalendar()
                    : _buildCalendarBody(),
              )),
          _buildShowColorStatus()
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (context) {
          return AttendanceDetailPage();
        }));
      },
      child: GetBuilder<CalendarController>(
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
                            DateTimeConversion.formatCalendarHeader(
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
                    // Expand/Collapse Icon
                    Obx(() => IconButton(
                          icon: Icon(
                            isExpanded.value
                                ? Icons.keyboard_arrow_up
                                : Icons.keyboard_arrow_down,
                            color: Colors.white,
                          ),
                          onPressed: () {
                            isExpanded.value = !isExpanded.value;
                          },
                          iconSize: 24,
                        )),
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios,
                          color: Colors.white),
                      onPressed: isExpanded.value
                          ? controller.previousMonth
                          : controller.previousWeek,
                      iconSize: 20,
                    ),
                    IconButton(
                      icon: const Icon(Icons.arrow_forward_ios,
                          color: Colors.white),
                      onPressed: isExpanded.value
                          ? controller.nextMonth
                          : controller.nextWeek,
                      iconSize: 20,
                    ),
                  ],
                ),
              ],
            );
          }),
    );
  }

  Widget _buildCalendarBody() {
    return SizedBox(
      height: 95,
      child: PageView.builder(
        controller: controller.pageController,
        onPageChanged: controller.onPageChanged,
        physics: const NeverScrollableScrollPhysics(),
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

  Widget _buildFullMonthCalendar() {
    return GetBuilder<CalendarController>(
      id: controller.calendarWidgetKey,
      builder: (controller) {
        final daysInMonth = DateTimeConversion.getDaysInMonth(
            controller.focusedDate.year, controller.focusedDate.month);
        final firstDayOfMonth = DateTime(
            controller.focusedDate.year, controller.focusedDate.month, 1);
        final startingWeekday = firstDayOfMonth.weekday % 7;

        List<DateTime?> calendarDates = [];
        // Add empty spaces for days before month starts
        for (int i = 0; i < startingWeekday; i++) {
          calendarDates.add(null);
        }
        // Add all days of the month
        for (int i = 1; i <= daysInMonth; i++) {
          calendarDates
              .add(DateTime(controller.focusedDate.year, controller.focusedDate.month, i));
        }

        return Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildWeekdayHeader(),
              8.height,
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  childAspectRatio: 1,
                  crossAxisSpacing: 4,
                  mainAxisSpacing: 4,
                ),
                itemCount: calendarDates.length,
                itemBuilder: (context, index) {
                  final date = calendarDates[index];
                  if (date == null) {
                    return const SizedBox.shrink();
                  }
                  return _buildDateCell(date);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDateCell(DateTime date) {
    final profileController = Get.find<ProfileController>();
    final userMappings =
        profileController.profileUserDataResponse?.user?.userMappings;

    DateTime? joiningDate;
    if (userMappings != null && userMappings.isNotEmpty) {
      joiningDate = userMappings.first.joiningDate;
    }

    final dayNumber = date.day.toString();
    final isSelected = controller.isSelected(date);
    final isToday = controller.isToday(date);

    final attendanceStatus = controller.getShiftStatus(date);
    final attendanceData = controller.getAttendanceForDate(date);
    final isLate = attendanceData?.isLate ?? false;

    final selectedDate = DateTime(date.year, date.month, date.day);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    bool isDisabled = false;
    if (joiningDate != null) {
      final join =
          DateTime(joiningDate.year, joiningDate.month, joiningDate.day);
      isDisabled = selectedDate.isBefore(join);
    }

    final status = attendanceStatus;
    Color textColor;
    if (isSelected) {
      textColor = Colors.white;
    } else if (isDisabled) {
      textColor = AppColors.textGreyColor;
    } else if (isLate && status.toUpperCase() == "W") {
      textColor = const Color(0xff3fe817);
    } else if (isLate && status.toLowerCase() == "pending") {
      textColor = const Color(0xff6dffde);
    } else if (isLate && status.toUpperCase() == "CO") {
      textColor = const Color(0xff7c4dff);
    } else if (isLate) {
      textColor = const Color(0xffff8c00);
    } else {
      final status = attendanceStatus.toString();

      if (status.contains("PL")) {
        textColor = const Color(0xffFFC107);
      } else if (status.contains("A")) {
        textColor = const Color(0xffDC3545);
      } else if (status.contains("late-mark")) {
        textColor = const Color(0xffff8c00);
      } else if (status.contains("P")) {
        textColor = const Color(0xff3fe817);
      } else if (status.contains("pending")) {
        textColor = const Color(0xff6dffde);
      } else if (status.contains("HFD")) {
        textColor = Colors.amber.shade700;
      } else if (status.contains("W")) {
        textColor = const Color(0xff3fe817);
      } else if (status.contains("L")) {
        textColor = const Color(0xffFFC107);
      } else if (status.contains("H")) {
        textColor = const Color(0xff4fc3f7);
      } else if (status.contains("RR")) {
        textColor = const Color(0xff3fe817);
      } else if (status.contains("CO")) {
        textColor = const Color(0xff7c4dff);
      } else {
        textColor = Colors.white;
      }
    }

    return GestureDetector(
      onTap: isDisabled
          ? null
          : () {
              final selected = DateTime(date.year, date.month, date.day);
              final status = controller.getShiftStatus(date);

              if (selected.isBefore(today) ||
                  selected.isAtSameMomentAs(today) ||
                  status.contains('leave') ||
                  status.contains('holiday')) {
                calendarController.toggleAttendanceView();
                controller.selectDate(date);
              }
            },
      child: Container(
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.parentBgColor
              : AppColors.backgroundColor,
          borderRadius: BorderRadius.circular(12),
          border: isToday
              ? Border.all(color: AppColors.parentBgColor, width: 2)
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              child: Center(
                child: Text(
                  dayNumber,
                  style: AppTextStyle.mediumNormalText.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: textColor,
                  ),
                ),
              ),
            ),
            _buildHalfUnderline(attendanceStatus),
          ],
        ),
      ),
    );
  }

  Widget _buildShowColorStatus() {
    final List<Map<String, dynamic>> statusList = [
      {
        'label': 'Present',
        'color': const Color(0xff3fe817),
      },
      {
        'label': 'Absent',
        'color': const Color(0xffDC3545),
      },
      {'label': 'Late Mark', 'color': Color(0xffff8c00)},
      {
        'label': 'Holiday',
        'color': const Color(0xff4fc3f7),
      },
      {
        'label': 'Leave',
        'color': const Color(0xffFFC107),
      },
      {
        'label': 'Pending',
        'color': const Color(0xff6dffde),
      },
      {
        'label': 'Comp Off',
        'color': const Color(0xff7c4dff),
      },
    ];

    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      decoration: BoxDecoration(
        color: AppColors.backgroundColor.withOpacity(0.5),
        borderRadius: BorderRadius.circular(8),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: statusList.map((status) {
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              child: Row(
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
                  4.width,
                  Text(
                    status['label'],
                    style: AppTextStyle.mediumNormalText.copyWith(
                      fontSize: 10,
                      fontWeight: FontWeight.w400,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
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
    final profileController = Get.find<ProfileController>();
    final userMappings =
        profileController.profileUserDataResponse?.user?.userMappings;

    DateTime? joiningDate;
    if (userMappings != null && userMappings.isNotEmpty) {
      joiningDate = userMappings.first.joiningDate;
    }

    return GetBuilder<CalendarController>(
      id: controller.calendarWidgetKey,
      builder: (controller) {
        return SizedBox(
          height: 50,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: controller.visibleDates.map((date) {
              final dayNumber = date.day.toString();
              final isSelected = controller.isSelected(date);
              final isToday = controller.isToday(date);

              final attendanceStatus = controller.getShiftStatus(date);
              final attendanceData = controller.getAttendanceForDate(date);
              final isLate = attendanceData?.isLate ?? false;

              final selectedDate = DateTime(date.year, date.month, date.day);
              final now = DateTime.now();
              final today = DateTime(now.year, now.month, now.day);

              bool isDisabled = false;
              if (joiningDate != null) {
                final join = DateTime(
                    joiningDate.year, joiningDate.month, joiningDate.day);
                isDisabled = selectedDate.isBefore(join);
              }

              final status = attendanceStatus;
              Color textColor;
              if (isSelected) {
                textColor = Colors.white;
              } else if (isDisabled) {
                textColor = AppColors.textGreyColor;
              } else if (isLate && status.toUpperCase() == "W") {
                textColor = const Color(0xff3fe817);
              } else if (isLate && status.toLowerCase() == "pending") {
                textColor = const Color(0xff6dffde);
              } else if (isLate && status.toUpperCase() == "CO") {
                textColor = const Color(0xff7c4dff);
              } else if (isLate) {
                textColor = const Color(0xffff8c00);
              } else {
                final status = attendanceStatus.toString();

                if (status.contains("PL")) {
                  textColor = const Color(0xffFFC107);
                } else if (status.contains("A")) {
                  textColor = const Color(0xffDC3545);
                } else if (status.contains("late-mark")) {
                  textColor = const Color(0xffff8c00);
                } else if (status.contains("P")) {
                  textColor = const Color(0xff3fe817);
                } else if (status.contains("pending")) {
                  textColor = const Color(0xff6dffde);
                } else if (status.contains("HFD")) {
                  textColor = Colors.amber.shade700;
                } else if (status.contains("W")) {
                  textColor = const Color(0xff3fe817);
                } else if (status.contains("L")) {
                  textColor = const Color(0xffFFC107);
                } else if (status.contains("H")) {
                  textColor = const Color(0xff4fc3f7);
                } else if (status.contains("RR")) {
                  textColor = const Color(0xff3fe817);
                } else if (status.contains("CO")) {
                  textColor = const Color(0xff7c4dff);
                } else {
                  textColor = Colors.white;
                }
              }

              return Expanded(
                child: GestureDetector(
                  onTap: isDisabled
                      ? null
                      : () {
                          final selected =
                              DateTime(date.year, date.month, date.day);
                          final status = controller.getShiftStatus(date);

                          if (selected.isBefore(today) ||
                              selected.isAtSameMomentAs(today) ||
                              status.contains('leave') ||
                              status.contains('holiday')) {
                            calendarController.toggleAttendanceView();
                            controller.selectDate(date);
                          }
                        },
                  child: Container(
                    height: 45,
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.parentBgColor
                          : AppColors.backgroundColor,
                      borderRadius: BorderRadius.circular(12),
                      border: isToday
                          ? Border.all(color: AppColors.parentBgColor, width: 2)
                          : null,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Expanded(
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
                        _buildHalfUnderline(attendanceStatus),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }

  Widget _buildHalfUnderline(String status) {
    final ColorPair? colors = _getHalfUnderlineColors(status);
    final base = Container(
      height: 2,
      margin: const EdgeInsets.only(left: 8, right: 8, bottom: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(2),
      ),
    );

    if (colors == null) {
      return base;
    }

    return Container(
      height: 4,
      margin: const EdgeInsets.only(left: 8, right: 8, bottom: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(3),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(3),
        child: Row(
          children: [
            Expanded(child: Container(color: colors.left)),
            Expanded(child: Container(color: colors.right)),
          ],
        ),
      ),
    );
  }

  ColorPair? _getHalfUnderlineColors(String status) {
    final code = status.toUpperCase();
    const yellow = Color(0xffFFC107);
    const green = Color(0xff28A745);
    const red = Color(0xffDC3545);

    Color? colorForHalf(String half) {
      switch (half) {
        case 'HPL':
          return yellow;
        case 'HUL':
          return red;
        case 'HR':
          return green;
        default:
          return null;
      }
    }

    String? first;
    String? second;
    if (code.startsWith('HPL') || code.startsWith('HUL')) {
      first = code.substring(0, 3);
      second = code.substring(3);
    } else if (code.startsWith('HR')) {
      first = 'HR';
      second = code.substring(2);
    }
    if (first == null || second == null) return null;
    final c1 = colorForHalf(first);
    final c2 = colorForHalf(second);
    if (c1 == null || c2 == null) return null;
    return ColorPair(c1, c2);
  }
}

class ColorPair {
  final Color left;
  final Color right;
  const ColorPair(this.left, this.right);
}