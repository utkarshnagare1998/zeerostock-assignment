import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/navigation/app_routes.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/data_not_found/data_not_found_button_widget.dart';
import '../../../utils/widgets/custom_calendar_widget.dart';
import '../../profile/controller/profile_controller.dart';
import 'package:intl/intl.dart';
import '../controller/calendar_controller.dart' as import_calendar;
import 'mark_attendance_apply_leave_screen.dart';
import '../../profile/model/get_all_users_response_model.dart' as userModel;

class MarkAttendanceSheet extends StatefulWidget {
  const MarkAttendanceSheet({super.key});

  @override
  State<MarkAttendanceSheet> createState() => _MarkAttendanceSheetState();
}

class _MarkAttendanceSheetState extends State<MarkAttendanceSheet> {
  @override
  void initState() {
    super.initState();
    final ProfileController profileController = Get.find<ProfileController>();

    if (!profileController.isMarkAttendanceInitialized) {
      profileController.isMarkAttendanceInitialized = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        profileController.initializeMarkAttendanceScreen();
      });
    }
  }

  @override
  void dispose() {
    final ProfileController profileController = Get.find<ProfileController>();
    profileController.resetMarkAttendanceFlag();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ProfileController profileController = Get.find<ProfileController>();

    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.85,
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom),
        child: Container(
          decoration: const BoxDecoration(
            color: AppColors.backgroundColor,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 20, left: 20, right: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Mark Attendance',
                          style: AppTextStyle.largeHeader.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 20,
                          ),
                        ),
                        IconButton(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          icon: const Icon(Icons.close, color: Colors.white),
                        ),
                      ],
                    ),
                    10.height,
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: AppColors.bottomBarBackColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.1),
                        ),
                      ),
                      child: TextField(
                        controller: profileController.searchController,
                        style: const TextStyle(color: Colors.white),
                        onChanged: (value) =>
                            profileController.searchUsers(value),
                        decoration: InputDecoration(
                          icon: const Icon(Icons.search,
                              color: AppColors.textGreyColor),
                          hintText: "Search users...",
                          hintStyle: AppTextStyle.smallNormalText.copyWith(
                            color: AppColors.textGreyColor,
                          ),
                          border: InputBorder.none,
                          suffixIcon: GetBuilder<ProfileController>(
                            id: ProfileController.allUsersWidgetKey,
                            builder: (controller) =>
                                controller.searchController.text.isNotEmpty
                                    ? IconButton(
                                        icon: const Icon(Icons.clear,
                                            color: Colors.white),
                                        onPressed: () {
                                          controller.searchController.clear();
                                          controller.searchUsers("");
                                        },
                                      )
                                    : const SizedBox.shrink(),
                          ),
                        ),
                      ),
                    ),
                    10.height,
                    GetBuilder<ProfileController>(
                      id: ProfileController.allUsersWidgetKey,
                      builder: (controller) => GestureDetector(
                        onTap: () {
                          showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            backgroundColor: Colors.transparent,
                            builder: (context) => CustomCalendarWidget(
                              initialDate: controller.selectedAttendanceDate,
                              firstDate: DateTime(2000),
                              lastDate: DateTime.now(),
                              onDateSelected: (picked) {
                                if (picked !=
                                    controller.selectedAttendanceDate) {
                                  controller
                                      .updateSelectedAttendanceDate(picked);
                                }
                              },
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: AppColors.bottomBarBackColor,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.1),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.calendar_today,
                                  color: AppColors.textGreyColor, size: 20),
                              10.width,
                              Text(
                                DateFormat('dd MMMM yyyy')
                                    .format(controller.selectedAttendanceDate),
                                style: AppTextStyle.mediumNormalText.copyWith(
                                  color: Colors.white,
                                  fontSize: 14,
                                ),
                              ),
                              const Spacer(),
                              const Icon(Icons.arrow_drop_down,
                                  color: AppColors.textGreyColor),
                            ],
                          ),
                        ),
                      ),
                    ),
                    15.height,
                    Text(
                      "USERS",
                      style: AppTextStyle.mediumHeader.copyWith(
                        fontSize: 14,
                        color: AppColors.textGreyColor,
                      ),
                    ),
                  ],
                ),
              ),
              10.height,
              Expanded(
                child: GetBuilder<ProfileController>(
                  id: ProfileController.allUsersWidgetKey,
                  builder: (controller) {
                    if (controller.isUsersLoading &&
                        controller.allUsers.isEmpty) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.parentBgColor,
                        ),
                      );
                    }

                    if (controller.allUsers.isEmpty &&
                        !controller.isUsersLoading) {
                      return const Center(
                        child: SingleChildScrollView(
                          child: DataNotFoundButtonWidget(
                            title: "No users found",
                            des: "",
                          ),
                        ),
                      );
                    }

                    return RefreshIndicator(
                      onRefresh: controller.refreshUsers,
                      color: AppColors.parentBgColor,
                      child: ListView.separated(
                        controller: controller.scrollController,
                        itemCount: controller.allUsers.length +
                            (controller.isUsersLoading &&
                                    controller.allUsers.isNotEmpty
                                ? 1
                                : 0),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10),
                        separatorBuilder: (context, index) => 12.height,
                        itemBuilder: (context, index) {
                          if (index >= controller.allUsers.length) {
                            return const Center(
                              child: Padding(
                                padding: EdgeInsets.all(16.0),
                                child: CircularProgressIndicator(
                                  color: AppColors.parentBgColor,
                                ),
                              ),
                            );
                          }

                          final user = controller.allUsers[index];

                          return Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color:
                                  AppColors.bottomBarBackColor.withOpacity(0.5),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.1),
                              ),
                            ),
                            child: Row(
                              children: [
                                Stack(
                                  children: [
                                    CircleAvatar(
                                      backgroundColor:
                                          AppColors.cardBackgroundColor,
                                      child: Text(
                                        profileController.getNanes(
                                            user.user.firstName,
                                            user.user.lastName),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      right: 0,
                                      bottom: 0,
                                      child: Container(
                                        width: 11,
                                        height: 11,
                                        decoration: BoxDecoration(
                                          color:
                                              controller.getAvailabilityColor(
                                            user.user.userAvailability,
                                          ),
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                5.width,
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        [
                                          user.user.firstName,
                                          user.user.middleName?.isNotEmpty ==
                                                  true
                                              ? user.user.middleName
                                              : null,
                                          user.user.lastName,
                                        ].whereType<String>().join(' '),
                                        style:
                                            AppTextStyle.mediumHeader.copyWith(
                                          color: Colors.white,
                                          fontSize: 15,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                _buildAttendanceToggle(
                                  currentStatus: userModel
                                          .statusValues.reverse[user.status] ??
                                      '',
                                  startHalfDayType: user.startHalfDayType,
                                  bulkStatus:
                                      controller.bulkAttendance[user.user.id],
                                  onStatusChanged: (status) {
                                    controller.markUserBulkAttendance(
                                        user.user.id, status);
                                  },
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
              GetBuilder<ProfileController>(
                id: ProfileController.allUsersWidgetKey,
                builder: (controller) {
                  final bool hasMarkedAttendance =
                      controller.bulkAttendance.isNotEmpty;

                  return Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              controller.bulkAttendance.clear();
                              controller.update(
                                  [ProfileController.allUsersWidgetKey]);
                              LocalStorageKeyStrings.appNavKey.currentContext!
                                  .pop();
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.backgroundColor,
                              padding: const EdgeInsets.symmetric(vertical: 15),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side:const BorderSide(
                                  color: AppColors.textGreyColor,
                                  width: 1.5,
                                ),
                              ),
                            ),
                            child: Text(
                              "Cancel",
                              style: AppTextStyle.mediumHeader.copyWith(
                                color: AppColors.white,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                        if (hasMarkedAttendance) ...[
                          10.width,
                          Expanded(
                            child: ElevatedButton(
                              onPressed: controller.isSavingBulkAttendance
                                  ? null
                                  : () => controller.saveBulkAttendance(),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.parentBgColor,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 15),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                disabledBackgroundColor:
                                    AppColors.parentBgColor.withOpacity(0.6),
                              ),
                              child: controller.isSavingBulkAttendance
                                  ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Text(
                                      "Save",
                                      style: AppTextStyle.mediumHeader.copyWith(
                                        color: Colors.white,
                                        fontSize: 14,
                                      ),
                                    ),
                            ),
                          ),
                        ],
                        10.width,
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () async {

                              LocalStorageKeyStrings.appNavKey.currentContext!
                                  .push(AppRoutes.markAttendanceLeaveScreen);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.parentBgColor,
                              padding: const EdgeInsets.symmetric(vertical: 15),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(
                              "Apply Leave",
                              style: AppTextStyle.mediumHeader.copyWith(
                                color: Colors.white,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAttendanceToggle({
    required String currentStatus,
    required String? startHalfDayType,
    required Map<String, String>? bulkStatus,
    required Function(String) onStatusChanged,
  }) {
    String effectiveStatus;
    if (bulkStatus != null) {
      if (bulkStatus["status"] == "HUL" &&
          bulkStatus.containsKey("leave_half")) {
        effectiveStatus = bulkStatus["leave_half"]!;
      } else {
        effectiveStatus = bulkStatus["status"]!;
      }
    } else {
      final String? type = startHalfDayType?.trim().toUpperCase();
      if (type == 'F') {
        effectiveStatus = 'FH';
      } else if (type == 'S') {
        effectiveStatus = 'SH';
      } else {
        effectiveStatus = currentStatus;
      }
    }

    final ProfileController profileController = Get.find<ProfileController>();

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final selectedDate = DateTime(
      profileController.selectedAttendanceDate.year,
      profileController.selectedAttendanceDate.month,
      profileController.selectedAttendanceDate.day,
    );
    final isFutureDate = selectedDate.isAfter(today);

    final String apiStatus = currentStatus.trim().toUpperCase();
    final List<String> standardStatuses = ["P", "A"];

    final bool hasOtherStatus =
        !standardStatuses.contains(apiStatus) && apiStatus.isNotEmpty;

    final bool isApiFH = startHalfDayType?.trim().toUpperCase() == 'F';
    final bool isApiSH = startHalfDayType?.trim().toUpperCase() == 'S';

    return Row(
      children: [
        _statusButton(
          "P",
          effectiveStatus.toUpperCase() == "P",
          Colors.green,
          isFutureDate ? null : () => onStatusChanged("P"),
        ),
        3.width,
        _statusButton(
          "A",
          effectiveStatus.toUpperCase() == "A",
          Colors.red,
          isFutureDate ? null : () => onStatusChanged("A"),
        ),
        if (isApiFH || effectiveStatus.toUpperCase() == 'FH') ...[
          3.width,
          _statusButton(
            "FH",
            effectiveStatus.toUpperCase() == 'FH',
            Colors.orange,
            isFutureDate ? null : () => onStatusChanged("FH"),
          ),
        ],
        if (isApiSH || effectiveStatus.toUpperCase() == 'SH') ...[
          3.width,
          _statusButton(
            "SH",
            effectiveStatus.toUpperCase() == 'SH',
            Colors.blue,
            isFutureDate ? null : () => onStatusChanged("SH"),
          ),
        ],
        if (hasOtherStatus) ...[
          3.width,
          _buildOtherStatusTag(currentStatus.trim()),
        ],
      ],
    );
  }

  Widget _statusButton(
      String label, bool isSelected, Color color, VoidCallback? onTap) {
    return InkWell(
      onTap: onTap,
      child: Opacity(
        opacity: onTap == null ? 0.3 : 1.0,
        child: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isSelected ? color : Colors.transparent,
            border: Border.all(
              color: isSelected ? color : Colors.white.withOpacity(0.3),
              width: 1.5,
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color:
                    isSelected ? Colors.white : Colors.white.withOpacity(0.6),
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOtherStatusTag(String status) {
    final ProfileController controller = Get.find<ProfileController>();
    final LayerLink localLink = LayerLink();

    String fullStatusName = status;
    if (Get.isRegistered<import_calendar.CalendarController>()) {
      final calendarController = Get.find<import_calendar.CalendarController>();
      fullStatusName =
          calendarController.shiftStatusMap[status.toUpperCase()] ?? status;
    }

    return GetBuilder<ProfileController>(
      id: controller.topTooltip,
      builder: (_) {
        return CompositedTransformTarget(
          link: localLink,
          child: GestureDetector(
            onTap: () {
              controller.toggleTooltip(
                context: context,
                value: fullStatusName,
                maxWidth: 180,
                layerLink: localLink,
              );
            },
            child: Center(
              child: Icon(
                Icons.info_outline,
                color: Colors.white.withOpacity(0.4),
                size: 28,
              ),
            ),
          ),
        );
      },
    );
  }
}
