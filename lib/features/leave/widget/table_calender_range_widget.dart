import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/buttons/primary_elevated_button.dart';
import '../controller/leave_controller.dart';
import '../../profile/controller/profile_controller.dart';
import 'package:get/get.dart';

typedef DateRangeCallback = void Function(DateTime startDate, DateTime endDate);

class ShowCalenderRageSheet {
  static void showCalenderRangeBottomSheet(
      {required DateRangeCallback onDateRangeSelected,
      required final DateTime? startDate,
      final DateTime? endDate}) {
    showModalBottomSheet(
        constraints: const BoxConstraints(
          maxWidth: double.infinity
        ),
        context: LocalStorageKeyStrings.appNavKey.currentContext!,
        isScrollControlled: true,
        builder: (context) => CustomDateRangeCalender(
              onDateRangeSelected: onDateRangeSelected,
              startDate: startDate,
              endDate: endDate,
            ));
  }
}

class CustomDateRangeCalender extends StatefulWidget {
  final DateRangeCallback onDateRangeSelected;
  final DateTime? startDate;
  final DateTime? endDate;
  const CustomDateRangeCalender(
      {super.key,
      required this.onDateRangeSelected,
      required this.endDate,
      required this.startDate});

  @override
  State<CustomDateRangeCalender> createState() =>
      _CustomDateRangeCalenderState();
}

class _CustomDateRangeCalenderState extends State<CustomDateRangeCalender> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _startDate;
  DateTime? _endDate;

  @override
  void initState() {
    super.initState();
    _startDate = widget.startDate;
    _endDate = widget.endDate;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.center,
                  child: Text(
                    'Date Selection',
                    style: AppTextStyle.mediumNormalText.copyWith(
                        fontSize: 18,
                        color: AppColors.white,
                        fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              IconButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  icon: const Icon(
                    Icons.close,
                    color: AppColors.white,
                  ))
            ],
          ),
          10.height,
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(7, (index) {
              final day = DateTime(2023, 1, index + 1);
              final dayLabel = DateFormat.E().format(day).substring(0, 2);
              return Text(dayLabel,
                  style: AppTextStyle.mediumNormalText.copyWith(
                      fontSize: 16,
                      color: AppColors.white,
                      fontWeight: FontWeight.bold));
            }),
          ),
          16.height,
          Padding(
            padding: const EdgeInsets.only(left: 16),
            child: Text(DateFormat('MMMM yyyy').format(_focusedDay),
                style: AppTextStyle.mediumNormalText.copyWith(
                    fontSize: 18,
                    color: AppColors.parentBgColor,
                    fontWeight: FontWeight.bold)),
          ),
          TableCalendar(
            firstDay: DateTime.utc(2020, 1, 1),
            lastDay: DateTime.utc(2030, 12, 31),
            focusedDay: _focusedDay,
            calendarFormat: CalendarFormat.month,
            daysOfWeekVisible: false,
            rangeStartDay: _startDate,
            rangeEndDay: _endDate,
            enabledDayPredicate: (day) {
              final now = DateTime.now();
              final today = DateTime(now.year, now.month, now.day);

              if (day.isBefore(today)) {
                return false;
              }

              try {
                if (Get.isRegistered<ProfileController>()) {
                  final profileController = Get.find<ProfileController>();
                  final String? joiningDateStr = profileController
                      .profileUserDataResponse
                      ?.user
                      ?.userMappings
                      ?.first
                      .joiningDate
                      ?.toString();

                  if (joiningDateStr != null && joiningDateStr.isNotEmpty) {
                    try {
                      final joiningDate = DateTime.parse(joiningDateStr);
                      final j = DateTime(joiningDate.year, joiningDate.month, joiningDate.day);
                      final dayOnly = DateTime(day.year, day.month, day.day);
                      
                      if (dayOnly.isBefore(j)) {
                        return false;
                      }
                    } catch (_) {
                    }
                  }
                }
              } catch (_) {
              }

              return true;
            },
            // onDaySelected: (selectedDay, focusedDay) {
            //   setState(() {
            //     _startDate = selectedDay;
            //     _endDate = selectedDay;
            //   });
            // },
            onRangeSelected: (start, end, focusedDay) {
              setState(() {
                _startDate = start;
                _endDate = end;
              });
            },
            onPageChanged: (focusedDay) {
              setState(() {
                _focusedDay = focusedDay;
              });
            },
            headerVisible: false,
            rangeSelectionMode: RangeSelectionMode.toggledOn,
            headerStyle: const HeaderStyle(
              formatButtonVisible: false,
              titleCentered: true,
            ),
            calendarStyle: CalendarStyle(
              // Replace the current calendarStyle with this updated version:

              // Date text styles - set to white
              defaultTextStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
              weekendTextStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
              outsideTextStyle: TextStyle(color: Colors.white.withOpacity(0.5)),

              // Range and selection styles
              rangeHighlightColor: AppColors.parentBgColor.withOpacity(0.5),
              selectedDecoration: const BoxDecoration(
                shape: BoxShape.circle,
                // shape: BoxShape.rectangle,
                color: AppColors.parentBgColor,
              ),
              markerDecoration: const BoxDecoration(
                shape: BoxShape.circle,
                // shape: BoxShape.rectangle,
                color: AppColors.parentBgColor,
              ),
              todayDecoration: BoxDecoration(
                shape: BoxShape.circle,
                // shape: BoxShape.rectangle,
                color: AppColors.parentBgColor.withOpacity(0.3),
                // borderRadius: BorderRadius.circular(10),
              ),
              rangeStartDecoration: const BoxDecoration(
                shape: BoxShape.circle,
                // shape: BoxShape.rectangle,
                color: AppColors.parentBgColor,
                // borderRadius: BorderRadius.circular(10),
              ),
              rangeEndDecoration: const BoxDecoration(
                shape: BoxShape.circle,
                // shape: BoxShape.rectangle,
                color: AppColors.parentBgColor,
                // borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          16.height,
          SafeArea(
            bottom: kIsWeb ? true : Platform.isAndroid,
            maintainBottomViewPadding: true,
            child: PrimaryElevatedButton(
              label:'Confirm',
              buttonColor: AppColors.parentBgColor,
              onPressed: (_startDate != null && _endDate != null)
                  ? () {
                      if (_startDate != null && _endDate != null) {
                        widget.onDateRangeSelected(_startDate!, _endDate!);
                      }
                      Navigator.pop(context);
                    }
                  : null,
            ),
          ),
          20.height,
        ],
      ),
    );
  }
}
