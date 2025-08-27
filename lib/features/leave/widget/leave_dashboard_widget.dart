import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:office_book_app/features/profile/controller/profile_controller.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/pagination/pagination_widget.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/constants/app_strings.dart';
import '../../../utils/constants/button_strings.dart';
import '../../../utils/navigation/app_routes.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/buttons/primary_elevated_button.dart';
import '../../../utils/widgets/data_not_found/data_not_found_button_widget.dart';
import '../controller/leave_controller.dart';
import '../../../features/bottom_nav_bar/bottom_nav_bar_controller.dart';
import '../../../utils/date_conversion.dart';
import 'custom_leave_balance_card_widget.dart';
import 'custom_leave_history_card_widget.dart';
import 'custom_unpaid_leave_balance_card_widget.dart';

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
        Text(
          AppStrings.leaveManagementText,
          style: AppTextStyle.mediumNormalText.copyWith(
            color: AppColors.white,
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 10),
        const Divider(color: AppColors.textGreyColor),
        const SizedBox(height: 10),
        GetBuilder<LeaveController>(
          id: LeaveController.leaveCountWidgetKey,
          builder: (controller) {
            final leaveStatistics =
                controller.leaveDataResponseCount?.leaveStatistics;

            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "2025-26",
                  style: AppTextStyle.mediumNormalText.copyWith(
                    color: AppColors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (leaveStatistics != null && leaveStatistics.length > 2)
                  GestureDetector(
                    onTap: () {
                      controller.toggleLeaveTypesExpansion();
                    },
                    child: Text(
                      controller.isLeaveTypesExpanded ? "View Less" : "View All",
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

            if (controller.isLeaveTypesExpanded) {
              return Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  ...leaveStatistics.map((group) {
                    if (group.leaveType == null || group.remaining == null) {
                      return const SizedBox();
                    }
                    return CustomLeaveBalanceCardWidget(
                      title: group.leaveType ?? "Unknown Leave",
                      used: group.taken ?? 0,
                      total: group.total ?? 0,
                    );
                  }).toList(),
                  
                  CustomUnpaidLeaveBalanceCardWidget(
                    title: "Unpaid Leave",
                    unpaid: controller.leaveDataResponseCount?.leaveCount?.unpaid ?? 0,
                  ),
                ],
              );
            } else {
              return SizedBox(
                height: 85,
                child: ListView.builder(
                  padding: EdgeInsets.zero,
                  physics: const BouncingScrollPhysics(),
                  scrollDirection: Axis.horizontal,
                  itemCount: leaveStatistics.length + 1, // +1 for Unpaid Leave card
                  itemBuilder: (context, index) {
                    // Show Unpaid Leave card at the end
                    if (index == leaveStatistics.length) {
                      return CustomUnpaidLeaveBalanceCardWidget(
                        title: "Unpaid Leave",
                        unpaid: controller.leaveDataResponseCount?.leaveCount?.unpaid ?? 0,
                      );
                    }

                    final group = leaveStatistics[index];

                    if (group.leaveType == null || group.remaining == null) {
                      return const SizedBox();
                    }
                    return CustomLeaveBalanceCardWidget(
                      title: group.leaveType ?? "Unknown Leave",
                      used: group.taken ?? 0,
                      total: group.total ?? 0,
                    );
                  },
                ),
              );
            }
          },
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              AppStrings.leaveHistoryText,
              style: AppTextStyle.mediumNormalText.copyWith(
                color: AppColors.white,
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
            // Apply Leave Button with Permission Check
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
        const SizedBox(height: 10),
        const Divider(color: AppColors.textGreyColor),
        const SizedBox(height: 10),
        SizedBox(
          height: MediaQuery.of(context).size.height * 0.3,
          child: GetBuilder<LeaveController>(
            id: LeaveController.leaveRequestWidgetKey,
            builder: (controller) {
              return PaginationWidget(
                totalRecords: controller.totalItems,
                itemCount: controller.paginatedLeaveRequests.length,
                pageSize: controller.pageSize,
                fetchData: (page, limit) async {
                  // Do not call getAllLeaveRequest here; call the dedicated loader
                  await controller.loadMoreLeaveRequests();
                },
                itemBuilder: (context, index) {
                  final leave = controller.paginatedLeaveRequests[index];
                  final formattedDateFrom = leave.dateFrom != null
                      ? DateTimeConversion.formatDateTime(leave.dateFrom)
                      : "";
                  final formattedDateTo = leave.dateTo != null
                      ? DateTimeConversion.formatDateTime(leave.dateTo)
                      : "";

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: CustomLeaveHistoryCardWidget(
                      title: leave.leaveType ?? '',
                      days: leave.noOfDays?.toString() ?? '',
                      dateRange: "$formattedDateFrom, $formattedDateTo",
                      status: leave.status ?? '',
                      reason: leave.leaveReason ?? '',
                      index: index,
                    ),
                  );
                },
                shimmer: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: SizedBox(
                    height: 90,
                    child: Center(
                      child: CircularProgressIndicator(
                          color: AppColors.parentBgColor),
                    ),
                  ),
                ),
                noResultFound: const SingleChildScrollView(
                  child: DataNotFoundButtonWidget(buttonActive: false),
                ),
                shrinkWrap: true,
              );
            },
          ),
        ),
      ],
    );
  }
}