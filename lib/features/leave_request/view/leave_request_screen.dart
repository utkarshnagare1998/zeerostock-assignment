import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:intl/intl.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/hc_normal_appbar_widget.dart';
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
          Padding(
            padding: const EdgeInsets.only(top: 20, left: 20, right: 20),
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
                      return Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              size: 50,
                              Icons.history_outlined,
                              color: AppColors.textGreyColor,
                            ),
                            Center(
                              child: Text(
                                "No leave requests available",
                                style: AppTextStyle.mediumNormalText.copyWith(
                                    color: AppColors.textGreyColor,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500),
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    return Expanded(
                      child: ListView.builder(
                        padding: EdgeInsets.zero,
                        physics: const BouncingScrollPhysics(),
                        itemCount: leaveRequests.length,
                        itemBuilder: (context, index) {
                          final request = leaveRequests[index];
                          // Format dates properly
                          final fromDate = request.dateFrom != null
                              ? DateFormat('dd/MM/yyyy')
                                  .format(request.dateFrom!)
                              : "N/A";
                          final toDate = request.dateTo != null
                              ? DateFormat('dd/MM/yyyy').format(request.dateTo!)
                              : "N/A";

                          // Get user's full name
                          final String fullName = [
                            request.user?.firstName ?? "",
                            request.user?.middleName ?? "",
                            request.user?.lastName ?? ""
                          ].where((name) => name.isNotEmpty).join(" ");

                          final bool isApproved =
                              request.status?.toLowerCase() == "approved";

                          final bool showApprovalButtons =
                              request.status?.toLowerCase() == "pending";

                          return LeaveRequestContainerWidget(
                            name:
                                fullName.isNotEmpty ? fullName : "Unknown User",
                            leaveType: request.status ?? "Unknown Leave Type",
                            fromDate: fromDate,
                            toDate: toDate,
                            reason: request.leaveReason ?? "No reason provided",
                            showApprovalButtons: showApprovalButtons,
                            isApproved: isApproved,
                            onApprove: () =>
                                controller.approveLeave(request.id, "approved"),
                            onReject: () {
                              AddReasonSheet.showCommentSheet(
                                addCallBack: (value) async {
                                  if (value != null && value.isNotEmpty) {
                                    controller.approveLeave(
                                        request.id, "rejected",
                                        reason: value);
                                  }
                                },
                              );
                            },
                          );
                        },
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
