
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/features/bottom_nav_bar/bottom_nav_bar_controller.dart';
import 'package:office_book_app/features/document/model/document_model.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/widgets/buttons/primary_elevated_button.dart';
import 'package:office_book_app/utils/widgets/title_dropdown_widget/title_dropdown.dart';
import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/themes/app_text_style.dart';
import '../../../utils/constants/app_strings.dart';
import '../../dashboard/controller/attendance_regularization_controller.dart';
import '../controller/time_table_calendar_controller.dart';

class TimetableScheduleCard extends StatelessWidget {
  final Map<String, dynamic> schedule;
  final TimetableController timetableController =
      Get.put(TimetableController());

  TimetableScheduleCard({
    Key? key,
    required this.schedule,
  }) : super(key: key);

  /// Helper function to safely get teacher full name
  String getTeacherFullName(Map<String, dynamic> schedule) {
    final teacher = schedule['teacher'];

    if (teacher == null || teacher.toString().trim().isEmpty) return 'N/A';

    if (teacher is Map<String, dynamic>) {
      final firstName = teacher['firstName']?.toString() ?? '';
      final lastName = teacher['lastName']?.toString() ?? '';
      final fullName = '$firstName $lastName'.trim();
      return fullName.isEmpty ? 'N/A' : fullName;
    }

    if (teacher is List) {
      final teachers = teacher
          .map((t) {
            if (t is Map<String, dynamic>) {
              final f = t['firstName']?.toString() ?? '';
              final l = t['lastName']?.toString() ?? '';
              return '$f $l'.trim();
            }
            return t.toString();
          })
          .where((name) => name.isNotEmpty)
          .toList();
      return teachers.isEmpty ? 'N/A' : teachers.join(', ');
    }

    return teacher.toString().trim().isEmpty ? 'N/A' : teacher.toString();
  }

  /// Get lecture status with fallback
  String getLectureStatus() {
    final status = schedule['status'];

    if (status == null) return '';

    if (status is String) {
      return status.trim().toUpperCase();
    } else {
      final str = status.toString();
      return str.contains('.')
          ? str.split('.').last.toUpperCase()
          : str.toUpperCase();
    }
  }

  @override
  Widget build(BuildContext context) {
    final TimetableController controller = Get.find<TimetableController>();
    final BottomNavBarController bottomNavBarController =
        Get.find<BottomNavBarController>();
    final bool isNow = schedule['isCurrentTime'] ?? false;
    final bool isPast = schedule['isPast'] ?? false;
    final String lectureStatus = getLectureStatus();

    return GestureDetector(
      onTap: () async {
        await controller
            .getLectureDetails(schedule['lectureId']?.toString() ?? '--');
        await controller.getChapterDetails(
            schedule['subject']?.toString() ?? 'Class Details');
        _showScheduleDetails(context, controller, bottomNavBarController);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: isNow
              ? AppColors.parentBgColor.withOpacity(0.1)
              : AppColors.cardBackgroundColor,
          borderRadius: BorderRadius.circular(15),
          border: isNow
              ? Border.all(color: AppColors.parentBgColor, width: 2)
              : null,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              _buildTimeIndicator(isNow, isPast, lectureStatus),
              15.width,
              _buildTimeSection(),
              20.width,
              Expanded(child: _buildClassDetails(isPast)),
            ],
          ),
        ),
      ),
    );
  }

  void _showScheduleDetails(
    BuildContext context,
    TimetableController controller,
    BottomNavBarController bottomController,
  ) {
    final status = getLectureStatus();
    
    if (controller.isLectureStarted(schedule['lectureId']?.toString() ?? '')) {
      final startedAt = controller.timeTableLectureData?.lecture?.startedAt;
      if (startedAt != null && startedAt.isNotEmpty) {
        try {
          final parts = startedAt.split(':');
          if (parts.length >= 2) {
            final hour = int.parse(parts[0]);
            final minute = int.parse(parts[1]);
            controller.startTime = TimeOfDay(hour: hour, minute: minute);
            controller.update([TimetableController.timePickerWidgetKey]);
          }
        } catch (e) {}
      }
    }
    
    final lectureId = schedule['lectureId']?.toString();
    if (lectureId != null) {
            if (controller.timeTableLectureData?.lecture?.chapterId != null) {
        final chapterId = controller.timeTableLectureData!.lecture!.chapterId.toString();
        final chapterName = controller.chapterIdByName[chapterId];
        if (chapterName != null) {
          controller.selectedChapterId = chapterId;
          controller.selectedChapterName = chapterName;
          controller.update([TimetableController.timeTebalchapterKey]);
        }
      }
      else {
        final storedChapterId = GetStorage().read("chapter_$lectureId");
        if (storedChapterId != null) {
          final chapterName = controller.chapterIdByName[storedChapterId.toString()];
          if (chapterName != null) {
            controller.selectedChapterId = storedChapterId.toString();
            controller.selectedChapterName = chapterName;
            controller.update([TimetableController.timeTebalchapterKey]);
          }
        }
      }
    }

    bool showStartLectureSection() {
  final lectureId = schedule['lectureId']?.toString() ?? '';
  final endTime = schedule['endTime']?.toString();
  final statusUpper = (controller.timeTableLectureData?.lecture?.status?.toUpperCase() ?? getLectureStatus());
  if (statusUpper == 'C' || statusUpper == 'COMPLETED') return false;

  if (controller.isLectureStarted(lectureId)) return false;

  if (!controller.isLectureStarted(lectureId) &&
      controller.isLectureEnded(endTime)) return false;

  return controller.isLectureStartTimeReached(schedule['startTime']?.toString()) &&
      controller.isToday(schedule['date']?.toString());
}

    bool showChapterDropdown() {
      final lectureId = schedule['lectureId']?.toString() ?? '';
      final endTime = schedule['endTime']?.toString();
      final statusUpper = (controller.timeTableLectureData?.lecture?.status?.toUpperCase() ?? getLectureStatus());
      if (statusUpper == 'C' || statusUpper == 'COMPLETED') return false;
      if (controller.isLectureStarted(lectureId)) return false;
      
      if (!controller.isLectureStarted(lectureId) && controller.isLectureEnded(endTime)) return false;
      
      return controller.getChapterList.isNotEmpty && 
             !controller.getChapterList.any((item) => item['id'] == 'NA');
    }

    bool showTimeFields() {
      final lectureId = schedule['lectureId']?.toString() ?? '';
      final endTime = schedule['endTime']?.toString();
      final statusUpper = (controller.timeTableLectureData?.lecture?.status?.toUpperCase() ?? getLectureStatus());
      
      final isStarted = controller.isLectureStarted(lectureId);
      final isEnded = controller.isLectureEnded(endTime);
      
      if (statusUpper == 'C' || statusUpper == 'COMPLETED') return false;
          
      return isStarted && isEnded;
    }
        bool showEndLectureButton() {
      final status = getLectureStatus();
      final endTime = schedule['endTime']?.toString();
      final scheduleDate = schedule['date']?.toString();
      if (endTime == null || endTime.isEmpty || scheduleDate == null)
        return false;

      // Check if today is the same as schedule date
      final today = DateTime.now();
      final scheduledDate = DateTime.tryParse(scheduleDate);
      if (scheduledDate == null) return false;

      bool isToday = today.year == scheduledDate.year &&
          today.month == scheduledDate.month &&
          today.day == scheduledDate.day;

      if (!isToday) return false;

      // Current time in minutes
      final now = TimeOfDay.now();
      final nowMinutes = now.hour * 60 + now.minute;

      // Parse endTime from schedule (format "HH:mm")
      final parts = endTime.split(':');
      if (parts.length != 2) return false;

      int endHour = int.tryParse(parts[0]) ?? 0;
      int endMinute = int.tryParse(parts[1]) ?? 0;
      int endTimeMinutes = endHour * 60 + endMinute;

      return bottomController.hasPermissionAction('WT', 'start_lecture') &&
          controller.isLectureStarted(schedule['lectureId']?.toString() ?? '') &&
          status == 'I' &&
          nowMinutes < endTimeMinutes;
    }

    bool showAnyButtons() {
      final lectureId = schedule['lectureId']?.toString() ?? '';
      final endTime = schedule['endTime']?.toString();
      final statusUpper = (controller.timeTableLectureData?.lecture?.status?.toUpperCase() ?? getLectureStatus());
      
      if (statusUpper == 'C' || statusUpper == 'COMPLETED') {
        return false;
      }

      if (!controller.isLectureStarted(lectureId) && controller.isLectureEnded(endTime)) {
        return false;
      }
       return showStartLectureSection() || showEndLectureButton() || showTimeFields();
    }

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          actionsAlignment: MainAxisAlignment.spaceBetween,
          backgroundColor: AppColors.cardBackgroundColor,
          contentPadding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
          actionsPadding: const EdgeInsets.only(top: 8, right: 16, left: 16, bottom: 12),
          title: Text(
            schedule['subject']?.toString() ?? 'Class Details',
            style: AppTextStyle.largeHeader.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.white,
              fontSize: 25,
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildDetailRow('Course', schedule['course']?.toString(),
                    textColor: const Color(0xFFFFFFFF)),
                _buildDetailRow('Class', schedule['class']?.toString(),
                    textColor: AppColors.white),
                (schedule['division'] != null &&
                        schedule['division'].toString().isNotEmpty)
                    ? _buildDetailRow(
                        'Division',
                        schedule['division'].toString(),
                        textColor: AppColors.white,
                      )
                    : const SizedBox.shrink(),
                _buildDetailRow(
                    'Date', controller.formatDate(schedule['date']?.toString()),
                    textColor: AppColors.white),
                _buildDetailRow('Teacher', getTeacherFullName(schedule),
                    textColor: AppColors.white),
                  GetBuilder<TimetableController>(
                    id: TimetableController.timeTebalchapterKey,
                    builder: (controller) {
                      final lectureId = schedule['lectureId']?.toString() ?? '';
                      final status = controller.timeTableLectureData?.lecture?.status?.toUpperCase();
                      final hasStarted = controller.isLectureStarted(lectureId) || status == 'C';

                      if (!hasStarted) {
                        return const SizedBox.shrink();
                      }

                      String? chapterName;

                      if (controller.timeTableLectureData?.lecture?.chapterId != null) {
                        final chapterId = controller.timeTableLectureData!.lecture!.chapterId.toString();
                        chapterName = controller.chapterIdByName[chapterId];
                      } else if (controller.selectedChapterName != null && controller.selectedChapterName!.isNotEmpty) {
                        chapterName = controller.selectedChapterName;
                      } else {
                        final storedChapterId = GetStorage().read("chapter_$lectureId");
                        if (storedChapterId != null) {
                          chapterName = controller.chapterIdByName[storedChapterId.toString()];
                        }
                      }

                      if (chapterName != null && chapterName.isNotEmpty) {
                        return _buildDetailRow(
                          'Chapter',
                          chapterName,
                          textColor: AppColors.white,
                        );
                      }

                      return const SizedBox.shrink();
                    },
                  ),


                _buildDetailRow('Start Time',
                    _formatTime(schedule['startTime']?.toString()),
                    textColor: AppColors.white),
                _buildDetailRow(
                    'End Time', _formatTime(schedule['endTime']?.toString()),
                    textColor: AppColors.white),
                _buildDetailRow(
                  'Status',
                  _getStatusText(status),
                  textColor: _getStatusColor(_getStatusText(status)),
                ),
                GetBuilder<TimetableController>(
                  builder: (controller) {
                    final completedtime =
                        controller.timeTableLectureData?.lecture?.completedAt;

                    if (completedtime == null || completedtime.isEmpty) {
                      return const SizedBox.shrink();
                    }

                    final starttime =
                        controller.timeTableLectureData?.lecture?.startedAt;

                    if (starttime == null || starttime.isEmpty) {
                      return const SizedBox.shrink();
                    }

                    return _buildDetailRow(
                      'Started At',
                      controller.formatStartAtTime(starttime),
                      textColor: AppColors.white,
                    );
                  },
                ),
                GetBuilder<TimetableController>(
                  builder: (controller) {
                    final completedtime =
                        controller.timeTableLectureData?.lecture?.completedAt;

                    if (completedtime == null || completedtime.isEmpty) {
                      return const SizedBox.shrink();
                    }

                    return _buildDetailRow(
                      'Completed At',
                      controller.formatStartAtTime(completedtime),
                      textColor: AppColors.white,
                    );
                  },
                ),
                GetBuilder<TimetableController>(
                  builder: (controller) {
                    final duration = controller
                        .timeTableLectureData?.lecture?.lectureDuration;

                    if (duration == null || duration.isEmpty) {
                      return const SizedBox.shrink();
                    }

                    return _buildDetailRow(
                      'Duration',
                      controller.lectureDuration(duration),
                      textColor: AppColors.white,
                    );
                  },
                ),

               if (showStartLectureSection()) ...[
                10.height,
                if (showChapterDropdown()) ...[
                  GetBuilder<TimetableController>(
                    id: TimetableController.timeTebalchapterKey,
                    builder: (controller) {
                      final dropdownChapterItems = controller.getChapterList;
                      final selectedValue = dropdownChapterItems.any(
                              (e) => e['id'] == controller.selectedChapterId)
                          ? controller.selectedChapterId
                          : null;
                      return TitleDropdown(
                        isDence: true,
                        title: "Select Chapter:",
                        textStyle: AppTextStyle.largeNormalText
                            .copyWith(color: AppColors.white),
                        items: controller
                            .getChapterList, 
                        selectedValue: selectedValue,

                        onChanged: (value) {
                          if (value == "NA") return;
                          controller.selectChapter(value.toString());
                          controller.update([TimetableController.timeTebalchapterKey]);
                        },
                        hintTextColor: AppColors.white,
                        isSearchable: true,
                        hintText: "Select Chapter",
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                      );
                    },
                  ),
                  10.height,
                ],
                ],
                
                if (showTimeFields()) ...[
                  6.height,
                  Row(
                    children: [
                      _buildTimePicker('Start Time', true, context),
                      _buildTimePicker('End Time', false, context),
                    ],
                  ),
                ],
              ],
            ),
          ),
          actions: [
            if (showAnyButtons())
              Row(
                children: [
                if (showStartLectureSection())
                  ElevatedButton(
                    onPressed: () async {
                      String? chapterId = controller.selectedChapterId;
                      if (!showChapterDropdown()) {
                        chapterId = null;
                      }
                      
                      await controller.updateLectureStatuss(
                        lectureId: schedule['lectureId'],
                        status: 'I',
                        selectedChapterId: chapterId ?? '',
                      );
                    },
                    child: Text('Start Lecture',
                        style: AppTextStyle.hintStyle.copyWith(
                            color: AppColors.white,
                            fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.whiteLight,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                      elevation: 3,
                    ),
                  ),

                // Complete Lecture Button
                if (showEndLectureButton())
                  ElevatedButton(
                    onPressed: () async {
                      await controller.updateLectureStatuss(
                        lectureId: schedule['lectureId'],
                        status: 'C',
                      );
                    },
                    child: Text('End Lecture',
                        style: AppTextStyle.hintStyle.copyWith(
                            color: AppColors.white,
                            fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.whiteLight,
                      foregroundColor: AppColors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                      elevation: 3,
                    ),
                  ),

                if (showTimeFields())
                  ElevatedButton(
                    onPressed: () async {
                      if (timetableController.startTime == null || timetableController.endTime == null) {
                        return;
                      }
                      final completedAtTime = timetableController.getCompletedAtTime();
                      await controller.updateLectureStatuss(
                        lectureId: schedule['lectureId'],
                        status: 'C',
                        completedAt: completedAtTime, 
                      );
                    },
                    child: Text('Lecture Complete',
                        style: AppTextStyle.hintStyle.copyWith(
                            color: AppColors.white,
                            fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.parentBgColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4), 
                      minimumSize: const Size(0, 40), // 
                      elevation: 3,
                    ),
                  ),

                const Spacer(),

                // Cancel Button
                TextButton(
                  style: TextButton.styleFrom(
                    backgroundColor: Colors.white.withOpacity(0.2),
                    padding: const EdgeInsets.symmetric(horizontal: 27),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                      side: const BorderSide(
                        color: AppColors.white,
                        width: 1.0,
                      ),
                    ),
                  ),
                  child: Text(
                    'Cancel',
                    style: AppTextStyle.hintStyle.copyWith(
                      color: AppColors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  onPressed: () {
                    Navigator.of(context).pop(false);
                    controller.selectedAsset = null;
                    timetableController.clearTimeSelections();
                    controller.selectedChapterId = null;
                    controller.selectedChapterName = null;
                  },
                ),
              ],
            )
            else
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    style: TextButton.styleFrom(
                      backgroundColor: Colors.white.withOpacity(0.2),
                      padding: const EdgeInsets.symmetric(horizontal: 27),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                        side: const BorderSide(
                          color: AppColors.white,
                          width: 1.0,
                        ),
                      ),
                    ),
                    child: Text(
                      'Cancle',
                      style: AppTextStyle.hintStyle.copyWith(
                        color: AppColors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    onPressed: () {
                      Navigator.of(context).pop(false);
                      controller.selectedAsset = null;
                      timetableController.clearTimeSelections();
                      controller.selectedChapterId = null;
                      controller.selectedChapterName = null;
                    },
                  ),
                ],
              ),
          ],
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String? value, {Color? textColor}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(
              '$label:',
              style: AppTextStyle.hintStyle.copyWith(
                  fontWeight: FontWeight.w500, color: AppColors.white),
            ),
          ),
          15.width,
          Expanded(
            child: Text(
              value ?? '--',
              style: AppTextStyle.hintStyle
                  .copyWith(color: textColor ?? Colors.black87),
            ),
          ),
        ],
      ),
    );
  }

  String _getStatusText(String status) {
    switch (status.toUpperCase()) {
      case 'P':
      case 'PENDING':
        return 'Pending';

      case 'I':
      case 'IN PROGRESS':
        return 'In Progress';

      case 'C':
      case 'COMPLETED':
        return 'Completed';

      default:
        return 'Unknown ($status)';
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toUpperCase()) {
      case 'P':
      case 'PENDING':
        return AppColors.whiteLight;

      case 'I':
      case 'IN PROGRESS':
        return AppColors.outButtonColor;

      case 'C':
      case 'COMPLETED':
        return AppColors.parentBgColor;

      default:
        return Colors.grey;
    }
  }

  Widget _buildTimeIndicator(bool isNow, bool isPast, String status) {
    Color indicatorColor;

    if (isPast) {
      indicatorColor = AppColors.textGreyColor.withOpacity(0.3);
    } else if (isNow) {
      indicatorColor = AppColors.parentBgColor;
    } else {
      // Use status-based color for future classes
      indicatorColor = _getStatusColor(status);
    }

    return Container(
      width: 4,
      height: 60,
      decoration: BoxDecoration(
        color: indicatorColor,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }

  Widget _buildTimeSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _formatTime(schedule['startTime']?.toString()),
          style: AppTextStyle.mediumNormalText.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.textGreyColor,
          ),
        ),
        2.height,
        Text(
          _formatTime(schedule['endTime']?.toString()),
          style: AppTextStyle.mediumNormalText.copyWith(
            fontSize: 12,
            color: AppColors.textGreyColor,
          ),
        ),
      ],
    );
  }

  String _formatTime(String? timeString) {
    if (timeString == null || timeString.isEmpty) return 'N/A';

    try {
      final parts = timeString.split(':');
      if (parts.length >= 2) {
        final hour = int.parse(parts[0]);
        final minute = int.parse(parts[1]);

        final period = hour >= 12 ? 'PM' : 'AM';
        final displayHour = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);

        return '${displayHour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')} $period';
      }
    } catch (e) {}

    return timeString;
  }

  Widget _buildClassDetails(bool isPast) {
    final teacherFullName = getTeacherFullName(schedule);
    final String lectureStatus = getLectureStatus();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                schedule['subject']?.toString() ?? 'Unknown Subject',
                style: AppTextStyle.mediumNormalText.copyWith(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: isPast
                      ? AppColors.textGreyColor.withOpacity(0.6)
                      : AppColors.textGreyColor,
                ),
                maxLines: 2,
               overflow: TextOverflow.ellipsis,
               softWrap: true,
              ),
            ),
            _buildStatusIndicator(lectureStatus),
          ],
        ),
        5.height,
        if (schedule['course'] != null &&
            schedule['course'].toString().isNotEmpty) ...[
          Row(
            children: [
              const Icon(Icons.school_outlined,
                  size: 16, color: AppColors.textGreyColor),
              5.width,
              Expanded(
                child: Text(
                  '${schedule['course']} - ${schedule['class'] ?? 'N/A'}'
                  '${schedule['division'] != null && schedule['division'].toString().isNotEmpty ? ' (${schedule['division']})' : ''}',
                  style: AppTextStyle.mediumNormalText.copyWith(
                    fontSize: 13,
                    color: AppColors.textGreyColor,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          5.height,
        ],
        if (teacherFullName != 'N/A') ...[
          Row(
            children: [
              const Icon(Icons.person_outline,
                  size: 16, color: AppColors.textGreyColor),
              5.width,
              Expanded(
                child: Text(
                  teacherFullName,
                  style: AppTextStyle.mediumNormalText.copyWith(
                    fontSize: 14,
                    color: AppColors.textGreyColor,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildStatusIndicator(String status) {
    final statusColor = _getStatusColor(status);
    final statusText = _getStatusText(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: statusColor.withOpacity(0.3)),
      ),
      child: Text(
        statusText,
        style: AppTextStyle.largeHeader.copyWith(
          color: statusColor,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  
  Widget _buildTimePicker(
      String label, bool isStartTime, BuildContext context) {
    return Expanded(
      child: Padding(
        padding: EdgeInsets.only(
            right: isStartTime ? 8.0 : 0, left: isStartTime ? 0 : 8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: label,
                    style: AppTextStyle.largeHeader.copyWith(fontSize: 14, color: Colors.white),
                  ),
                  if (!isStartTime)
                    TextSpan(
                      text: ' *',
                      style: AppTextStyle.largeHeader.copyWith(
                        fontSize: 14,
                        color: AppColors.redColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                ],
              ),
            ),
            10.height,
            GestureDetector(
              onTap: () {
                // If it's the start time field and lecture is in progress, don't allow editing
                if (isStartTime && timetableController.isLectureStarted(schedule['lectureId']?.toString() ?? '')) {
                  return;
                }
                timetableController.pickTime(
                    isStartTime: isStartTime, context: context);
              },
              child: GetBuilder<TimetableController>(
                id: TimetableController.timePickerWidgetKey,
                builder: (controller) {
                  TimeOfDay? selectedTime;
                  String displayTime = "--:--";
                  
                  if (isStartTime) {
                    // For start time, show the started at time if lecture is in progress
                    if (timetableController.isLectureStarted(schedule['lectureId']?.toString() ?? '')) {
                      final startedAt = timetableController.timeTableLectureData?.lecture?.startedAt;
                      if (startedAt != null && startedAt.isNotEmpty) {
                        displayTime = timetableController.formatStartAtTime(startedAt);
                      }
                    } else {
                      selectedTime = timetableController.startTime;
                      displayTime = selectedTime != null
                          ? selectedTime.format(context).split(" ")[0]
                          : "--:--";
                    }
                  } else {
                    selectedTime = timetableController.endTime;
                    if (selectedTime != null) {
                      final hour12 = (selectedTime.hourOfPeriod == 0) ? 12 : selectedTime.hourOfPeriod;
                      final minuteStr = selectedTime.minute.toString().padLeft(2, '0');
                      final period = selectedTime.period == DayPeriod.am ? 'AM' : 'PM';
                      displayTime = '$hour12:$minuteStr $period';
                    } else {
                      displayTime = "--:--";
                    }
                  }
                  
                  final errorMessage = !isStartTime ? timetableController.errorMessage : '';
                  final isReadOnly = isStartTime && timetableController.isLectureStarted(schedule['lectureId']?.toString() ?? '');
                  
                  return Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            vertical: 8, horizontal: 12),
                        decoration: BoxDecoration(
                          color: isReadOnly 
                              ? AppColors.bottomBarBackColor
                              : AppColors.bottomBarBackColor,
                          border: Border.all(color: AppColors.textGreyColor),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              displayTime,
                              style: AppTextStyle.mediumNormalText.copyWith(
                                  fontSize: 16, 
                                  color: isReadOnly 
                                      ? AppColors.textGreyColor
                                      : AppColors.textGreyColor),
                            ),
                            if (!isReadOnly && isStartTime) Row(
                              children: [
                                Text(
                                  AppStrings.amText,
                                  style: AppTextStyle.mediumNormalText.copyWith(
                                    color: selectedTime != null &&
                                            selectedTime.period == DayPeriod.am
                                        ? AppColors.parentBgColor
                                        : Colors.grey,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  "|",
                                  style: AppTextStyle.mediumNormalText.copyWith(
                                    color: Colors.grey,
                                  ),
                                ),
                                Text(
                                  AppStrings.pmText,
                                  style: AppTextStyle.mediumNormalText.copyWith(
                                    color: selectedTime != null &&
                                            selectedTime.period == DayPeriod.pm
                                        ? AppColors.parentBgColor
                                        : Colors.grey,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        height: 40,
                        child: !isStartTime && errorMessage.isNotEmpty
                            ? Align(
                                key: const ValueKey('end_time_error'),
                                alignment: Alignment.centerLeft,
                                child: Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: Text(
                                    errorMessage,
                                    style: AppTextStyle.mediumHeader.copyWith(
                                      color: Colors.redAccent,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
