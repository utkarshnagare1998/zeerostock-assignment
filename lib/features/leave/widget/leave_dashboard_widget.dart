import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/constants/app_strings.dart';
import '../../../utils/constants/button_strings.dart';
import '../../../utils/navigation/app_routes.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/buttons/primary_elevated_button.dart';
import '../../../utils/widgets/data_not_found/data_not_found_button_widget.dart';
import '../controller/leave_controller.dart';
import '../../../features/bottom_nav_bar/bottom_nav_bar_controller.dart'; // Add this import
import 'custom_leave_balance_card_widget.dart';
import 'custom_leave_history_card_widget.dart';

class LeaveDashboardWidget extends StatelessWidget {
  const LeaveDashboardWidget({super.key});

  @override
  Widget build(BuildContext context) {
    // Get the controller for permission checking
    final BottomNavBarController bottomNavController = Get.find<BottomNavBarController>();
    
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
        Text(
          "2025-26",
          style: AppTextStyle.mediumNormalText.copyWith(
            color: AppColors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        10.height,
        SizedBox(
          height: 85,
          child: GetBuilder<LeaveController>(
            id: LeaveController.leaveCountWidgetKey,
            builder: (controller) {
              if (controller.isLoaddingCount) {
                return const Center(child: CircularProgressIndicator(color: AppColors.parentBgColor,));
              }
              final leaveStatistics = controller.leaveDataResponseCount?.leaveStatistics;
              if (leaveStatistics == null || leaveStatistics.isEmpty) {
                return Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "No Leave Type Available",
                        style: AppTextStyle.mediumNormalText.copyWith(
                            color: AppColors.textGreyColor,
                            fontSize: 16,
                            fontWeight: FontWeight.w500),
                      ),
                    ]);
              }
              return ListView.builder(
                padding: EdgeInsets.zero,
                physics: const BouncingScrollPhysics(),
                scrollDirection: Axis.horizontal,
                itemCount: leaveStatistics.length,
                itemBuilder: (context, index) {
                  final group = leaveStatistics[index];

                  if (group.leaveType == null || group.remaining == null) {
                    return const SizedBox();
                  }
                  return CustomLeaveBalanceCardWidget(
                    title: group.leaveType ?? "Unknown Leave",
                    used: group.taken ?? 0,
                    total: group.remaining ?? 0,
                  );
                },
              );
            },
          ),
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
                onPressed: () =>
                    GoRouter.of(context).push(AppRoutes.leaveApplyScreen),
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
        GetBuilder<LeaveController>(
            id: LeaveController.leaveRequestWidgetKey,
            builder: (controller) {
              if (controller.isLoading) {
                return const Center(child: CircularProgressIndicator(color: AppColors.parentBgColor,));
              }
              final leaveRequest =
                  controller.leaveRequestResponse?.leaveRequests;
              if (leaveRequest == null || leaveRequest.isEmpty) {
                return const DataNotFoundButtonWidget(buttonActive: false,);
              }
              return ListView.builder(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                physics: const BouncingScrollPhysics(),
                itemCount: leaveRequest.length,
                itemBuilder: (context, index) {
                  String formattedDateFrom = leaveRequest[index].dateFrom !=
                          null
                      ? "${leaveRequest[index].dateFrom!.year}-${leaveRequest[index].dateFrom!.month.toString().padLeft(2, '0')}-${leaveRequest[index].dateFrom!.day.toString().padLeft(2, '0')}"
                      : "";
                  String formattedDateTo = leaveRequest[index].dateTo != null
                      ? "${leaveRequest[index].dateTo!.year}-${leaveRequest[index].dateTo!.month.toString().padLeft(2, '0')}-${leaveRequest[index].dateTo!.day.toString().padLeft(2, '0')}"
                      : "";

                  return CustomLeaveHistoryCardWidget(
                      title: leaveRequest[index].leaveType.toString(),
                      days: leaveRequest[index].noOfDays.toString(),
                      dateRange: "$formattedDateFrom, $formattedDateTo",
                      status: leaveRequest[index].status.toString(),
                      reason: leaveRequest[index].leaveReason.toString(), 
                      index: index, 
);
                },
              );
            }),
      ],
    );
  }
}