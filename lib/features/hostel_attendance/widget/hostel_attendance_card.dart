import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:get/get.dart';
import 'package:office_book_app/features/bottom_nav_bar/bottom_nav_bar_controller.dart';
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
    final BottomNavBarController bottomNavBarController = Get.find<BottomNavBarController>();

    return GetBuilder<HostelAttendanceController>(
      id: 'attendance_$hostelAddmissionId',
      builder: (_) {
        final attendanceStatus = controller.getAttendanceStatus(hostelAddmissionId);
        final isMarked = controller.isAttendanceMarked(hostelAddmissionId);

        return Slidable(
          key: ValueKey('attendance_card_$hostelAddmissionId'),
          enabled: false,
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
                                Padding(
                                  padding: EdgeInsets.only(right: isMarked ? 80.0 : 0.0),
                                  child: GestureDetector(
                                    onTap: () {
                                      final name = student.user?.name ?? 'Unknown Student';
                                      if (name.length > 20) {
                                        _showFullTextDialog(
                                          context,
                                          'Student Name',
                                          name,
                                          Icons.person,
                                          AppColors.parentBgColor,
                                        );
                                      }
                                    },
                                    child: Text(
                                      student.user?.name ?? 'Unknown Student',
                                      style: AppTextStyle.mediumHeader.copyWith(
                                        color: AppColors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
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
                                    Expanded(
                                      child: GestureDetector(
                                        onTap: () {
                                          final uniqueNo = student.uniqueNo ?? 'N/A';
                                          if (uniqueNo.length > 15) {
                                            _showFullTextDialog(
                                              context,
                                              'Student ID',
                                              uniqueNo,
                                              Icons.badge,
                                              AppColors.hintTextColor,
                                            );
                                          }
                                        },
                                        child: Text(
                                          'ID: ${student.uniqueNo ?? 'N/A'}',
                                          style: AppTextStyle.smallHeader.copyWith(
                                            color: AppColors.hintTextColor,
                                            fontSize: 12,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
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
                              context: context,
                              icon: Icons.apartment,
                              label: 'Building',
                              value: student.hostelBuilding?.name ?? 'N/A',
                              iconColor: AppColors.brushOranageColor,
                            ),
                            8.height,
                            _buildInfoRow(
                              context: context,
                              icon: Icons.layers,
                              label: 'Floor',
                              value: student.hostelFloor?.name ?? 'N/A',
                              iconColor: Colors.purple,
                            ),
                            8.height,
                            _buildInfoRow(
                              context: context,
                              icon: Icons.meeting_room,
                              label: 'Room',
                              value: student.hostelRoom?.roomName ?? 'N/A',
                              iconColor: AppColors.greenColor,
                            ),
                          ],
                        ),
                      ),

                      14.height,

                      bottomNavBarController.hasPermissionAction('HLA', 'update')
                          ? _buildDynamicAttendanceButtons(
                              hostelAddmissionId,
                              attendanceStatus,
                              controller,
                                student,
                      )
                      : const SizedBox.shrink()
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

                Positioned(
                  top: isMarked ? 50 : 12, 
                  right: 12,
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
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
                      borderRadius: BorderRadius.circular(4),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.blueColor.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AppColors.blueColor.withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                        child: Text(
                          'History',
                          style: AppTextStyle.smallHeader.copyWith(
                            color: AppColors.blueColor,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showFullTextDialog(
    BuildContext context,
    String title,
    String content,
    IconData icon,
    Color iconColor,
  ) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.cardBackgroundColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  icon,
                  color: iconColor,
                  size: 20,
                ),
              ),
              12.width,
              Expanded(
                child: Text(
                  title,
                  style: AppTextStyle.mediumHeader.copyWith(
                    color: AppColors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          content: Container(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.8,
            ),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.backgroundColor.withOpacity(0.3),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.divideColor.withOpacity(0.2),
              ),
            ),
            child: SelectableText(
              content,
              style: AppTextStyle.mediumHeader.copyWith(
                color: AppColors.white,
                fontSize: 15,
                fontWeight: FontWeight.w500,
                height: 1.5,
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              style: TextButton.styleFrom(
                backgroundColor: AppColors.parentBgColor.withOpacity(0.2),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                'Close',
                style: AppTextStyle.mediumHeader.copyWith(
                  color: AppColors.parentBgColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDynamicAttendanceButtons(
    String hostelAddmissionId,
    String? currentStatus,
    HostelAttendanceController controller,
    Datum student,
  ) {
    final bool isPresent = currentStatus == 'P' || currentStatus == 'FH' || currentStatus == 'SH';
    final bool isAbsent = currentStatus == 'A';
    final bool isFirstHalf = currentStatus == 'FH';
    final bool isSecondHalf = currentStatus == 'SH';
    final bool isDisabled = _shouldDisableButtons(student, controller);

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Opacity(
                opacity: isDisabled ? 0.4 : 1.0,
                child: SizedBox(
                  height: 44,
                  child: ElevatedButton.icon(
                    onPressed: (isPresent || isDisabled)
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
                      elevation: isDisabled ? 0 : 2,
                    ),
                    icon: Icon(
                      Icons.check_circle,
                      color: isDisabled ? Colors.white.withOpacity(0.6) : Colors.white,
                      size: 18,
                    ),
                    label: Text(
                      'Present',
                      style: AppTextStyle.mediumHeader.copyWith(
                        color: isDisabled ? Colors.white.withOpacity(0.6) : Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            12.width,
            Expanded(
              child: Opacity(
                opacity: isDisabled ? 0.4 : 1.0,
                child: SizedBox(
                  height: 44,
                  child: ElevatedButton.icon(
                    onPressed: (isAbsent || isDisabled)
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
                      elevation: isDisabled ? 0 : 2,
                    ),
                    icon: Icon(
                      Icons.cancel,
                      color: isDisabled ? Colors.white.withOpacity(0.6) : Colors.white,
                      size: 18,
                    ),
                    label: Text(
                      'Absent',
                      style: AppTextStyle.mediumHeader.copyWith(
                        color: isDisabled ? Colors.white.withOpacity(0.6) : Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        if (isPresent) ...[
          12.height,
          Opacity(
            opacity: isDisabled ? 0.4 : 1.0,
            child: Row(
              children: [
                Expanded(
                  child: _buildHalfDayOption(
                    label: 'First Half',
                    isSelected: isFirstHalf,
                    isDisabled: isDisabled,
                    onTap: isDisabled
                        ? null
                        : () {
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
                    isSelected: isSecondHalf,
                    isDisabled: isDisabled,
                    onTap: isDisabled
                        ? null
                        : () {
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
          ),
        ],
      ],
    );
  }

  Widget _buildHalfDayOption({
    required String label,
    required bool isSelected,
    required bool isDisabled,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: isDisabled ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
        decoration: BoxDecoration(
          gradient: isSelected && !isDisabled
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
              : AppColors.backgroundColor.withOpacity(isDisabled ? 0.15 : 0.3),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? AppColors.greenColor.withOpacity(isDisabled ? 0.5 : 1.0)
                : AppColors.divideColor.withOpacity(isDisabled ? 0.2 : 0.3),
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected && !isDisabled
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
                    ? Colors.white.withOpacity(isDisabled ? 0.5 : 1.0)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(5),
                border: Border.all(
                  color: isSelected 
                      ? Colors.white.withOpacity(isDisabled ? 0.5 : 1.0)
                      : AppColors.hintTextColor.withOpacity(isDisabled ? 0.3 : 0.5),
                  width: 2,
                ),
              ),
              child: isSelected
                  ? Icon(
                      Icons.check,
                      size: 14,
                      color: AppColors.greenColor.withOpacity(isDisabled ? 0.5 : 1.0),
                    )
                  : null,
            ),
            8.width,
            Flexible(
              child: Text(
                label,
                style: AppTextStyle.mediumHeader.copyWith(
                  color: isSelected 
                      ? Colors.white.withOpacity(isDisabled ? 0.5 : 1.0)
                      : AppColors.white.withOpacity(isDisabled ? 0.4 : 0.7),
                  fontSize: 13,
                  fontWeight: isSelected 
                      ? FontWeight.w700 
                      : FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow({
    required BuildContext context,
    required IconData icon,
    required String label,
    required String value,
    required Color iconColor,
  }) {
    final bool isLongText = value.length > 25;
    
    return InkWell(
      onTap: isLongText
          ? () {
              _showFullTextDialog(
                context,
                label,
                value,
                icon,
                iconColor,
              );
            }
          : null,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
        child: Row(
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
              child: Row(
                children: [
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
                  if (isLongText) ...[
                    4.width,
                    Icon(
                      Icons.info_outline,
                      size: 14,
                      color: iconColor.withOpacity(0.7),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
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

  bool _shouldDisableButtons(Datum student, HostelAttendanceController controller) {
    if (student.hostelGatepass == null || student.hostelGatepass!.isEmpty) {
      return false;
    }

    final selectedDate = controller.selectedDate;
    final selectedDateOnly = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
    );

    for (var gatepass in student.hostelGatepass!) {
      if (gatepass.status == Status.OUT && gatepass.startDate != null) {
        final startDateOnly = DateTime(
          gatepass.startDate!.year,
          gatepass.startDate!.month,
          gatepass.startDate!.day,
        );

        if (!selectedDateOnly.isBefore(startDateOnly)) {
          return true;
        }
      }
    }
    return false;
  }
}