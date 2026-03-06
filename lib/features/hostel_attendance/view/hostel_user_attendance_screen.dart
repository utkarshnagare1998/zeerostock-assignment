import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/extension/sized_box_extension.dart';
import '../../../utils/themes/app_text_style.dart';
import '../controller/hostel_user_attendance_controller.dart';
import '../model/hostel_user_attendance_model.dart';

class HostelUserAttendanceScreen extends StatefulWidget {
  final String userId;
  const HostelUserAttendanceScreen({super.key, required this.userId});

  @override
  State<HostelUserAttendanceScreen> createState() => _HostelUserAttendanceScreenState();
}

class _HostelUserAttendanceScreenState extends State<HostelUserAttendanceScreen> {
  late final HostelUserAttendanceController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.put(HostelUserAttendanceController(), tag: widget.userId);
    controller.loadUserAttendance(widget.userId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Attendance Details',
          style: AppTextStyle.mediumHeader.copyWith(color: AppColors.white),
        ),
      ),
      body: GetBuilder<HostelUserAttendanceController>(
        id: HostelUserAttendanceController.attendanceKey,
        tag: widget.userId,
        builder: (_) {
          if (controller.isLoading && controller.userAttendanceData == null) {
            return const Center(child: CircularProgressIndicator());
          }

          if (controller.errorMessage != null && controller.userAttendanceData == null) {
            return Center(
              child: Text(
                controller.errorMessage!,
                style: AppTextStyle.mediumNormalText.copyWith(color: AppColors.white),
              ),
            );
          }

          final data = controller.userAttendanceData?.data;
          final user = data?.user;
          final building = data?.hostelBuilding;
          final floor = data?.hostelFloor;
          final room = data?.hostelRoom;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                _buildUserProfileCard(user, building, floor, room),
                20.height,

                _buildMonthYearSelector(context, controller),
                20.height,

                _buildCalendarSection(context, controller),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildUserProfileCard(
    User? user,
    HostelBuilding? building,
    HostelFloor? floor,
    HostelRoom? room,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divideColor.withValues(alpha:0.1)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              color: AppColors.backgroundColor,
              shape: BoxShape.circle,
            ),
            child: Text(
              _getUserInitials(user),
              style: AppTextStyle.largeHeader.copyWith(
                color: AppColors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          16.width,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${user?.firstName ?? ''} ${user?.lastName ?? ''}',
                  style: AppTextStyle.mediumHeader.copyWith(
                    color: AppColors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                4.height,
                Row(
                  children: [
                    const Icon(Icons.email_outlined, color: AppColors.hintTextColor, size: 14),
                    4.width,
                    Expanded(
                      child: Text(
                        user?.email ?? 'No Email',
                        style: AppTextStyle.smallHeader.copyWith(color: AppColors.hintTextColor),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                8.height,
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildInfoText(
                      'Building: ${building?.name ?? '-'}',
                      controller.isBuildingExpanded,
                      controller.toggleBuildingExpansion,
                    ),
                    4.height,
                    _buildInfoText(
                      'Floor: ${floor?.name ?? '-'}',
                      controller.isFloorExpanded,
                      controller.toggleFloorExpansion,
                    ),
                    4.height,
                    _buildInfoText(
                      'Room: ${room?.roomName ?? '-'}',
                      controller.isRoomExpanded,
                      controller.toggleRoomExpansion,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoText(String text, bool isExpanded, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Text(
        text,
        maxLines: isExpanded ? null : 1,
        overflow: isExpanded ? TextOverflow.visible : TextOverflow.ellipsis,
        style: AppTextStyle.smallHeader.copyWith(
          color: AppColors.white,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildMonthYearSelector(BuildContext context, HostelUserAttendanceController controller) {
    return Row(
      children: [
        Container(
          decoration: BoxDecoration(
            color: AppColors.cardBackgroundColor,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.divideColor.withValues(alpha:0.1)),
          ),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left, color: AppColors.white, size: 20),
                onPressed: controller.previousMonth,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  DateFormat('MMMM').format(controller.currentMonth),
                  style: AppTextStyle.mediumHeader.copyWith(
                    color: AppColors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right, color: AppColors.white, size: 20),
                onPressed: controller.nextMonth,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              ),
            ],
          ),
        ),
        16.width,
        
        PopupMenuButton<int>(
          initialValue: controller.currentMonth.year,
          onSelected: (int year) {
            controller.updateYear(year);
          },
          color: AppColors.cardBackgroundColor,
          offset: const Offset(0, 46),
          constraints: const BoxConstraints(
            minWidth: 120,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          itemBuilder: (context) {
            final currentYear = DateTime.now().year;
            return List.generate(5, (index) {
              final y = currentYear - 2 + index;
              return PopupMenuItem<int>(
                value: y,
                height: 40,
                child: SizedBox(
                  width: double.infinity,
                  child: Text(
                    '$y',
            style: AppTextStyle.mediumNormalText.copyWith(color: AppColors.white),
                  ),
                ),
              );
            });
          },
          child: Container(
            height: 46,
            width: 120,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.cardBackgroundColor,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.divideColor.withValues(alpha:0.1)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${controller.currentMonth.year}',
                  style: AppTextStyle.mediumHeader.copyWith(
                    color: AppColors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
        const Icon(Icons.keyboard_arrow_down, color: AppColors.white, size: 16),
              ],
            ),
          ),
        ),
      ],
    );
  }

 Widget _buildCalendarSection(BuildContext context, HostelUserAttendanceController controller) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bottomBarBackColor,
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildLegendItem(
                  AppColors.greenColor,
                  'Present',
                ),
                16.width,
                _buildLegendItem(
                  AppColors.redColorDark,
                  'Absent',
                ),
                16.width,
                _buildLegendItem(
                  const Color(0xffFFC107),
                  'First Half Present',
                ),
                16.width,
              _buildLegendItem(const Color(0xff4fc3f7), 'Second Half Present', 
                ),
                16.width,
                _buildLegendItem(
                  const Color(0xFFFFA1AD),
                  'OFF Boarded',
                ),
              ],
            ),
          ),
          20.height,
          _buildCalendarGrid(controller),
        ],
      ),
    );
  }

Widget _buildLegendItem(Color color, String label, ) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        8.width,
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
            style: AppTextStyle.smallHeader.copyWith(color: AppColors.hintTextColor),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCalendarGrid(HostelUserAttendanceController controller) {
 
    final daysOfWeek = ['SUN', 'MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT'];

    final year = controller.currentMonth.year;
    final month = controller.currentMonth.month;

    final firstDayOfMonth = DateTime(year, month, 1);
    final lastDayOfMonth = DateTime(year, month + 1, 0);

    final daysInMonth = lastDayOfMonth.day;
    final startingWeekday = firstDayOfMonth.weekday % 7;

    final totalCells = startingWeekday + daysInMonth;

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: daysOfWeek.map((day) => Expanded(
                    child: Center(
                      child: Text(
                        day,
                        style: AppTextStyle.mediumNormalText.copyWith(
                          color: AppColors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
          )).toList(),
        ),
        12.height,
        
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: totalCells + ((7 - totalCells % 7) % 7),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 1,
          ),
          itemBuilder: (context, index) {
            if (index < startingWeekday) {
              return const SizedBox();
            }

            final day = index - startingWeekday + 1;
            if (day > daysInMonth) {
              return const SizedBox();
            }

            final date = DateTime(year, month, day);
            final status = _getAttendanceStatusForDate(date, controller);

            return _buildCalendarDay(day, status,controller);
          },
        ),
      ],
    );
  }

  String? _getAttendanceStatusForDate(DateTime date, HostelUserAttendanceController controller) {
    final data = controller.userAttendanceData?.data?.attendance;
    if (data == null) return null;

    final dateStr = DateFormat('yyyy-MM-dd').format(date);

    for (var att in data) {
      if (att.attendanceDate != null) {
        final attDateStr = DateFormat('yyyy-MM-dd').format(att.attendanceDate!);
        if (attDateStr == dateStr) {

          if (att.status == Status.P) return 'P';
          if (att.status == Status.A) return 'A';
          if (att.status == Status.SH) return 'SH';
          if (att.status == Status.FH) return 'FH';
          if (att.status == Status.OFF) return 'OFF';
          return null;
        }
      }
    }
    return null;
  }
Widget _buildCalendarDay(int day, String? status, HostelUserAttendanceController controller) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
  final date = DateTime(controller.currentMonth.year, controller.currentMonth.month, day);
    final isToday = date.isAtSameMomentAs(today);
    final isFuture = date.isAfter(today);

    Color cellColor = AppColors.backgroundColor;
    Color textColor = AppColors.white;


    if (isFuture) {
      textColor = AppColors.textGreyColor;
    } else if (status == 'P') {
      textColor = const Color(0xff3fe817);
    } else if (status == 'A') {
      textColor = const Color(0xffDC3545);
    } else if (status == 'FH') {
      textColor = const Color(0xffFFC107);
    } else if (status == 'SH') {
      textColor = const Color(0xff4fc3f7);
    } else if (status == 'OFF') {
      textColor = const Color(0xFFFFA1AD);
    } else if (status == null && !isToday) {
      textColor = const Color.fromARGB(255, 109, 108, 108);
    }

    return Container(
      decoration: BoxDecoration(
        color: cellColor,
        borderRadius: BorderRadius.circular(12),
        // No border
      ),
      child: Center(
        child: Text(
          '$day',
          style: AppTextStyle.mediumNormalText.copyWith(
            color: textColor,
            fontSize: 18,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  String _getUserInitials(User? user) {
    if (user == null) return 'St';

    String initials = '';
    if (user.firstName != null && user.firstName!.isNotEmpty) {
      initials += user.firstName![0].toUpperCase();
    }

    if (user.lastName != null && user.lastName!.isNotEmpty) {
      initials += user.lastName![0].toUpperCase();
    }

    if (initials.isEmpty) return 'St';
    return initials;
  }
}
