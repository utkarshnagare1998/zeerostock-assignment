import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:go_router/go_router.dart';
import '../model/regularization_response_model.dart';
import '../../profile/controller/profile_controller.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/extension/sized_box_extension.dart';
import '../../../utils/pagination/pagination_widget.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/constants/app_strings.dart';
import '../../../utils/constants/button_strings.dart';
import '../../../utils/navigation/app_routes.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/bottomSheet/common_bottom_sheet.dart';
import '../../../utils/widgets/buttons/primary_elevated_button.dart';
import '../../../utils/widgets/data_not_found/data_not_found_button_widget.dart';
import '../../dashboard/controller/calendar_controller.dart';
import '../controller/leave_controller.dart';
import '../../../features/bottom_nav_bar/bottom_nav_bar_controller.dart';
import '../../../utils/date_conversion.dart';
import '../repo/leave_repo.dart';
import 'custom_leave_balance_card_widget.dart';
import 'custom_leave_history_card_widget.dart';
import 'custom_regularization_card_widget.dart';
import 'custom_compensatory_off_card_widget.dart';
import '../../dashboard/widget/attendance_regulization_bottomsheet_widget.dart';
import '../../dashboard/controller/attendance_regularization_controller.dart';
import '../../dashboard/controller/shift_controller.dart';
import 'cancel_regularization_bottomsheet.dart';
import '../view/leave_details_screen.dart';
import '../model/get_my_own_break_attachment_model.dart' as break_model;
import '../../regulation_request/widget/break_adjustment_card_widget.dart';
import '../../regulation_request/controller/regulation_controller.dart';
import 'custom_hybrid_work_card_widget.dart';
import 'delete_confirmation_dialog.dart';
import 'custom_invalid_attendance_card_widget.dart';
import 'custom_outdoor_duty_card_widget.dart';
import '../../regulation_request/view/hybrid_workflow_screen.dart';

class LeaveDashboardWidget extends StatelessWidget {
  const LeaveDashboardWidget({super.key});

  @override
  Widget build(BuildContext context) {
    // Get the controller for permission checking
    final BottomNavBarController bottomNavController =
        Get.find<BottomNavBarController>();
    final ProfileController profileController = Get.put(ProfileController());
    final LeaveController leaveController = Get.find<LeaveController>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppStrings.leaveManagementText,
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: AppColors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (bottomNavController.hasPermissionAction('LM', 'Apply Leave'))
                PrimaryElevatedButton(
                  label: ButtonStrings.applyLeaveText,
                  onPressed: () async {
                    await profileController.getAllProfileUserData();
                    GoRouter.of(context).push(AppRoutes.leaveApplyScreen);
                  },
                  buttonColor: AppColors.parentBgColor,
                  showIcon: true,
                  iconPath: AppImages.coreArrowRight,
                )
              else
                // Show disabled button or nothing if no permission
                const PrimaryElevatedButton(
                  label: ButtonStrings.applyLeaveText,
                  onPressed: null, // Disabled
                  buttonColor: AppColors.textGreyColor,
                  showIcon: true,
                  iconPath: AppImages.coreArrowRight,
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        const Divider(color: AppColors.textGreyColor),
        const SizedBox(height: 10),
        GetBuilder<LeaveController>(
          id: LeaveController.leaveCountWidgetKey,
          builder: (controller) {
             final leaveStatistics = controller.leaveDataResponseCount?.leaveStatistics;
            final filteredList = leaveStatistics?.where((group) {
                  if (group.leaveType == null || group.remaining == null) {
                    return false;
                  }
                  final total = _toDouble(group.total);
                  final taken = _toDouble(group.taken);
                  return total > 0 || taken > 0;
            }).toList() ?? [];

            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (filteredList.length > 2)
                  GestureDetector(
                    onTap: () {
                      if (controller.isLeaveTypesExpanded) {
                        controller.toggleLeaveTypesExpansion();
                      } else {
                        // Navigator.of(context).push(
                        //   MaterialPageRoute(
                        //     builder: (_) => const LeaveTypesScreen(),
                        //   ),
                        // );
                         LocalStorageKeyStrings.appNavKey.currentContext
                                    ?.push(
                          AppRoutes.leaveTypeScreen,
                        ).then((_) {
                           controller.expandedLeaveTypeIndex = null;
                           controller.update([LeaveController.leaveCountWidgetKey]);
                        });
                      }
                               
                    },
                   
                    child: Text(
                      controller.isLeaveTypesExpanded
                          ? "View Less"
                          : "View All",
                      style: AppTextStyle.mediumNormalText.copyWith(
                        color: AppColors.parentBgColor,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
        10.height,
        GetBuilder<LeaveController>(
          id: LeaveController.leaveCountWidgetKey,
          builder: (controller) {
            final leaveStatistics =
                controller.leaveDataResponseCount?.leaveStatistics;
            if (leaveStatistics == null || leaveStatistics.isEmpty) {
              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "No Leave Type Available",
                    style: AppTextStyle.mediumNormalText.copyWith(
                      color: AppColors.textGreyColor,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              );
            }
            final filteredLeaveStatistics = leaveStatistics.where((group) {
                  if (group.leaveType == null || group.remaining == null) {
                    return false;
                  }

                  final totalValue = _toDouble(group.total);
                  final takenValue = _toDouble(group.taken);
                  return totalValue > 0 || takenValue > 0;
            }).toList();

            if (filteredLeaveStatistics.isEmpty) {
              return const SizedBox.shrink();
            }

            if (controller.isLeaveTypesExpanded) {
              return Flexible(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      ...filteredLeaveStatistics.map((group) {
                        return CustomLeaveBalanceCardWidget(
                          title: _displayLeaveType(group.leaveType),
                          used: _toDouble(group.taken),
                          total: _toDouble(group.total),
                          onTap: () {},
                        );
                      }),
                    ],
                  ),
                ),
              );
            } else {
              return SizedBox(
                height: 90,
                child: ListView.builder(
                  padding: EdgeInsets.zero,
                  physics: const BouncingScrollPhysics(),
                  scrollDirection: Axis.horizontal,
                  itemCount: filteredLeaveStatistics.length,
                  itemBuilder: (context, index) {
                    final group = filteredLeaveStatistics[index];

                    return CustomLeaveBalanceCardWidget(
                      title: _displayLeaveType(group.leaveType),
                      used: _toDouble(group.taken),
                      total: _toDouble(group.total),
                      isExpanded: controller.isLeaveTypeCardExpanded(index),
                      onTap: () => controller.toggleLeaveTypeCardExpansion(index),
                    );
                  },
                ),
              );
            }
          },
        ),
        const SizedBox(height: 10),

        // Tab Bar
        GetBuilder<LeaveController>(
          id: LeaveController.leaveRequestWidgetKey,
          builder: (controller) {
            return Column(
              children: [
                // Tab Headers
                Builder(
                  builder: (context) {
                    final bool hasBAPermission = bottomNavController.hasPermissionAction('BA', 'my_own');
                    final bool hasHWPermission = bottomNavController.hasPermissionAction('HW', 'create');
                    final bool hasINVPPermission = bottomNavController.hasPermissionAction('INVP', 'my_own');
                    final bool hasODTDPermission =  bottomNavController.hasPermissionAction('ODTD', 'read');

                    List<Widget> tabWidgets = [
                      _buildTabButton("Leaves", 0, controller.selectedTabIndex, controller.selectTab),
                      _buildTabButton("Regularize", 1, controller.selectedTabIndex, controller.selectTab),
                      _buildTabButton("Comp off", 2, controller.selectedTabIndex, controller.selectTab),
                    ];

                    if (hasBAPermission) {
                      tabWidgets.add(_buildTabButton("Break Adjustment", 3, controller.selectedTabIndex, controller.selectTab));
                    }
                    if (hasHWPermission) {
                      tabWidgets.add(_buildTabButton("Work From Home Requests", 4, controller.selectedTabIndex, controller.selectTab));
                    }
                    if (hasINVPPermission) {
                      tabWidgets.add(_buildTabButton("Invalid Attendance Requests", 5, controller.selectedTabIndex, controller.selectTab));
                    }
                    if (hasODTDPermission) {
                      tabWidgets.add(_buildTabButton("Outdoor Duty Requests", 6, controller.selectedTabIndex, controller.selectTab));
                    }
                    bool fewTabs = tabWidgets.length <= 3;

                    List<Widget> rowChildren = [];
                    for (int i = 0; i < tabWidgets.length; i++) {
                      rowChildren.add(
                        fewTabs ? Expanded(child: tabWidgets[i]) : tabWidgets[i]
                      );
                      if (i < tabWidgets.length - 1) {
                        rowChildren.add(8.width);
                      }
                    }

                    if (fewTabs) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: rowChildren,
                        ),
                      );
                    } else {
                      return SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: rowChildren,
                        ),
                      );
                    }
                  },
                ),
                const SizedBox(height: 4),
                const Divider(color: AppColors.textGreyColor),
              ],
            );
          },
        ),
        Expanded(
          child: GetBuilder<LeaveController>(
            id: LeaveController.leaveRequestWidgetKey,
            builder: (controller) {
              return _buildTabContent(controller,profileController);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildTabButton(String title, int index, int selectedIndex, Function(int) onTap) {
    final isSelected = selectedIndex == index;

    return GestureDetector(
      onTap: () => onTap(index),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.parentBgColor : AppColors.cardBackgroundColor,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? AppColors.parentBgColor : AppColors.textGreyColor,
            width: 1,
          ),
        ),
        child: Text(
          title,
          style: AppTextStyle.mediumNormalText.copyWith(
            color: isSelected ? AppColors.white : AppColors.white.withValues(alpha: 0.7),
            fontSize: 14,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget _buildTabContent(LeaveController controller,ProfileController profileController) {
    switch (controller.selectedTabIndex) {
      case 0: // Leave
        return _buildLeaveContent(controller,profileController);
      case 1: // Regularization
        return _buildRegularizationContent(controller);
      case 2: // Compensatory Off
        return _buildCompensatoryOffContent(controller);
      case 3: // Break Adjustment
        return _buildBreakAdjustmentContent(controller);
      case 4: // Hybrid Work
        return _buildHybridWorkContent(controller);
      case 5: // Invalid Attendance
        return _buildInvalidAttendanceContent(controller);
      case 6: // Outdoor Duty
        return _buildOutdoorDutyContent(controller);
      default:
        return _buildLeaveContent(controller, profileController);
    }
  }
Widget _buildHybridWorkContent(LeaveController controller) {
  return GetBuilder<LeaveController>(
    id: LeaveController.hybridWorkWidgetKey,
    builder: (controller) {
      if (controller.isLoadingHybridWork && controller.hybridWorkData.isEmpty) {
        return const Center(
          child: CircularProgressIndicator(color: AppColors.parentBgColor),
        );
      }

      return Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: Align(
              alignment: Alignment.centerRight,
              child: GestureDetector(
                onTap: () {
                  controller.openApplyHybridWork();
                },
                child: Text(
                  "Apply",
                  style: AppTextStyle.mediumNormalText.copyWith(
                    color: AppColors.parentBgColor,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),

          if (controller.hybridWorkData.isEmpty)
            Expanded(
              child: RefreshIndicator.adaptive(
                onRefresh: () async {
                  await controller.getHybridWorkData(isInitial: true);
                },
                color: AppColors.parentBgColor,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      30.height,
                      const DataNotFoundButtonWidget(
                        buttonActive: false,
                        title: "No hybrid work requests available.",
                        des: "",
                      ),
                    ],
                  ),
                ),
              ),
            )
          else
            Expanded(
              child: RefreshIndicator.adaptive(
                onRefresh: () async {
                  await controller.getHybridWorkData(isInitial: true);
                },
                color: AppColors.parentBgColor,
                child: PaginationWidget(
                  totalRecords: controller.hybridWorkTotalItems,
                  itemCount: controller.hybridWorkData.length,
                  pageSize: 10,
                  fetchData: (page, limit) async {
                    await controller.loadMoreHybridRequests();
                  },
                  itemBuilder: (context, index) {
                    final hybridData = controller.hybridWorkData[index];
                    final isExpanded = controller.isCardExpanded(index);
                    final isRejectedReasonExpanded =
                        controller.isRejectedReasonExpanded(index);

                    return CustomHybridWorkCardWidget(
                      hybridData: hybridData,
                      index: index,
                      isExpanded: isExpanded,
                      onToggle: () => controller.toggleCardExpansion(index),
                      isRejectedReasonExpanded: isRejectedReasonExpanded,
                      onToggleRejectedReason: () =>
                          controller.toggleRejectedReasonExpansion(index),
                      onEdit: () => controller.openUpdateHybridWorkRequest(hybridData),
                      onDelete: () {
                        DeleteConfirmationDialog.show(
                          context: context,
                          title: "Delete Hybrid Work Request",
                          message: "Are you sure you want to delete this request?",
                          onCancel: () {},
                          onConfirm: () {
                            controller.deleteHybridWorkRequest(hybridData.id);
                          },
                        );
                      },
                      onTap: () async {
                        if (hybridData.id.isNotEmpty) {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => HybridWorkflowScreen(
                                triggerId: hybridData.id,
                                title: 'Hybrid Approval Workflow',
                                isReadOnly: true,
                              ),
                            ),
                          );
                          controller.getHybridWorkData(isInitial: true);
                        }
                      },
                    );
                  },
                  shimmer: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: SizedBox(
                      height: 90,
                      child: Center(
                        child: CircularProgressIndicator(color: AppColors.parentBgColor),
                      ),
                    ),
                  ),
                  noResultFound: const SingleChildScrollView(
                    child: DataNotFoundButtonWidget(
                      buttonActive: false,
                      title: "No hybrid work requests available.",
                      des: "",
                    ),
                  ),
                  shrinkWrap: true,
                ),
              ),
            ),
        ],
      );
    },
  );
}

  Widget _buildInvalidAttendanceContent(LeaveController controller) {
    return GetBuilder<LeaveController>(
      id: LeaveController.invalidAttendanceWidgetKey,
      builder: (controller) {
        if (controller.isLoadingInvalidAttendance &&
            controller.invalidAttendanceData.isEmpty) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.parentBgColor),
          );
        }

        return RefreshIndicator.adaptive(
          onRefresh: () async {
            await controller.getInvalidAttendanceData(isInitial: true);
          },
          color: AppColors.parentBgColor,
          child: PaginationWidget(
            totalRecords: controller.invalidAttendanceTotalItems,
            itemCount: controller.invalidAttendanceData.length,
            pageSize: 10,
            fetchData: (page, limit) async {
              await controller.loadMoreInvalidAttendance();
            },
            itemBuilder: (context, index) {
              final invalidData = controller.invalidAttendanceData[index];
              final isExpanded = controller.isCardExpanded(index);

              return CustomInvalidAttendanceCardWidget(
                data: invalidData,
                index: index,
                isExpanded: isExpanded,
                onToggle: () => controller.toggleCardExpansion(index),
                onEdit: () {
                  context.push(
                    AppRoutes.invalidAttendanceScreen,
                    extra: {
                      'attendance_id': invalidData.attendanceId ?? '',
                      'date': invalidData.date ?? '',
                      'is_edit_mode': true,
                      'request_id': invalidData.id ?? '',
                      'reason': invalidData.reason ?? '',
                    },
                  );
                },
                onDelete: () {
                  DeleteConfirmationDialog.show(
                    context: context,
                    title: "Delete Invalid Attendance Request",
                    message: "Are you sure you want to delete this request?",
                    onCancel: () {},
                    onConfirm: () {
                      if (invalidData.id != null) {
                        controller.deleteInvalidAttendance(invalidData.id!);
                      }
                    },
                  );
                },
              );
            },
            shimmer: const Center(
              child: CircularProgressIndicator(color: AppColors.parentBgColor),
            ),
            noResultFound: const SingleChildScrollView(
              physics: AlwaysScrollableScrollPhysics(),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  DataNotFoundButtonWidget(
                    buttonActive: false,
                    title: "No invalid attendance requests available.",
                    des: "",
                  ),
                ],
              ),
            ),
            shrinkWrap: true,
          ),
        );
      },
    );
  }

  Widget _buildLeaveContent(
      LeaveController controller, ProfileController profileController) {
    if (controller.isoading && controller.paginatedLeaveRequests.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.parentBgColor),
      );
    }
    return RefreshIndicator.adaptive(
      onRefresh: () async {
        await controller.getAllLeaveRequest(isInitial: true);
        await controller.refreshData();
        await controller.refreshLeaveData();
      },
      child: PaginationWidget(
        totalRecords: controller.totalItems,
        itemCount: controller.paginatedLeaveRequests.length,
        pageSize: controller.pageSize,
        fetchData: (page, limit) async {
          await controller.loadMoreLeaveRequests();
        },
        itemBuilder: (context, index) {
          final leave = controller.paginatedLeaveRequests[index];
          final formattedDateFrom = leave.leaveFrom != null
              ? DateTimeConversion.formatDateTimeWithIST(leave.leaveFrom)
              : "";
          final formattedDateTo = leave.leaveTill != null
              ? DateTimeConversion.formatDateTimeWithIST(leave.leaveTill)
              : "";
          final fromDate = leave.leaveFrom;
          final toDate = leave.leaveTill;
          final bool isSameDate = fromDate != null &&
              toDate != null &&
              fromDate.year == toDate.year &&
              fromDate.month == toDate.month &&
              fromDate.day == toDate.day;
          final dateRangeDisplay = isSameDate
              ? formattedDateFrom
              : '$formattedDateFrom to $formattedDateTo';
        final isReasonExpanded = controller.isSectionExpanded(index, 'reason');
        final isCancelExpanded = controller.isSectionExpanded(index, 'cancel');
          final isExpanded = controller.isCardExpanded(index);

          return CustomLeaveHistoryCardWidget(
            title: _displayLeaveType(leave.leaveTypeDetails.name),
            days: _formatDaysLabel(leave.noOfDays),
            dateRange: dateRangeDisplay.toString(),
            status: leave.status ?? '',
            reason: leave.leaveReason ?? '',
            index: index,
            isExpanded: isExpanded,
            leaveRequest: leave,
            isReasonExpanded: isReasonExpanded,
            isCancelExpanded: isCancelExpanded,
            onToggleReason: () => controller.toggleCardSection(index, 'reason'),
            onToggleCancel: () => controller.toggleCardSection(index, 'cancel'),
            onCardTap: () {
              final user = profileController.profileUserDataResponse?.user;
            final userName = (user?.firstName != null || user?.lastName != null)
                  ? '${user?.firstName ?? ''} ${user?.lastName ?? ''}'.trim()
                  : 'My Leave';

              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => LeaveDetailsScreen(
                    leaveId: leave.id!,
                    userName: userName,
                  ),
                ),
              );
            },
          );
        },
        shimmer: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: SizedBox(
            height: 90,
            child: Center(
              child: CircularProgressIndicator(color: AppColors.parentBgColor),
            ),
          ),
        ),
        noResultFound: const SingleChildScrollView(
          child: DataNotFoundButtonWidget(
            buttonActive: false,
            title: "No leave requests available.",
            des: "",
          ),
        ),
      ),
    );
  }

  Widget _buildRegularizationContent(LeaveController controller) {
    return GetBuilder<LeaveController>(
      id: LeaveController.regularizationWidgetKey,
      builder: (controller) {
        if (controller.isLoadingRegularization) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.parentBgColor),
          );
        }

        if (controller.regularizationData.isEmpty) {
          return RefreshIndicator.adaptive(
            onRefresh: () async {
              await controller.refreshRegularizationData();
              await controller.refreshData();
              await controller.refreshLeaveData();
            },
            color: AppColors.parentBgColor,
            child: const SingleChildScrollView(
              physics: AlwaysScrollableScrollPhysics(),
              child: DataNotFoundButtonWidget(buttonActive: false, title: "No regularization requests available.", des:""),
            ),
          );
        }

        return RefreshIndicator.adaptive(
          onRefresh: () async {
            await controller.refreshRegularizationData();
            // await controller.refreshData();
            // await controller.refreshLeaveData();
          },
          color: AppColors.parentBgColor,
          child: PaginationWidget(
            totalRecords: controller.regularizationTotalItems,
            itemCount: controller.regularizationData.length,
            pageSize: controller.pageSize,
            fetchData: (page, limit) async {
              await controller.loadMoreRegularizationData();
            },
            itemBuilder: (context, index) {
              final regularization = controller.regularizationData[index];
              final isExpanded = controller.isCardExpanded(index);
              final isCancelReasonExpanded = controller.isCancelReasonExpanded(index);
              return CustomRegularizationCardWidget(
                regularizationData: regularization,
                index: index,
                isExpanded: isExpanded,
                isCancelReasonExpanded: isCancelReasonExpanded,
                onToggle: () => controller.toggleCardExpansion(index),
                onToggleCancelReason: () => controller.toggleCancelReasonExpansion(index),
                onEdit: () => _handleEditRegularization(regularization),
                onCancel: () => _handleCancelRegularization(regularization),
              );
            },
            shimmer: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: SizedBox(
                height: 90,
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.parentBgColor),
                ),
              ),
            ),
            noResultFound: const SingleChildScrollView(
              child: DataNotFoundButtonWidget(buttonActive: false, title: "No regularization requests available.",des: "",),
            ),
            shrinkWrap: true,
          ),
        );
      },
    );
  }

  Widget _buildCompensatoryOffContent(LeaveController controller) {
    return GetBuilder<LeaveController>(
      id: LeaveController.compensatoryOffWidgetKey,
      builder: (controller) {
        if (controller.isLoadingCompensatoryOff) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.parentBgColor),
          );
        }

        if (controller.compensatoryOffData.isEmpty) {
          return RefreshIndicator.adaptive(
            onRefresh: () async {
              await controller.refreshCompensatoryOffData();
              // await controller.refreshData();
              // await controller.refreshLeaveData();

            },
            color: AppColors.parentBgColor,
            child: const SingleChildScrollView(
              physics: AlwaysScrollableScrollPhysics(),
              child: DataNotFoundButtonWidget(buttonActive: false, title: "No compensatoryOf requests available.",des:""),
            ),
          );
        }

        return RefreshIndicator.adaptive(
          onRefresh: () async {
            await controller.refreshCompensatoryOffData();
            // await controller.refreshData();
            // await controller.refreshLeaveData();
          },
          color: AppColors.parentBgColor,
          child: PaginationWidget(
            totalRecords: controller.compensatoryOffTotalItems,
            itemCount: controller.compensatoryOffData.length,
            pageSize: controller.pageSize,
            fetchData: (page, limit) async {
              await controller.loadMoreCompensatoryOffData();
            },
            itemBuilder: (context, index) {
              final compensatoryOff = controller.compensatoryOffData[index];
                final isExpanded =
                                  controller.isCardExpanded(index);
              return CustomCompensatoryOffCardWidget(
                compensatoryOffData: compensatoryOff,
                index: index, isExpanded: isExpanded,
                                  onToggle: () =>
                                      controller.toggleCardExpansion(index),
              );
            },
            shimmer: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: SizedBox(
                height: 90,
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.parentBgColor),
                ),
              ),
            ),
            noResultFound: const SingleChildScrollView(
              child: DataNotFoundButtonWidget(buttonActive: false, title: "No CompensatoryOf requests available.",des:""),
            ),
            shrinkWrap: true,
          ),
        );
      },
    );
  }

  void _handleEditRegularization(regularizationData) async {
    try {
      final attendanceController = Get.put(AttendanceRegularizationController());

      if (attendanceController.isRegularizeBottomSheetOpen) {
        return;
      }

      attendanceController.isRegularizeBottomSheetOpen = true;

      final shiftController = Get.put(ShiftController());
      final profileController = Get.put(ProfileController());
      final calendarController = Get.put(CalendarController());
      final leaveRepo = LeaveRepo();

      final String regId = regularizationData.id?.toString() ?? '';
      if (regId.isEmpty) {
        attendanceController.isRegularizeBottomSheetOpen = false;
        return;
      }

      final details = await leaveRepo.getRegularizationDetails(regularizationId: regId);
      final dataToUse = details ?? regularizationData;

      final String? isoDate = dataToUse.date;
      if (isoDate != null && isoDate.isNotEmpty) {
        try {
          final DateTime parsed = DateTime.parse(isoDate);
          await calendarController.selectDate(parsed);
        } catch (_) {}
      }

      await shiftController.fetchShifts();
      await profileController.getAllProfileUserData();

      if (dataToUse.shiftId != null && dataToUse.shiftId!.isNotEmpty) {
        shiftController.updateShiftForRegularization(dataToUse.shiftId);
      } else {
        shiftController.initializeShiftForRegularization();
      }

      CommonBottomSheet.show(
        body: AttendanceRegularizationBottomSheet(
          editData: dataToUse,
          isEditMode: true,
        ),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(LocalStorageKeyStrings.appNavKey.currentContext!).size.width,
          maxHeight: MediaQuery.of(LocalStorageKeyStrings.appNavKey.currentContext!).size.height,
        ),
      ).whenComplete(() {
        attendanceController.resetForm();
        attendanceController.isRegularizeBottomSheetOpen = false;
      });
    } catch (e) {
      log("Error opening edit regularization: $e");
      final attendanceController = Get.find<AttendanceRegularizationController>();
      attendanceController.isRegularizeBottomSheetOpen = false;
    }
  }

  void _handleCancelRegularization(RegularizationData regularizationData) {
    try {
      final leaveController = Get.find<LeaveController>();

      if (leaveController.leaveCancleReason) {
        log("Cancel regularization already in progress, ignoring duplicate click");
        return;
      }

      leaveController.leaveCancleReason = true;

      CommonBottomSheet.show(
        body: CancelRegularizationBottomsheet(
          regularizationData: regularizationData,
        ),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(LocalStorageKeyStrings.appNavKey.currentContext!).size.width,
          maxHeight: MediaQuery.of(LocalStorageKeyStrings.appNavKey.currentContext!).size.height * 0.85,
        ),
      ).whenComplete(() {
        leaveController.leaveCancleReason = false;
      });
    } catch (e) {
      log("Error opening cancel regularization: $e");
      final leaveController = Get.find<LeaveController>();
      leaveController.leaveCancleReason = false;
    }
  }

  Widget _buildBreakAdjustmentContent(LeaveController controller) {
    return GetBuilder<LeaveController>(
      id: LeaveController.breakAdjustmentWidgetKey,
      builder: (controller) {
        if (controller.isLoadingBreakAdjustment) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.parentBgColor),
          );
        }

        if (controller.breakAdjustmentData.isEmpty) {
          return RefreshIndicator.adaptive(
            onRefresh: () async {
              await controller.getBreakAdjustmentData(isInitial: true);
            },
            color: AppColors.parentBgColor,
            child: const SingleChildScrollView(
              physics: AlwaysScrollableScrollPhysics(),
              child: DataNotFoundButtonWidget(
                buttonActive: false,
                title: "No break adjustment requests available.",
                des: "",
              ),
            ),
          );
        }

        return RefreshIndicator.adaptive(
          onRefresh: () async {
            await controller.getBreakAdjustmentData(isInitial: true);
          },
          color: AppColors.parentBgColor,
          child: PaginationWidget(
            totalRecords: controller.breakAdjustmentTotalItems,
            itemCount: controller.breakAdjustmentData.length,
            pageSize: 10,
            fetchData: (page, limit) async {
              await controller.loadMoreBreakAdjustmentRequests();
            },
            itemBuilder: (context, index) {
              final break_model.Datum breakAdjustment = controller.breakAdjustmentData[index];
              final isExpanded = controller.isCardExpanded(index);

              return BreakAdjustmentCardWidget(
                showFullDetails: false,
                showStatusBorder: true,
                employeeName: "${breakAdjustment.actionTakenByUser.firstName} ${breakAdjustment.actionTakenByUser.lastName}",
                approvedBy: "${breakAdjustment.actionTakenByUser.firstName} ${breakAdjustment.actionTakenByUser.lastName}",
                status: breakAdjustment.status,
                date:
                DateTimeConversion.formatBackendDateWithIST(breakAdjustment.date.toString()),
                breakStartTime: DateTimeConversion.formatTimeWithIST(breakAdjustment.breakStartTime),
                resumedTime: DateTimeConversion.formatTimeWithIST(breakAdjustment.resumedTime),
                reason: breakAdjustment.reason,
                rejectionReason: breakAdjustment.rejectedReason?.toString(),
                index: index,
                isExpanded: isExpanded,
                onToggle: () => controller.toggleCardExpansion(index),
                isSubRowExpanded: (id) => controller.isInfoExpanded(id),
                onToggleSubRow: (id) => controller.toggleInfoExpansion(id),
                proof: breakAdjustment.proof,
                onViewProof: breakAdjustment.proof.isNotEmpty
                    ? () {
                        final List<String> proofUrls = breakAdjustment.proofs
                            .map((p) => p.url.toString() )
                            .where((url) => url.isNotEmpty)
                            .toList();
                        if (proofUrls.isNotEmpty) {
                          if (!Get.isRegistered<RegularizationController>()) {
                            Get.put(RegularizationController());
                          }
                          final regulationController = Get.find<RegularizationController>();
                          regulationController.viewProofAttachment(proofUrls, context);
                        } else {
                          ToastServices.error("Error", "No valid attachments available");
                        }
                      }
                    : null,
              );
            },
            shimmer: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: SizedBox(
                height: 90,
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.parentBgColor),
                ),
              ),
            ),
            noResultFound: const SingleChildScrollView(
              child: DataNotFoundButtonWidget(
                buttonActive: false,
                title: "No break adjustment requests available.",
                des: "",
              ),
            ),
            shrinkWrap: true,
          ),
        );
      },
    );
  }

  Widget _buildOutdoorDutyContent(LeaveController controller) {
    final BottomNavBarController bottomNavController = Get.find<BottomNavBarController>();
    return GetBuilder<LeaveController>(
      id: LeaveController.outdoorDutyWidgetKey,
      builder: (controller) {
        if (controller.isLoadingOutdoorDuty && controller.outdoorDutyRequests.isEmpty) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.parentBgColor),
          );
        }

        return Column(
          children: [
            if (bottomNavController.hasPermissionAction('ODTD', 'create') || bottomNavController.hasPermissionAction('ODTD', 'C'))
              Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: GestureDetector(
                    onTap: () {
                      controller.openApplyOutdoorDuty();
                    },
                    child: Text(
                      "Apply",
                      style: AppTextStyle.mediumNormalText.copyWith(
                        color: AppColors.parentBgColor,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),

            if (controller.outdoorDutyRequests.isEmpty)
              Expanded(
                child: RefreshIndicator.adaptive(
                  onRefresh: () async {
                    await controller.getOutdoorDutyData(isInitial: true);
                  },
                  color: AppColors.parentBgColor,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        30.height,
                        const DataNotFoundButtonWidget(
                          buttonActive: false,
                          title: "No outdoor duty requests available.",
                          des: "",
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else
              Expanded(
                child: RefreshIndicator.adaptive(
                  onRefresh: () async {
                    await controller.getOutdoorDutyData(isInitial: true);
                  },
                  color: AppColors.parentBgColor,
                  child: PaginationWidget(
                    totalRecords: controller.outdoorDutyTotalItems,
                    itemCount: controller.outdoorDutyRequests.length,
                    pageSize: 10,
                    fetchData: (page, limit) async {
                      await controller.loadMoreOutdoorDutyRequests();
                    },
                    itemBuilder: (context, index) {
                      final odData = controller.outdoorDutyRequests[index];
                      final isExpanded = controller.isCardExpanded(index);

                      return CustomOutdoorDutyCardWidget(
                        odData: odData,
                        index: index,
                        isExpanded: isExpanded,
                        onToggle: () => controller.toggleCardExpansion(index),
                        isRejectedReasonExpanded: controller.isRejectedReasonExpanded(index),
                        onToggleRejectedReason: () => controller.toggleRejectedReasonExpansion(index),
                        onEdit: () => controller.openUpdateOutdoorDutyRequest(odData),
                        onDelete: () => controller.showOutdoorDutyDeleteConfirmation(context, odData.id ?? ''),
                        onCancel: () => controller.openCancelOutdoorDutyRequest(context, odData.id ?? ''),
                        onTap: () {
                          context.push(AppRoutes.outdoorDutyDetailsScreen, extra: {
                            'requestId': odData.id ?? '',
                            'userName': "${odData.user?.firstName} ${odData.user?.lastName}".trim(),
                          });
                        },
                      );
                    }, noResultFound:const DataNotFoundButtonWidget(buttonActive: false, des: '',title: 'No Outdoor Duty Requests Found',), shimmer:const CircularProgressIndicator(color: AppColors.parentBgColor,),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

String _displayLeaveType(String? raw) {
  final key = (raw ?? '').toLowerCase().trim();

  final String roleName =
      GetStorage().read(LocalStorageKeyStrings.roleName)?.toString().toLowerCase() ??
          '';
  final bool isCandidate = roleName == 'candidate';

  if (isCandidate && (key == 'unpaid leave' || key == 'unpaid_leave')) {
    return 'Leave';
  }

  switch (key) {
    case 'unpaid_leave':
      return 'Unpaid Leave';
    case 'compensatory_off':
      return 'Compensatory Off';
    default:
      if (key.isEmpty) return 'Unknown Leave';
      return key
          .split('_')
          .map((w) => w.isEmpty ? w : (w[0].toUpperCase() + w.substring(1)))
          .join(' ');
  }
}

String _formatDays(dynamic value) {
  final numValue = _toDouble(value);
  final isWhole = numValue % 1 == 0;
  if (isWhole) {
    return numValue.toInt().toString();
  }
  return numValue.toString();
}

String _formatDaysLabel(dynamic value) {
  final numValue = _toDouble(value);
  if (numValue == 0) return '';
  if (numValue == 0.5) {
    return '0.5 day';
  }
  final isWhole = numValue % 1 == 0;
  if (isWhole) {
    final intVal = numValue.toInt();
    final unit = intVal == 1 ? 'day' : 'days';
    return '$intVal $unit';
  }
  return '${numValue.toString()} days';
}

double _toDouble(dynamic value) {
  if (value == null) return 0;
  if (value is double) return value;
  if (value is int) return value.toDouble();
  if (value is String) {
    final parsed = double.tryParse(value);
    return parsed ?? 0;
  }
  return 0;
}
