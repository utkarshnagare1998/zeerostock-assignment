import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:office_book_app/features/dashboard/controller/shift_controller.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/date_conversion.dart';
import '../../../utils/themes/app_text_style.dart';
import '../controller/calendar_controller.dart';
import '../model/attendance_response_model.dart';
import '../model/shift_response_model.dart';

class AttendanceDetailPage extends StatelessWidget {
  final CalendarController controller = Get.find<CalendarController>();
  final ShiftController shiftController = Get.find<ShiftController>();

  AttendanceDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppColors.bottomBarBackColor,
        title: GetBuilder<CalendarController>(
          id: controller.calendarWidgetKey,
          builder: (controller) {
            return Text(
              'Attendance - ${DateFormat('MMMM yyyy').format(controller.focusedDate)}',
              style: AppTextStyle.mediumNormalText.copyWith(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            );
          },
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () =>
              LocalStorageKeyStrings.appNavKey.currentContext?.pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today, color: Colors.white),
            onPressed: () => controller.showMonthYearPicker(context),
            tooltip: 'Select Month',
          ),
        ],
      ),
      body: GetBuilder<CalendarController>(
        id: controller.calendarWidgetKey,
        builder: (controller) {
          final attendanceResponse = controller.attendanceResponse;

          if (attendanceResponse == null ||
              attendanceResponse.attendances == null ||
              attendanceResponse.attendances!.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.calendar_today_outlined,
                    size: 64,
                    color: Colors.white24,
                  ),
                  16.height,
                  Text(
                    'No attendance data available',
                    style: AppTextStyle.mediumNormalText.copyWith(
                      color: Colors.white70,
                      fontSize: 16,
                    ),
                  ),
                  8.height,
                  Text(
                    'for ${DateFormat('MMMM yyyy').format(controller.focusedDate)}',
                    style: AppTextStyle.mediumNormalText.copyWith(
                      color: Colors.white54,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            );
          }

          final attendances = attendanceResponse.attendances!;

          return Column(
            children: [
              _buildSummaryCard(attendances),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: attendances.length,
                  itemBuilder: (context, index) {
                    return _buildAttendanceCard(attendances[index], index);
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSummaryCard(List<Attendance> attendances) {
    int presentDays = 0;
    int absentDays = 0;
    int leaveDays = 0;
    int holidays = 0;
    int halfDays = 0;
    int workingDays = 0;

    for (var attendance in attendances) {
      final status = attendance.status?.toUpperCase() ?? '';
      if (status.contains('P') || status.contains('RR')) {
        presentDays++;
      } else if (status.contains('A')) {
        absentDays++;
      } else if (status.contains('L') || status.contains('PL') || status.contains('UL')) {
        leaveDays++;
      } else if (status.contains('H') && !status.contains('HFD')) {
        holidays++;
      } else if (status.contains('HFD') || status.contains('HPL') || status.contains('HUL') || status.contains('HR')) {
        halfDays++;
      } else if (status.contains('W')) {
        workingDays++;
      }
    }

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bottomBarBackColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Monthly Summary',
            style: AppTextStyle.mediumNormalText.copyWith(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          16.height,
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _buildSummaryChip('Present', presentDays.toString(), const Color(0xff3fe817)),
              _buildSummaryChip('Working', workingDays.toString(), const Color(0xFFB85AFF)),
              _buildSummaryChip('Absent', absentDays.toString(), const Color(0xffDC3545)),
              _buildSummaryChip('Leave', leaveDays.toString(), const Color(0xffFFC107)),
              _buildSummaryChip('Holiday', holidays.toString(), const Color(0xff4fc3f7)),
              _buildSummaryChip('Half Day', halfDays.toString(), Colors.amber.shade700),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryChip(String label, String count, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha:0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha:0.5), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          8.width,
          Text(
            '$label: ',
            style: AppTextStyle.mediumNormalText.copyWith(
              color: Colors.white70,
              fontSize: 13,
            ),
          ),
          Text(
            count,
            style: AppTextStyle.mediumNormalText.copyWith(
              color: color,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAttendanceCard(Attendance attendance, int index) {
    final String status = controller.getReadableStatus(attendance.status ?? '');
    final Color statusColor = _getStatusColor(attendance.status ?? '');
    final bool isLate = attendance.isLate ?? false;

    return Container(
      margin: EdgeInsets.only(bottom: index < controller.attendanceResponse!.attendances!.length - 1 ? 12 : 0),
      decoration: BoxDecoration(
        color: AppColors.bottomBarBackColor,
        borderRadius: BorderRadius.circular(16),
        // border: isLate  ? Border.all(color: const Color(0xffff8c00), width: 1) : null,
      ),
      child: Theme(
        data: ThemeData(
          dividerColor: Colors.transparent,
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
        ),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          backgroundColor: AppColors.bottomBarBackColor,
          collapsedBackgroundColor: AppColors.bottomBarBackColor,
          iconColor: Colors.white,
          collapsedIconColor: Colors.white70,
          title: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha:0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    _getDateDay(attendance.dateInIsoFormat ?? ''),
                    style: AppTextStyle.mediumNormalText.copyWith(
                      color: statusColor,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              12.width,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _formatDateFull(attendance.dateInIsoFormat ?? ''),
                      style: AppTextStyle.mediumNormalText.copyWith(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    4.height,
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha:0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            status,
                            style: AppTextStyle.mediumNormalText.copyWith(
                              color: statusColor,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (isLate) ...[
                          8.width,
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xffff8c00).withValues(alpha:0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.access_time, size: 10, color: Color(0xffff8c00)),
                                4.width,
                                Text(
                                  'Late',
                                  style: AppTextStyle.mediumNormalText.copyWith(
                                    color: const Color(0xffff8c00),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    attendance.totalHours ?? '00:00:00',
                    style: AppTextStyle.mediumNormalText.copyWith(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Total Hours',
                    style: AppTextStyle.mediumNormalText.copyWith(
                      color: Colors.white60,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ],
          ),
          children: [
            _buildDetailedInfo(attendance, shiftController),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailedInfo(Attendance attendance, ShiftController controller) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
          color: AppColors.backgroundColor,
        borderRadius: BorderRadius.all(Radius.circular(16))
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Time Information
          _buildInfoSection(
            'Time Information',
            [
              _buildInfoRow(Icons.login, 'In Time', _formatDateTime(attendance.inTime)),
              _buildInfoRow(Icons.logout, 'Out Time', _formatDateTime(attendance.outTime)),
              _buildInfoRow(Icons.access_time, 'Total Hours', attendance.totalHours ?? 'N/A'),
              _buildInfoRow(Icons.coffee, 'Total Break', attendance.totalBreak ?? 'N/A'),
              _buildInfoRow(Icons.schedule, 'Overtime', attendance.overtime ?? 'N/A'),
            ],
          ),

          // Work Periods
          if (attendance.workPeriods != null && attendance.workPeriods!.isNotEmpty) ...[
            16.height,
            _buildWorkPeriodsSection(attendance.workPeriods!),
          ],

          // Breaks
          if (attendance.breaks != null && attendance.breaks!.isNotEmpty) ...[
            16.height,
            _buildBreaksSection(attendance.breaks!),
          ],

          // Additional Info
          16.height,
          _buildInfoSection(
            'Additional Details',
            [
              if (attendance.shiftId != null)
                GetBuilder<ShiftController>(
                  id: ShiftController.shiftDropdownKey,
                  builder: (_) {
                    if (_.availableShifts.isEmpty) return const SizedBox.shrink();

                    final String? storedShiftId = GetStorage()
                        .read(LocalStorageKeyStrings.shiftId)
                        ?.toString();
                    final String? storedShiftName = GetStorage()
                        .read(LocalStorageKeyStrings.shiftName)
                        ?.toString();

                    Shift? selectedShift;
                    if (storedShiftId != null && storedShiftId.isNotEmpty) {
                      selectedShift = _.availableShifts.firstWhereOrNull(
                        (s) => (s.id?.toString() ?? '') == storedShiftId,
                      );
                    }
                    if (selectedShift == null &&
                        _.availableShifts.length == 1) {
                      selectedShift = _.availableShifts.first;
                    }
                    final String displayName =
                        selectedShift?.shiftType ?? storedShiftName ?? '-';
                    final inTimeRaw = selectedShift?.inTime ?? '-';
                    final outTimeRaw = selectedShift?.outTime ?? '-';

                    final String displayIn = _.formatToHoursMinutess(
                        DateTimeConversion.formatTimeStringWithIST(inTimeRaw));
                    final String displayOut = _.formatToHoursMinutess(
                        DateTimeConversion.formatTimeStringWithIST(outTimeRaw));

                    bool isEmptyDisplay(String? value) =>
                        value == null ||
                        value.trim().isEmpty ||
                        value == '-' ||
                        value == '--';

                    return (isEmptyDisplay(displayName) &&
                            isEmptyDisplay(displayIn) &&
                            isEmptyDisplay(displayOut))
                        ? const SizedBox.shrink()
                        : Container(
                            decoration: BoxDecoration(
                              color: AppColors.bottomBarBackColor,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          displayName,
                                          style: AppTextStyle.mediumNormalText
                                              .copyWith(
                                            color: AppColors.white,
                                            fontSize: 15,
                                            fontWeight: FontWeight.w400,
                                          ),
                                        ),
                                        Row(
                                          children: [
                                            Text(
                                              displayIn,
                                              style: AppTextStyle
                                                  .mediumNormalText
                                                  .copyWith(
                                                color: AppColors.white,
                                                fontSize: 13,
                                              ),
                                            ),
                                            4.width,
                                            Text(
                                              '-',
                                              style: AppTextStyle
                                                  .mediumNormalText
                                                  .copyWith(
                                                color: AppColors.white,
                                                fontSize: 13,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                            4.width,
                                            Text(
                                              displayOut,
                                              style: AppTextStyle
                                                  .mediumNormalText
                                                  .copyWith(
                                                color: AppColors.white,
                                                fontSize: 13,
                                              ),
                                            ),
                                          ],
                                        )
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                  },
                ),
              // _buildInfoRow(Icons.event_note, 'Total Day', attendance.totalDay ?? 'N/A'),
              // if (attendance.metadata != null) ...[
              //   _buildInfoRow(Icons.info_outline, 'Device', attendance.metadata!['DeviceName'] ?? 'N/A'),
              //   _buildInfoRow(Icons.fingerprint, 'Verification', attendance.metadata!['VerificationType'] ?? 'N/A'),
              // ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTextStyle.mediumNormalText.copyWith(
            color: AppColors.parentBgColor,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        8.height,
        ...children,
      ],
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.white54),
          8.width,
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: AppTextStyle.mediumNormalText.copyWith(
                color: Colors.white70,
                fontSize: 13,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: AppTextStyle.mediumNormalText.copyWith(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWorkPeriodsSection(List<WorkPeriod> workPeriods) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Work Periods (${workPeriods.length})',
          style: AppTextStyle.mediumNormalText.copyWith(
            color: AppColors.parentBgColor,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        8.height,
        ...workPeriods.asMap().entries.map((entry) {
          final index = entry.key;
          final period = entry.value;
          final isOpen = period.isOpen ?? false;

          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.bottomBarBackColor,
              borderRadius: BorderRadius.circular(8),
              border: isOpen ? Border.all(color: const Color(0xff3fe817), width: 1) : null,
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: isOpen ? const Color(0xff3fe817).withValues(alpha:0.2) : Colors.blue.withValues(alpha:0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '#${index + 1}',
                        style: AppTextStyle.mediumNormalText.copyWith(
                          color: isOpen ? const Color(0xff3fe817) : Colors.blue,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: isOpen ? const Color(0xff3fe817).withValues(alpha:0.2) : Colors.blue.withValues(alpha:0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        isOpen ? 'OPEN' : 'CLOSED',
                        style: AppTextStyle.mediumNormalText.copyWith(
                          color: isOpen ? const Color(0xff3fe817) : Colors.blue,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                8.height,
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Punch In',
                            style: AppTextStyle.mediumNormalText.copyWith(
                              color: Colors.white54,
                              fontSize: 11,
                            ),
                          ),
                          4.height,
                          Text(
                            _formatTimeOnly(period.punchInTime),
                            style: AppTextStyle.mediumNormalText.copyWith(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.arrow_forward, color: Colors.white38, size: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'Punch Out',
                            style: AppTextStyle.mediumNormalText.copyWith(
                              color: Colors.white54,
                              fontSize: 11,
                            ),
                          ),
                          4.height,
                          Text(
                            _formatTimeOnly(period.punchOutTime),
                            style: AppTextStyle.mediumNormalText.copyWith(
                              color: period.punchOutTime == null ? Colors.orange : Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildBreaksSection(List<Break> breaks) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Break Periods (${breaks.length})',
          style: AppTextStyle.mediumNormalText.copyWith(
            color: AppColors.parentBgColor,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        8.height,
        ...breaks.asMap().entries.map((entry) {
          final index = entry.key;
          final breakItem = entry.value;

          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.bottomBarBackColor,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xffff8c00).withValues(alpha:0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '#${index + 1}',
                    style: AppTextStyle.mediumNormalText.copyWith(
                      color: const Color(0xffff8c00),
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                12.width,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Break',
                        style: AppTextStyle.mediumNormalText.copyWith(
                          color: Colors.white54,
                          fontSize: 11,
                        ),
                      ),
                      4.height,
                      Text(
                        _formatTimeOnly(breakItem.breakTime),
                        style: AppTextStyle.mediumNormalText.copyWith(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward, color: Colors.white38, size: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Resume',
                        style: AppTextStyle.mediumNormalText.copyWith(
                          color: Colors.white54,
                          fontSize: 11,
                        ),
                      ),
                      4.height,
                      Text(
                        _formatTimeOnly(breakItem.resumeTime),
                        style: AppTextStyle.mediumNormalText.copyWith(
                          color: breakItem.resumeTime == null ? Colors.orange : Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  String _getDateDay(String dateStr) {
    if (dateStr.isEmpty) return '--';
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('dd').format(date);
    } catch (e) {
      return '--';
    }
  }

  String _formatDateFull(String dateStr) {
    if (dateStr.isEmpty) return 'N/A';
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('EEE, dd MMM yyyy').format(date);
    } catch (e) {
      return dateStr;
    }
  }

  String _formatDateTime(DateTime? dateTime) {
    if (dateTime == null) return 'N/A';
    try {
      return DateFormat('dd MMM yyyy, hh:mm a').format(dateTime.toLocal());
    } catch (e) {
      return 'Invalid Date';
    }
  }

  String _formatTimeOnly(DateTime? dateTime) {
    if (dateTime == null) return 'N/A';
    try {
      return DateFormat('hh:mm a').format(dateTime.toLocal());
    } catch (e) {
      return 'Invalid Time';
    }
  }

  Color _getStatusColor(String status) {
    final upperStatus = status.toUpperCase();
      if (upperStatus.contains('WO')) {
      return const Color(0xffffa1ad);
    }
    else if(upperStatus.contains('W')){
      return const Color(0xFFB85AFF);
    }
   else if (upperStatus.contains('P') ||
        upperStatus.contains('RR')) {
      return const Color(0xff3fe817);
    } 
    else if (upperStatus.contains('A')) {
      return const Color(0xffDC3545);
    } else if (upperStatus.contains('L') || upperStatus.contains('PL')) {
      return const Color(0xffFFC107);
    } else if (upperStatus.contains('H')) {
      return const Color(0xff4fc3f7);
    } else if (upperStatus.contains('CO')) {
      return const Color(0xff7c4dff);
    } 
    else if (upperStatus.toLowerCase().contains('pending')) {
      return const Color(0xff6dffde);
    } else {
      return Colors.white70;
    }
  }
}