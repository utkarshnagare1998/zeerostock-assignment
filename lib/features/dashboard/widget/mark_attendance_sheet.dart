import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/extension/sized_box_extension.dart';
import '../../../utils/navigation/app_routes.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/data_not_found/data_not_found_button_widget.dart';
import '../../../utils/widgets/custom_calendar_widget.dart';
import '../../profile/controller/profile_controller.dart';
import 'package:intl/intl.dart';
import '../controller/calendar_controller.dart' as import_calendar;
import '../../profile/model/get_all_users_response_model.dart' as userModel;
import '../../../utils/constants/app_images.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/hc_normal_appbar_widget.dart';
import '../../bottom_nav_bar/bottom_nav_bar_controller.dart';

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

  String? _getEffectiveHalfDayType(userModel.Datum user) {
    if (user.leave.id == null) return null;
    final date = user.dateInIsoFormat;
    final from = user.leave.leaveFrom;
    final till = user.leave.leaveTill;

    if (from != null &&
        date.year == from.year &&
        date.month == from.month &&
        date.day == from.day) {
      return user.leave.startHalfDayType;
    }
    if (till != null &&
        date.year == till.year &&
        date.month == till.month &&
        date.day == till.day) {
      return user.leave.endHalfDayType?.toString();
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final ProfileController profileController = Get.find<ProfileController>();

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: AppColors.backgroundColor,
      bottomNavigationBar: GetBuilder<ProfileController>(
        id: ProfileController.allUsersWidgetKey,
        builder: (controller) => _buildBottomActionBar(context, controller),
      ),
      body: Stack(
        children: [
          Padding(
            padding:  EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom),
            child: Column(
              children: [
                const BackgroundImageWidget(
                  mobileHeightFactor: 0.25,
                  webHeight: 0.16,
                  imagePath: AppImages.dashboardScreenBgImage,
                ),
                Expanded(
                  child: Column(
                    children: [
                      Padding(
                        padding:
                            const EdgeInsets.only(top: 12, left: 18, right: 18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: AppColors.bottomBarBackColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.white.withValues(alpha:0.1),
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
                              color: Colors.white.withValues(alpha:0.1),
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
                                  AppColors.bottomBarBackColor,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: Colors.white.withValues(alpha:0.1),
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 42,
                                  height: 42,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: AppColors.cardBackgroundColor,
                                    border: Border.all(
                                      color:
                                          AppColors.white.withValues(alpha: 0.35),
                                      width: 1.2,
                                    ),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    profileController.getNanes(
                                      user.user.firstName,
                                      user.user.lastName,
                                    ),
                                    style: AppTextStyle.mediumNormalText.copyWith(
                                      color: AppColors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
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
                                          color: AppColors.white,
                                          fontSize: 15,
                                        ),
                                      ),
                                      Builder(builder: (context) {
                                        final String rawStatus =
                                            user.status;
                                             final bulkRecord = controller
                                            .bulkAttendance[user.user.id];
                                        final bool isUpdating = controller.updatingAttendanceUsers[user.user.id] == true;
                                        String apiStatus =
                                            rawStatus.trim().toUpperCase();
                
                                        final String? effectiveHalf =
                                            _getEffectiveHalfDayType(user);
                                        if (apiStatus == 'A' || apiStatus == '') {
                                          if (effectiveHalf?.toUpperCase() == 'F') {
                                            apiStatus = 'FH';
                                          } else if (effectiveHalf?.toUpperCase() == 'S') {
                                            apiStatus = 'SH';
                                          }
                                        }
                
                                        // final bulkRecord = controller
                                        //     .bulkAttendance[user.user.id];
                                        String effectiveDisplayStatus =
                                            apiStatus;
                
                                        if (bulkRecord != null) {
                                          if (bulkRecord["status"] == "HUL" &&
                                              bulkRecord
                                                  .containsKey("leave_half")) {
                                            effectiveDisplayStatus = bulkRecord[
                                                    "leave_half"]!
                                                    .toUpperCase();
                                          } else {
                                            effectiveDisplayStatus =
                                                bulkRecord["status"]!
                                                    .toUpperCase();
                                          }
                                        }
                
                                        String fullStatusName = effectiveDisplayStatus;
                                        Color statusColor =
                                            AppColors.textGreyColor;
                                        if (Get.isRegistered<
                                            import_calendar
                                            .CalendarController>()) {
                                          final calendarController = Get.find<
                                              import_calendar
                                              .CalendarController>();
                                          fullStatusName = calendarController
                                              .getReadableStatus(effectiveDisplayStatus);
                                          statusColor = calendarController
                                              .getColorForStatus(
                                            effectiveDisplayStatus,
                                            isLate: false,
                                          );
                                        }
                 if (isUpdating) {
                                          fullStatusName = "Updating...";
                                          statusColor = AppColors.textGreyColor;
                                        }
                                        return Padding(
                                          padding:
                                              const EdgeInsets.only(top: 2),
                                          child: RichText(
                                            text: TextSpan(
                                              text: "Status: ",
                                              style: AppTextStyle
                                                  .smallNormalText
                                                  .copyWith(
                                                fontSize: 12,
                                                color:AppColors.textGreyColor
                                              ),
                                              children: [
                                                TextSpan(
                                                  text: fullStatusName,
                                                  style: AppTextStyle
                                                      .smallNormalText
                                                      .copyWith(
                                                    fontSize: 12,
                                                    color:
                                                        statusColor, 
                                                    fontWeight: FontWeight
                                                        .w500, 
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        );
                                      }),
                                    ],
                                  ),
                                ),
                                8.width,
                                _buildUserShiftSelector(
                                  controller: controller,
                                  user: user,
                                ),
                                6.width,
                                GetBuilder<ProfileController>(
                                  id: ProfileController.allUsersWidgetKey,
                                  builder: (controller) {
                                    if (controller.updatingAttendanceUsers[user.user.id] == true) {
                                      return const Padding(
                                        padding: EdgeInsets.symmetric(horizontal: 10),
                                        child: SizedBox(
                                          height: 20,
                                          width: 20,
                                          child: CircularProgressIndicator(
                                            color: AppColors.parentBgColor,
                                            strokeWidth: 2,
                                          ),
                                        ),
                                      );
                                    }
                                    return  _buildAttendanceToggle(
                                  user: user,
                                  context: context,
                                  currentStatus: user.status ,
                                  startHalfDayType: _getEffectiveHalfDayType(user),
                                  bulkStatus:
                                      controller.bulkAttendance[user.user.id],
                                  onStatusChanged: (status) {
                                    controller.markUserBulkAttendance(
                                        user.user.id , status, user, context: context);
                                  },
                                );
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
                    ],
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: 0,
            left: 20,
            right: 20,
            child: HcNormalAppbarWidget(
              title: 'Mark Attendance',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomActionBar(
    BuildContext context,
    ProfileController controller,
  ) {
    final BottomNavBarController bottomNavController =
        Get.find<BottomNavBarController>();
    final bool canApplyLeave =
        bottomNavController.hasPermissionAction('HMA', 'apply_leave') ||
            bottomNavController.hasPermissionAction('HMA', 'AL');
    final double safeBottom = MediaQuery.of(context).padding.bottom;

    return SafeArea(
      top: false,
      bottom: false,
      child: Container(
        color: AppColors.backgroundColor,
        padding: EdgeInsets.fromLTRB(20, 12, 20, safeBottom + 12),
        child: Row(
          children: [
            Expanded(
              child: ElevatedButton(
                onPressed: () {
                  controller.bulkAttendance.clear();
                  controller.update([ProfileController.allUsersWidgetKey]);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.backgroundColor,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: const BorderSide(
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
                        // if (hasMarkedAttendance) ...[
                        //   10.width,
                        //   Expanded(
                        //     child: ElevatedButton(
                        //       onPressed: controller.isSavingBulkAttendance
                        //           ? null
                        //           : () => controller.saveBulkAttendance(context),
                        //       style: ElevatedButton.styleFrom(
                        //         backgroundColor: AppColors.parentBgColor,
                        //         padding:
                        //             const EdgeInsets.symmetric(vertical: 15),
                        //         shape: RoundedRectangleBorder(
                        //           borderRadius: BorderRadius.circular(12),
                        //         ),
                        //         disabledBackgroundColor:
                        //             AppColors.parentBgColor.withValues(alpha:0.6),
                        //       ),
                        //       child: controller.isSavingBulkAttendance
                        //           ? const SizedBox(
                        //               height: 20,
                        //               width: 20,
                        //               child: CircularProgressIndicator(
                        //                 color: Colors.white,
                        //                 strokeWidth: 2,
                        //               ),
                        //             )
                        //           : Text(
                        //               "Save",
                        //               style: AppTextStyle.mediumHeader.copyWith(
                        //                 color: Colors.white,
                        //                 fontSize: 14,
                        //               ),
                        //             ),
                        //     ),
                        //   ),
                        // ],
                        if (bottomNavController.hasPermissionAction(
                                'HMA', 'apply_leave') ||
                            bottomNavController.hasPermissionAction(
                                'HMA', 'AL')) ...[
              10.width,
              Expanded(
                child: ElevatedButton(
                  onPressed: () async {
                    final ProfileController profileController =
                        Get.find<ProfileController>();
                    profileController.searchController.clear();
                    profileController.searchUsers("");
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
                      color: AppColors.white,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
        
      ),
    );
  }

  Widget _buildAttendanceToggle({
    required String currentStatus,
    required String? startHalfDayType,
    required Map<String, String>? bulkStatus,
    required Function(String) onStatusChanged,
    required userModel.Datum user,
    required BuildContext context,
  }) {
    String effectiveStatus;
    final String apiStatusUpper = currentStatus.trim().toUpperCase();

    if (bulkStatus != null) {
      if (bulkStatus["status"] == "HUL" &&
          bulkStatus.containsKey("leave_half")) {
        effectiveStatus = bulkStatus["leave_half"]!;
      } else {
        effectiveStatus = bulkStatus["status"]!;
      }
    } else if (apiStatusUpper == "P" || apiStatusUpper == "RR" || apiStatusUpper == "PRESENT") {
        effectiveStatus = "P";
    } else {
      final String? type = startHalfDayType?.trim().toUpperCase();
      if (type == 'F' || type == 'FH') {
        effectiveStatus = 'FH';
      } else if (type == 'S' || type == 'SH') {
        effectiveStatus = 'SH';
      } else if (user.leave.id != null) {
        effectiveStatus = 'A';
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

    final bool isApiFH = startHalfDayType?.trim().toUpperCase() == 'F' || startHalfDayType?.trim().toUpperCase() == 'FH';
    final bool isApiSH = startHalfDayType?.trim().toUpperCase() == 'S' || startHalfDayType?.trim().toUpperCase() == 'SH';

  final bool isHalfDayLeave = (isApiFH || isApiSH ||
            apiStatus == 'FH' ||
            apiStatus == 'SH' ||
            apiStatus == 'HFD' ||
            apiStatus == 'HUL');

    final LayerLink pButtonLink = LayerLink();
    final LayerLink aButtonLink = LayerLink();

    return Row(
      children: [
        GetBuilder<ProfileController>(
          id: profileController.topTooltip,
          builder: (_) {
            return CompositedTransformTarget(
              link: pButtonLink,
              child: _statusButton(
                "P",
                effectiveStatus.toUpperCase() == "P",
                Colors.green,
                isFutureDate
                    ? null
                    : () async {
                        final String? effectiveHalf =
                            _getEffectiveHalfDayType(user);
                        String currentApiStatus = apiStatus;
                        
                        final String? effH = effectiveHalf?.trim().toUpperCase();
                        if (effH == 'F' || effH == 'FH') {
                           currentApiStatus = 'FH';
                        } else if (effH == 'S' || effH == 'SH') {
                           currentApiStatus = 'SH';
                        }

                        final List<String> confirmationStatuses = [
                          "WO",
                          "RR",
                          "UL",
                          "CO",
                          "REGULARIZE_PENDING",
                          "COMP_OFF_PENDING",
                          "FH",
                          "SH",
                          "H"
                        ];

                        final bool isFullDayLeave =
                            user.leave.id != null && !isHalfDayLeave;

                        if (confirmationStatuses.contains(currentApiStatus) ||
                            isFullDayLeave) {
                          String statusName = currentApiStatus;
                          if (isFullDayLeave &&
                              (statusName == 'A' || statusName == '')) {
                            statusName = 'L';
                          }
                          if (Get.isRegistered<
                              import_calendar.CalendarController>()) {
                            final calendarController = Get.find<
                                import_calendar.CalendarController>();
                            statusName = calendarController
                                .getReadableStatus(statusName);
                          }

                          String targetStatusName = "Present";

                          final bool? confirm =
                              await _showConfirmActionDialog(
                            context: context,
                            title: "Confirm Action",
                            body: RichText(
                              text: TextSpan(
                                style: AppTextStyle.mediumNormalText.copyWith(
                                  color: Colors.white70,
                                  fontSize: 14,
                                ),
                                children: [
                                  const TextSpan(text: "This day is marked as "),
                                  TextSpan(
                                    text: statusName,
                                    style: AppTextStyle.mediumNormalText
                                        .copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const TextSpan(
                                      text:
                                          ". Are you sure you want to mark it as "),
                                  TextSpan(
                                    text: targetStatusName,
                                    style: AppTextStyle.mediumNormalText
                                        .copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const TextSpan(text: "?"),
                                ],
                              ),
                            ),
                          );
                          if (confirm == true) {
                            onStatusChanged("P");
                          }
                          return;
                        }

                        onStatusChanged("P");
                      },
              ),
            );
          },
        ),
        3.width,
        GetBuilder<ProfileController>(
          id: profileController.topTooltip,
          builder: (_) {
            return CompositedTransformTarget(
              link: aButtonLink,
              child: _statusButton(
                "A",
                effectiveStatus.toUpperCase() == "A",
                Colors.red,
                isFutureDate
                    ? null
                    : () async {
                        final String? effectiveHalf =
                            _getEffectiveHalfDayType(user);
                        String currentApiStatus = apiStatus;

                        final String? effH = effectiveHalf?.trim().toUpperCase();
                        if (effH == 'F' || effH == 'FH') {
                          currentApiStatus = 'FH';
                        } else if (effH == 'S' || effH == 'SH') {
                          currentApiStatus = 'SH';
                        }

                        final List<String> confirmationStatuses = [
                          "WO",
                          "RR",
                          "UL",
                          "CO",
                          "REGULARIZE_PENDING",
                          "COMP_OFF_PENDING",
                          "FH",
                          "SH",
                          "H"
                        ];

                        final bool isFullDayLeave =
                            user.leave.id != null && !isHalfDayLeave;

                        if (confirmationStatuses.contains(currentApiStatus) ||
                            isFullDayLeave) {
                          String statusName = currentApiStatus;
                          if (isFullDayLeave &&
                              (statusName == 'A' || statusName == '')) {
                            statusName = 'L';
                          }
                          if (Get.isRegistered<
                              import_calendar.CalendarController>()) {
                            final calendarController = Get.find<
                                import_calendar.CalendarController>();
                            statusName = calendarController
                                .getReadableStatus(statusName);
                          }

                          final bool? confirm = await _showConfirmActionDialog(
                            context: context,
                            title: "Confirm Action",
                            body: RichText(
                              text: TextSpan(
                                style: AppTextStyle.mediumNormalText.copyWith(
                                  color: Colors.white70,
                                  fontSize: 14,
                                ),
                                children: [
                                  const TextSpan(text: "This day is marked as "),
                                  TextSpan(
                                    text: statusName,
                                    style:
                                        AppTextStyle.mediumNormalText.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const TextSpan(
                                      text:
                                          ". Are you sure you want to mark it as "),
                                  TextSpan(
                                    text: "Absent",
                                    style:
                                        AppTextStyle.mediumNormalText.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const TextSpan(text: "?"),
                                ],
                              ),
                            ),
                          );
                          if (confirm == true) {
                            onStatusChanged("A");
                          }
                          return;
                        }
                        onStatusChanged("A");
                      },
              ),
            );
          },
        ),
        if ((isApiFH || effectiveStatus.toUpperCase() == 'FH') &&
            effectiveStatus.toUpperCase() != 'P' &&
            effectiveStatus.toUpperCase() != 'A') ...[
          3.width,
          _statusButton(
            "FH",
            effectiveStatus.toUpperCase() == 'FH',
            const Color(0xffffc107),
            isFutureDate ? null : () => onStatusChanged("FH"),
          ),
        ],
        if ((isApiSH || effectiveStatus.toUpperCase() == 'SH') &&
            effectiveStatus.toUpperCase() != 'P' &&
            effectiveStatus.toUpperCase() != 'A') ...[
          3.width,
          _statusButton(
            "SH",
            effectiveStatus.toUpperCase() == 'SH',
            const Color(0xffffc107),
            isFutureDate ? null : () => onStatusChanged("SH"),
          ),
        ],
      ],
    );
  }

  Widget _buildUserShiftSelector({
    required ProfileController controller,
    required userModel.Datum user,
  }) {
    final List<userModel.Shift> shifts =
        List<userModel.Shift>.from(user.user.shifts ?? []);

    if (user.attendanceShift != null && user.attendanceShift?.id != null) {
      if (!shifts.any((s) => s.id == user.attendanceShift!.id)) {
        shifts.add(userModel.Shift(
          id: user.attendanceShift!.id,
          shiftType: user.attendanceShift!.name ,
          isCurrent: false,
        ));
      }
    }

    if (shifts.isEmpty) return const SizedBox.shrink();

    final Map<String, userModel.Shift> uniqueShiftsMap = {};
    for (var shift in shifts) {
      if (!uniqueShiftsMap.containsKey(shift.id)) {
        uniqueShiftsMap[shift.id.toString()] = shift;
      }
    }
    final List<userModel.Shift> uniqueShifts = uniqueShiftsMap.values.toList();

    uniqueShifts.sort((a, b) {
      final aIsCurrent = a.isCurrent == true;
      final bIsCurrent = b.isCurrent == true;
      if (aIsCurrent && !bIsCurrent) return -1;
      if (!aIsCurrent && bIsCurrent) return 1;
      return 0;
    });

    final String userId = user.user.id;
    final String? selectedId = controller.userShiftSelection[userId];

    if (uniqueShifts.length == 1) {
      final shift = uniqueShifts.first;
      final bool isCurrent = shift.isCurrent == true;
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.bottomBarBackColor,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: Colors.white.withValues(alpha:0.1),
          ),
        ),
        child: Text(
          shift.shiftType.capitalizeEachWord(),
          style: AppTextStyle.smallNormalText.copyWith(
            color: Colors.white70,
            fontSize: 10,
            fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      );
    }

    final String effectiveSelectedId = selectedId != null &&
            uniqueShifts.any((s) => s.id == selectedId)
        ? selectedId
        : (user.attendanceShift != null &&
                uniqueShifts.any((s) => s.id == user.attendanceShift?.id)
            ? user.attendanceShift!.id
            : (uniqueShifts.any((s) => s.isCurrent == true)
                ? uniqueShifts.firstWhere((s) => s.isCurrent == true).id
                : uniqueShifts.first.id));

    return Container(
      height: 28,
      padding: const EdgeInsets.only(left: 8, right: 2),
      decoration: BoxDecoration(
        color: AppColors.bottomBarBackColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Colors.white.withValues(alpha:0.1),
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: effectiveSelectedId,
          icon: const Icon(
            Icons.arrow_drop_down,
            color: AppColors.textGreyColor,
            size: 16,
          ),
          isDense: true,
          dropdownColor: AppColors.bottomBarBackColor,
          borderRadius: BorderRadius.circular(8),
          selectedItemBuilder: (context) {
            return uniqueShifts.map((shift) {
              final isCurrent = shift.isCurrent ?? false;
              return Container(
                alignment: Alignment.centerLeft,
                child: Text(
                  shift.shiftType.capitalizeEachWord(),
                  style: AppTextStyle.smallNormalText.copyWith(
                    color: Colors.white70,
                    fontSize: 10,
                    fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              );
            }).toList();
          },
          items: uniqueShifts
              .map(
                (shift) => DropdownMenuItem<String>(
                  value: shift.id,
                  child: Text(
                    shift.shiftType.capitalizeEachWord(),
                    style: AppTextStyle.smallNormalText.copyWith(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: shift.isCurrent == true
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                ),
              )
              .toList(),
          onChanged: (value) {
            if (value != null) {
              controller.onShiftChanged(userId, value, user);
            }
          },
        ),
      ),
    );
  }

  Future<bool?> _showConfirmActionDialog({
    required BuildContext context,
    required String title,
    required Widget body,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: AppColors.backgroundColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          title: Text(
            title,
            style: AppTextStyle.hintStyle.copyWith(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: body,
        actionsPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          actions: [
            Row(
              children: [
                Expanded(
                  child: _dialogButton(
                    label: "Cancel",
                    onTap: () => Navigator.pop(context, false),
                    color: AppColors.cardBackgroundColor,
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: _dialogButton(
                    label: "Confirm",
                    onTap: () => Navigator.pop(context, true),
                    color: AppColors.cardBackgroundColor,
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _dialogButton({
    required String label,
    required VoidCallback onTap,
    required Color color,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Center(
          child: Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Widget _statusButton(
      String label, bool isSelected, Color color, VoidCallback? onTap) {
    return InkWell(
      onTap: onTap,
      child: Opacity(
        opacity: (onTap == null && !isSelected) ? 0.3 : 1.0,
        child: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isSelected ? color : Colors.transparent,
            border: Border.all(
              color: isSelected ? color : Colors.white.withValues(alpha:0.3),
              width: 1.5,
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color:
                    isSelected ? Colors.white : Colors.white.withValues(alpha:0.6),
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
        ),
      ),
    );
  }


}
