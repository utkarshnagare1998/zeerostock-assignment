import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:get/get.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/extension/sized_box_extension.dart';
import '../../../utils/themes/app_text_style.dart';
import '../controller/hostel_attendance_controller.dart';
import '../model/hostel_attendance_data_model.dart';
import '../view/hostel_user_attendance_screen.dart';

class HostelAttendanceCard extends StatelessWidget {
  final Datum student;
  final int index;

  const HostelAttendanceCard({
    super.key,
    required this.student,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<HostelAttendanceController>();
    final hostelAddmissionId = student.hostelAddmissionId ?? '';

    return GetBuilder<HostelAttendanceController>(
      id: 'attendance_$hostelAddmissionId',
      builder: (_) {
        final attendanceStatus = controller.getAttendanceStatus(hostelAddmissionId);
        final isMarked = controller.isAttendanceMarked(hostelAddmissionId);

        return Slidable(
          key: ValueKey('attendance_card_$hostelAddmissionId'),
          enabled: false,
          child: GestureDetector(
            onTap: () {
              if (student.userId != null) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => HostelUserAttendanceScreen(
                      userId: student.userId!,
                    ),
                  ),
                );
              }
            },
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.cardBackgroundColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: _getBorderColor(attendanceStatus),
                  width: isMarked ? 2.5 : 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: AppColors.parentBgColor.withOpacity(0.15),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.parentBgColor.withOpacity(0.3),
                                  width: 2,
                                ),
                              ),
                              child: const Icon(
                                Icons.person,
                                color: AppColors.parentBgColor,
                                size: 24,
                              ),
                            ),
                            12.width,
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    student.user?.name ?? 'Unknown Student',
                                    style: AppTextStyle.mediumHeader.copyWith(
                                      color: AppColors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  4.height,
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.badge,
                                        size: 12,
                                        color: AppColors.hintTextColor,
                                      ),
                                      4.width,
                                      Text(
                                        'ID: ${student.uniqueNo ?? 'N/A'}',
                                        style: AppTextStyle.smallHeader.copyWith(
                                          color: AppColors.hintTextColor,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        14.height,

                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.backgroundColor.withOpacity(0.3),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppColors.divideColor.withOpacity(0.2),
                            ),
                          ),
                          child: Column(
                            children: [
                              _buildInfoRow(
                                icon: Icons.apartment,
                                label: 'Building',
                                value: student.hostelBuilding?.name ?? 'N/A',
                                iconColor: AppColors.brushOranageColor,
                              ),
                              8.height,
                              _buildInfoRow(
                                icon: Icons.layers,
                                label: 'Floor',
                                value: student.hostelFloor?.name ?? 'N/A',
                                iconColor: Colors.purple,
                              ),
                              8.height,
                              _buildInfoRow(
                                icon: Icons.meeting_room,
                                label: 'Room',
                                value: student.hostelRoom?.roomName ?? 'N/A',
                                iconColor: AppColors.greenColor,
                              ),
                            ],
                          ),
                        ),

                        14.height,
                        _buildDynamicAttendanceButtons(
                          hostelAddmissionId,
                          attendanceStatus,
                          controller,
                        ),
                      ],
                    ),
                  ),

                  if (isMarked)
                    Positioned(
                      top: 12,
                      right: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: _getStatusColor(attendanceStatus),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: _getStatusColor(attendanceStatus).withOpacity(0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _getStatusIcon(attendanceStatus),
                              color: Colors.white,
                              size: 14,
                            ),
                            5.width,
                            Text(
                              _getStatusText(attendanceStatus),
                              style: AppTextStyle.smallHeader.copyWith(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildDynamicAttendanceButtons(
    String hostelAddmissionId,
    String? currentStatus,
    HostelAttendanceController controller,
  ) {
    final bool isPresent = currentStatus == 'P' || currentStatus == 'FH' || currentStatus == 'SH';
    final bool isAbsent = currentStatus == 'A';
    final bool isFirstHalf = currentStatus == 'FH';
    final bool isSecondHalf = currentStatus == 'SH';

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 44,
                child: ElevatedButton.icon(
                  onPressed: isPresent
                      ? null
                      : () {
                          controller.markAttendance(hostelAddmissionId, 'P');
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isPresent
                        ? AppColors.greenColor.withOpacity(0.3)
                        : AppColors.greenColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 2,
                  ),
                  icon: const Icon(
                    Icons.check_circle,
                    color: Colors.white,
                    size: 18,
                  ),
                  label: Text(
                    'Present',
                    style: AppTextStyle.mediumHeader.copyWith(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
            12.width,
            Expanded(
              child: SizedBox(
                height: 44,
                child: ElevatedButton.icon(
                  onPressed: isAbsent
                      ? null
                      : () {
                          controller.markAttendance(hostelAddmissionId, 'A');
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isAbsent
                        ? AppColors.redColorDark.withOpacity(0.3)
                        : AppColors.redColorDark,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 2,
                  ),
                  icon: const Icon(
                    Icons.cancel,
                    color: Colors.white,
                    size: 18,
                  ),
                  label: Text(
                    'Absent',
                    style: AppTextStyle.mediumHeader.copyWith(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        if (isPresent) ...[
          12.height,
          Row(
            children: [
              Expanded(
                child: _buildHalfDayOption(
                  label: 'First Half',
                  abbreviation: 'FH',
                  isSelected: isFirstHalf,
                  onTap: () {
                    if (isFirstHalf) {
                      controller.setHalfAttendance(hostelAddmissionId, 'P');
                    } else {
                      controller.setHalfAttendance(hostelAddmissionId, 'FH');
                    }
                  },
                ),
              ),
              12.width,
              Expanded(
                child: _buildHalfDayOption(
                  label: 'Second Half',
                  abbreviation: 'SH',
                  isSelected: isSecondHalf,
                  onTap: () {
                    if (isSecondHalf) {
                      controller.setHalfAttendance(hostelAddmissionId, 'P');
                    } else {
                      controller.setHalfAttendance(hostelAddmissionId, 'SH');
                    }
                  },
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildHalfDayOption({
    required String label,
    required String abbreviation,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
        decoration: BoxDecoration(
          gradient: isSelected
              ? LinearGradient(
                  colors: [
                    AppColors.greenColor.withOpacity(0.8),
                    AppColors.greenColor,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: isSelected 
              ? null 
              : AppColors.backgroundColor.withOpacity(0.3),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? AppColors.greenColor
                : AppColors.divideColor.withOpacity(0.3),
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.greenColor.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: isSelected 
                    ? Colors.white 
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(5),
                border: Border.all(
                  color: isSelected 
                      ? Colors.white 
                      : AppColors.hintTextColor.withOpacity(0.5),
                  width: 2,
                ),
              ),
              child: isSelected
                  ? Icon(
                      Icons.check,
                      size: 14,
                      color: AppColors.greenColor,
                    )
                  : null,
            ),
            8.width,
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    style: AppTextStyle.mediumHeader.copyWith(
                      color: isSelected 
                          ? Colors.white 
                          : AppColors.white.withOpacity(0.7),
                      fontSize: 13,
                      fontWeight: isSelected 
                          ? FontWeight.w700 
                          : FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  2.height,
                  Text(
                    abbreviation,
                    style: AppTextStyle.smallHeader.copyWith(
                      color: isSelected 
                          ? Colors.white.withOpacity(0.9) 
                          : AppColors.hintTextColor,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ignore: unused_element
  Widget _buildAttendanceStatus(String? status, String hostelAddmissionId, HostelAttendanceController controller) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _getStatusColor(status).withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _getStatusColor(status).withOpacity(0.4),
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: _getStatusColor(status),
              shape: BoxShape.circle,
            ),
            child: Icon(
              _getStatusIcon(status),
              color: Colors.white,
              size: 16,
            ),
          ),
          12.width,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Marked as ${_getStatusText(status)}',
                  style: AppTextStyle.mediumHeader.copyWith(
                    color: AppColors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                4.height,
                Text(
                  'Tap to change attendance',
                  style: AppTextStyle.smallHeader.copyWith(
                    color: AppColors.hintTextColor,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {
              Get.dialog(
                AlertDialog(
                  backgroundColor: AppColors.cardBackgroundColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  title: Text(
                    'Change Attendance',
                    style: AppTextStyle.mediumHeader.copyWith(
                      color: AppColors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Select new attendance status for ${student.user?.name ?? 'this student'}:',
                        style: AppTextStyle.mediumNormalText.copyWith(
                          color: AppColors.hintTextColor,
                          fontSize: 14,
                        ),
                      ),
                      20.height,
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () {
                                controller.markAttendance(hostelAddmissionId, 'P');
                                Get.back();
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.greenColor,
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              icon: const Icon(Icons.check_circle, size: 18),
                              label: const Text('Present'),
                            ),
                          ),
                          12.width,
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () {
                                controller.markAttendance(hostelAddmissionId, 'A');
                                Get.back();
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.redColorDark,
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              icon: const Icon(Icons.cancel, size: 18),
                              label: const Text('Absent'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Get.back(),
                      child: Text(
                        'Cancel',
                        style: AppTextStyle.mediumHeader.copyWith(
                          color: AppColors.hintTextColor,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
            icon: const Icon(
              Icons.edit,
              color: AppColors.blueColor,
              size: 18,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
    required Color iconColor,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: iconColor.withOpacity(0.15),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Icon(
            icon,
            size: 14,
            color: iconColor,
          ),
        ),
        8.width,
        Text(
          '$label: ',
          style: AppTextStyle.smallHeader.copyWith(
            color: AppColors.hintTextColor,
            fontSize: 12,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: AppTextStyle.mediumHeader.copyWith(
              color: AppColors.white,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Color _getBorderColor(String? status) {
    if (status == null) return AppColors.divideColor.withOpacity(0.2);

    switch (status) {
      case 'P':
      case 'FH':
      case 'SH':
        return AppColors.greenColor;
      case 'A':
        return AppColors.redColorDark;
      default:
        return AppColors.divideColor.withOpacity(0.2);
    }
  }

  Color _getStatusColor(String? status) {
    switch (status) {
      case 'P':
      case 'FH':
      case 'SH':
        return AppColors.greenColor;
      case 'A':
        return AppColors.redColorDark;
      default:
        return AppColors.hintTextColor;
    }
  }

  IconData _getStatusIcon(String? status) {
    switch (status) {
      case 'P':
      case 'FH':
      case 'SH':
        return Icons.check_circle;
      case 'A':
        return Icons.cancel;
      default:
        return Icons.help_outline;
    }
  }

  String _getStatusText(String? status) {
    switch (status) {
      case 'P':
      case 'FH':
      case 'SH':
        return 'PRESENT';
      case 'A':
        return 'ABSENT';
      default:
        return 'UNKNOWN';
    }
  }
}