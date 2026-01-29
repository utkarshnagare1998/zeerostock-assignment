import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:office_book_app/features/profile/controller/profile_controller.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';

class AttendanceBottomSheetWidget extends StatelessWidget {
  const AttendanceBottomSheetWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ProfileController>(
      id: ProfileController.attendanceSheetKey,
      builder: (controller) {
        if (controller.selectedUserForAttendance == null) {
          return const SizedBox.shrink();
        }

        final user = controller.selectedUserForAttendance!;
        final days =
            controller.getDaysInMonth(controller.selectedAttendanceMonth);

        return Container(
          height: MediaQuery.of(context).size.height * 0.85,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          decoration: const BoxDecoration(
            color: AppColors.backgroundColor,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "${user.firstName} ${user.lastName}",
                          style: AppTextStyle.largeHeader.copyWith(
                            color: Colors.white,
                            fontSize: 20,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          user.email,
                          style: AppTextStyle.smallNormalText.copyWith(
                            color: AppColors.textGreyColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                         controller.clearSearch();   
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.close, color: Colors.white),
                  ),
                ],
              ),
              20.height,

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    onPressed: () => controller.changeAttendanceMonth(-1),
                    icon: const Icon(Icons.chevron_left,
                        color: AppColors.parentBgColor),
                  ),
                  Text(
                    DateFormat('MMMM yyyy')
                        .format(controller.selectedAttendanceMonth),
                    style: AppTextStyle.mediumHeader.copyWith(
                      color: AppColors.parentBgColor,
                      fontSize: 18,
                    ),
                  ),
                  IconButton(
                    onPressed: () => controller.changeAttendanceMonth(1),
                    icon: const Icon(Icons.chevron_right,
                        color: AppColors.parentBgColor),
                  ),
                ],
              ),
              10.height,

              Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Expanded(flex: 1, child: Text("Date", style: _headerStyle)),
                    Expanded(flex: 1, child: Text("Day", style: _headerStyle)),
                    Expanded(
                        flex: 2,
                        child: Center(
                            child: Text("Attendance", style: _headerStyle))),
                  ],
                ),
              ),
              10.height,

              if (controller.isFetchingAttendance)
                const Expanded(
                    child: Center(
                        child: CircularProgressIndicator(
                            color: AppColors.parentBgColor))),

              if (!controller.isFetchingAttendance)
                Expanded(
                  child: ListView.separated(
                    itemCount: days.length,
                    separatorBuilder: (context, index) => Divider(
                        color: Colors.white.withOpacity(0.1), height: 1),
                    itemBuilder: (context, index) {
                      final date = days[index];
                      final dateKey =
                          "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
                      final today = DateTime.now();
                      final isFutureDate = date.isAfter(
                        DateTime(today.year, today.month, today.day),
                      );

                      final localStatus =
                          controller.currentUserAttendance[dateKey];
                      final apiStatus =
                          controller.userMonthlyAttendance[dateKey];

                      final effectiveStatus = localStatus ?? apiStatus;

                      Color dateColor = Colors.white;
                      if (apiStatus != null) {
                        if (apiStatus.toUpperCase() == "P") {
                          dateColor = Colors.green;
                        } else if (apiStatus.toUpperCase() == "A") {
                          dateColor = Colors.red;
                        } else {
                          dateColor = Colors.grey;
                        }
                      }

                      return Container(
                        padding: const EdgeInsets.symmetric(
                            vertical: 12, horizontal: 10),
                        color: Colors.transparent,
                        child: Row(
                          children: [
                            Expanded(
                              flex: 1,
                              child: Text(
                                DateFormat('dd').format(date),
                                style: AppTextStyle.mediumHeader.copyWith(
                                  color: AppColors.textGreyColor,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 1,
                              child: Text(
                                DateFormat('EEEE').format(date),
                                style: AppTextStyle.smallNormalText.copyWith(
                                  color: AppColors.textGreyColor,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  _buildStatusButton(
                                    "P",
                                    effectiveStatus?.toUpperCase() == "P",
                                    Colors.green,
                                    isFutureDate
                                        ? null
                                        : () => controller.markUserAttendance(
                                            date, "P"),
                                  ),
                                  10.width,
                                  _buildStatusButton(
                                    "A",
                                    effectiveStatus?.toUpperCase() == "A",
                                    Colors.red,
                                    isFutureDate
                                        ? null
                                        : () => controller.markUserAttendance(
                                            date, "A"),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),

              20.height,
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: controller.isSavingAttendance ||
                          controller.currentUserAttendance.isEmpty
                      ? null
                      : () => controller.saveAttendance(),

                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.parentBgColor,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: controller.isSavingAttendance
                      ? const CircularProgressIndicator(color: AppColors.parentBgColor)
                      : Text(
                          "Save Attendance",
                          style: AppTextStyle.mediumHeader
                              .copyWith(color: Colors.white, fontSize: 16),
                        ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatusButton(
    String label,
    bool isSelected,
    Color color,
    VoidCallback? onTap,
  ) {
    final isDisabled = onTap == null;

    return Opacity(
      opacity: isDisabled ? 0.4 : 1,
      child: InkWell(
        onTap: onTap,
        child: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isSelected ? color : Colors.transparent,
            border: Border.all(
              color: isSelected ? color : Colors.white.withOpacity(0.3),
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: AppTextStyle.largeHeader.copyWith(
                color: isSelected ? Colors.white : AppColors.textGreyColor,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
        ),
      ),
    );
  }

  TextStyle get _headerStyle => AppTextStyle.mediumHeader.copyWith(
        color: AppColors.textGreyColor,
        fontSize: 14,
      );
}
