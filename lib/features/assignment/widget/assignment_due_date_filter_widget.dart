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

typedef DateCallback = void Function(DateTime dueDate);

class ShowCalendarDueDateSheet {
  static void showDueDateBottomSheet({
    required DateCallback onDateSelected,
    DateTime? initialDueDate,
  }) {
    showModalBottomSheet(
      constraints: const BoxConstraints(maxWidth: double.infinity),
      context: LocalStorageKeyStrings.appNavKey.currentContext!,
      isScrollControlled: true,
      builder: (context) => CustomDueDateCalendar(
        onDateSelected: onDateSelected,
        initialDueDate: initialDueDate,
      ),
    );
  }
}

class CustomDueDateCalendar extends StatefulWidget {
  final DateCallback onDateSelected;
  final DateTime? initialDueDate;

  const CustomDueDateCalendar({
    super.key,
    required this.onDateSelected,
    this.initialDueDate,
  });

  @override
  State<CustomDueDateCalendar> createState() => _CustomDueDateCalendarState();
}

class _CustomDueDateCalendarState extends State<CustomDueDateCalendar> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _dueDate;

  @override
  void initState() {
    super.initState();
    _dueDate = widget.initialDueDate;
    if (_dueDate != null) {
      _focusedDay = _dueDate!;
    }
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
                    'Select Due Date',
                    style: AppTextStyle.mediumNormalText.copyWith(
                      fontSize: 18,
                      color: AppColors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close, color: AppColors.white),
              )
            ],
          ),
          10.height,
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(7, (index) {
              final day = DateTime(2023, 1, index + 1);
              final dayLabel = DateFormat.E().format(day).substring(0, 2);
              return Text(
                dayLabel,
                style: AppTextStyle.mediumNormalText.copyWith(
                  fontSize: 16,
                  color: AppColors.white,
                  fontWeight: FontWeight.bold,
                ),
              );
            }),
          ),
          16.height,
          Padding(
            padding: const EdgeInsets.only(left: 16),
            child: Text(
              DateFormat('MMMM yyyy').format(_focusedDay),
              style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 18,
                color: AppColors.parentBgColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          TableCalendar(
            firstDay: DateTime.utc(2020, 1, 1),
            lastDay: DateTime.utc(2030, 12, 31),
            focusedDay: _focusedDay,
            calendarFormat: CalendarFormat.month,
            daysOfWeekVisible: false,
            selectedDayPredicate: (day) => isSameDay(_dueDate, day),
            onDaySelected: (selectedDay, focusedDay) {
              setState(() {
                _dueDate = selectedDay;
                _focusedDay = focusedDay;
              });
            },
            onPageChanged: (focusedDay) {
              setState(() {
                _focusedDay = focusedDay;
              });
            },
            headerVisible: false,
            calendarStyle: CalendarStyle(
              defaultTextStyle: TextStyle(color: Colors.white.withValues(alpha:0.5)),
              weekendTextStyle: TextStyle(color: Colors.white.withValues(alpha:0.5)),
              outsideTextStyle: TextStyle(color: Colors.white.withValues(alpha:0.5)),
              selectedDecoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.parentBgColor,
              ),
              todayDecoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.parentBgColor.withValues(alpha:0.3),
              ),
            ),
          ),
          16.height,
          SafeArea(
            bottom: kIsWeb ? true : Platform.isAndroid,
            maintainBottomViewPadding: true,
            child: PrimaryElevatedButton(
              label: 'Confirm',
              buttonColor: AppColors.parentBgColor,
              onPressed: _dueDate != null
                  ? () {
                      widget.onDateSelected(_dueDate!);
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
