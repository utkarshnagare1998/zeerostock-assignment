import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/features/bottom_nav_bar/bottom_nav_bar_controller.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/themes/app_text_style.dart';
import '../controller/time_table_calendar_controller.dart';

class TimetableScheduleCard extends StatelessWidget {
  final Map<String, dynamic> schedule;

  const TimetableScheduleCard({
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
      onTap: () => _showScheduleDetails(context, controller , bottomNavBarController),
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
              _buildStatusIndicator(lectureStatus),
            ],
          ),
        ),
      ),
    );
  }

  void _showScheduleDetails(BuildContext context,
      TimetableController controller, BottomNavBarController bottomController) {
    final status = getLectureStatus();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            schedule['subject']?.toString() ?? 'Class Details',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildDetailRow('Course', schedule['course']?.toString()),
                _buildDetailRow('Class', schedule['class']?.toString()),
                _buildDetailRow('Division', schedule['division']?.toString()),
                _buildDetailRow('Subject', schedule['subject']?.toString()),
                _buildDetailRow('Teacher', getTeacherFullName(schedule)),
                _buildDetailRow(
                    'Start Time', schedule['startTime']?.toString()),
                _buildDetailRow('End Time', schedule['endTime']?.toString()),
                // _buildDetailRow('Status', schedule['status'].toString(), ),
                _buildDetailRow(
                  'Status',
                  _getStatusText(status),
                  textColor: _getStatusColor(_getStatusText(status)),
                ),
              ],
            ),
          ),
          actions: [
            // Status P - Show Start Lecture button
            if (bottomController.hasPermissionAction('WT', 'start_lecture'))
              if (status == 'P') ...[
                ElevatedButton.icon(
                  onPressed: () async {
                    await controller.updateLectureStatuss(
                      lectureId: schedule['lectureId'],
                      status: 'I',
                    );
                  },
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Start Lecture'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                ),
              ] else ...[
                const SizedBox.shrink(),
              ],

            // Status I - Show Complete button
            if (bottomController.hasPermissionAction('WT', 'start_lecture'))
              if (status == 'I') ...[
                ElevatedButton.icon(
                  onPressed: () async {
                    await controller.updateLectureStatuss(
                      lectureId: schedule['lectureId'],
                      status: 'C',
                    );
                  },
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Complete Lecture'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                  ),
                ),
              ] else ...[
                const SizedBox.shrink(),
              ],

            // Status C - Show Completed indicator (no action button)
            if (status == 'C') ...[
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.green.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.check_circle,
                        color: Colors.green.shade700, size: 16),
                    const SizedBox(width: 4),
                    Text(
                      'Lecture Completed',
                      style: TextStyle(
                          color: Colors.green.shade700,
                          fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ],
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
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
            width: 80,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            child: Text(
              value ?? 'N/A',
              style: TextStyle(color: textColor ?? Colors.black87),
            ),
          ),
        ],
      ),
    );
  }

  // void _startLecture(BuildContext context) {
  //   // TODO: Implement API call to start lecture
  //   // After successful API call, update the status in controller
  //   Navigator.of(context).pop();
  //   ScaffoldMessenger.of(context).showSnackBar(
  //     const SnackBar(
  //       content: Text('Lecture started successfully'),
  //       backgroundColor: Colors.green,
  //     ),
  //   );
  // }

  // void _completeLecture(BuildContext context) {
  //   // TODO: Implement API call to complete lecture
  //   // After successful API call, update the status in controller
  //   Navigator.of(context).pop();
  //   ScaffoldMessenger.of(context).showSnackBar(
  //     const SnackBar(
  //       content: Text('Lecture completed successfully'),
  //       backgroundColor: Colors.blue,
  //     ),
  //   );
  // }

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
        return Colors.orange;

      case 'I':
      case 'IN PROGRESS':
        return Colors.green;

      case 'C':
      case 'COMPLETED':
        return Colors.blue;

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
      // Handle 24-hour format like "10:00" or "17:00"
      final parts = timeString.split(':');
      if (parts.length >= 2) {
        final hour = int.parse(parts[0]);
        final minute = int.parse(parts[1]);

        // Convert to 12-hour format
        final period = hour >= 12 ? 'PM' : 'AM';
        final displayHour = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);

        return '${displayHour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')} $period';
      }
    } catch (e) {
      // If parsing fails, return original string
    }

    return timeString;
  }

  Widget _buildClassDetails(bool isPast) {
    final teacherFullName = getTeacherFullName(schedule);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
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
                  '${schedule['course']} - ${schedule['class'] ?? 'N/A'} (${schedule['division'] ?? 'N/A'})',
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
        style: TextStyle(
          color: statusColor,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
