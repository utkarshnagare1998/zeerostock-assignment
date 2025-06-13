import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/utils/date_conversion.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/data_not_found/data_not_found_button_widget.dart';
import '../../../utils/widgets/hc_normal_appbar_widget.dart';
import '../../../features/bottom_nav_bar/bottom_nav_bar_controller.dart'; // Add this import
import '../../leave_request/widget/leave_request_container_widget.dart';
import '../../shimmer/leave_request_shimmer_lodder.dart';
import '../controller/leave_request_controller.dart';
import '../widget/comment_bottom_sheet_widget.dart';

class LeaveRequest extends StatelessWidget {
  const LeaveRequest({super.key});

  @override
  Widget build(BuildContext context) {
    final LeaveRequestController leaveRequestController =
        Get.find<LeaveRequestController>();
    final BottomNavBarController bottomNavController = Get.find<BottomNavBarController>();
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      leaveRequestController.getAllLeaveRequest();
    });
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: Stack(
        children: [
          const Column(
            children: [
              BackgroundImageWidget(
                mobileHeightFactor: 0.25,
                webHeight: 0.2,
                imagePath: AppImages.dashboardScreenBgImage,
              ),
            ],
          ),
          Column(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 20, left: 20, right: 20),
                  child: RefreshIndicator.adaptive(
                    color: AppColors.parentBgColor,
                    onRefresh: () async{
                    },
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        HcNormalAppbarWidget(title: 'Leave Requests'),
                        20.height,
                        Text(
                          "REQUESTS",
                          style: AppTextStyle.mediumHeader.copyWith(
                            fontSize: 15,
                            color: AppColors.white,
                          ),
                        ),
                        20.height,
                        GetBuilder<LeaveRequestController>(
                          id: leaveRequestController.leaveRequestWidgetKey,
                          builder: (controller) {
                            if (controller.isLoading) {
                              return SizedBox(
                                height: MediaQuery.of(context).size.height * 0.7,
                                child: const LeaveRequestShimmerLoader(),
                              );
                            }
                            final leaveRequests =
                                controller.leaveRequestResponse?.leaveRequests;
                    
                            if (leaveRequests == null || leaveRequests.isEmpty) {
                              return const Expanded(
                                child: DataNotFoundButtonWidget(),
                              );
                            }
                    
                            return Expanded(
                              child: ListView.builder(
                                padding: EdgeInsets.zero,
                                physics: const BouncingScrollPhysics(),
                                itemCount: leaveRequests.length,
                                itemBuilder: (context, index) {
                                  final request = leaveRequests[index];
                                  final fromDate = request.dateFrom != null
                                      ? DateTimeConversion.formatDateString(request.dateFrom.toString())
                                      : "N/A";
                                  final toDate = request.dateTo != null
                                      ? DateTimeConversion.formatDateString(request.dateTo.toString())
                                      : "N/A";
                    
                                  final String fullName = [
                                    request.user?.firstName ?? "",
                                    request.user?.middleName ?? "",
                                    request.user?.lastName ?? ""
                                  ].where((name) => name.isNotEmpty).join(" ");
                    
                                  final bool isApproved =
                                      request.status?.toLowerCase() == "approved";
                    
                                  final bool showApprovalButtons =
                                      request.status?.toLowerCase() == "pending";
                                  
                                  // Check permissions for approve/reject actions
                                  final bool canApprove = bottomNavController.hasPermissionAction('LM', 'Update') ||
                                                         bottomNavController.hasPermissionAction('LM', 'Approve Leave');
                                  final bool canReject = bottomNavController.hasPermissionAction('LM', 'Update') ||
                                                        bottomNavController.hasPermissionAction('LM', 'Reject Leave');
                    
                                  return LeaveRequestContainerWidget(
                                    firstname:  request.user?.firstName ?? "Unknown User",
                                    lastname: request.user?.lastName ?? "Unknown User",
                                    leaveType: request.leaveType ?? "Unknown Leave Type",
                                    status:request.status??"",
                                    fromDate: fromDate,
                                    toDate: toDate,
                                    reason: request.leaveReason ?? "No reason provided",
                                    showApprovalButtons: showApprovalButtons && (canApprove || canReject),
                                    isApproved: isApproved,
                                    onApprove: canApprove 
                                        ? () => controller.approveLeave(request.id, "approved") 
                                        : () {},
                                    onReject: canReject 
                                        ? () {
                                            AddReasonSheet.showCommentSheet(
                                              addCallBack: (value) async {
                                                if (value != null && value.isNotEmpty) {
                                                  controller.approveLeave(
                                                      request.id, "rejected",
                                                      reason: value);
                                                }
                                              },
                                            );
                                          }
                                        : () {}, 
                                  );
                                },
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}