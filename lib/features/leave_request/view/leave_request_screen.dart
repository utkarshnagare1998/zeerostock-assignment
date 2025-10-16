import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/features/leave/controller/leave_controller.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/logger_service.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/date_conversion.dart';
import '../../../utils/pagination/pagination_widget.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/data_not_found/data_not_found_button_widget.dart';
import '../../../utils/widgets/hc_normal_appbar_widget.dart';
import '../../../features/bottom_nav_bar/bottom_nav_bar_controller.dart';
import '../../leave_request/widget/leave_request_container_widget.dart';
import '../../shimmer/leave_request_shimmer_lodder.dart';
import '../controller/leave_request_controller.dart';
import '../widget/comment_bottom_sheet_widget.dart';
import '../../leave/widget/enhanced_cancel_reason_sheet.dart';

class LeaveRequest extends StatefulWidget {
  const LeaveRequest({super.key});

  @override
  State<LeaveRequest> createState() => _LeaveRequestState();
}

class _LeaveRequestState extends State<LeaveRequest> {
  late LeaveRequestController leaveRequestController;
  late BottomNavBarController bottomNavController;
  bool _hasInitialized = false;

  @override
  void initState() {
    super.initState();

    leaveRequestController = Get.find<LeaveRequestController>();
    bottomNavController = Get.find<BottomNavBarController>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_hasInitialized) {
        _hasInitialized = true;
        leaveRequestController.getAllLeaveRequest();
      }
          leaveRequestController.resetCardExpansion();

    });
  }

  @override
  Widget build(BuildContext context) {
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
                    backgroundColor: AppColors.cardBackgroundColor,
                    onRefresh: () async {
                      LoggerService.log("🔄 RefreshIndicator triggered");
                      await leaveRequestController.refreshLeaveRequests();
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
                                height:
                                    MediaQuery.of(context).size.height * 0.7,
                                child: const LeaveRequestShimmerLoader(),
                              );
                            }

                            return Expanded(
                              child: SafeArea(
                                bottom: true,
                                child: PaginationWidget(
                                  totalRecords: controller.totalLeaveRequests,
                                  itemCount: controller.allLeaveRequests.length,
                                  pageSize: controller.pageSize,
                                  fetchData: controller.fetchLeaveRequestsForPagination,
                                  shimmer:const Center(child: CircularProgressIndicator(color: AppColors.parentBgColor,)),
                                  noResultFound: const DataNotFoundButtonWidget(title: "No leave request avilable",des: "",),
                                  shrinkWrap: false,
                                  itemBuilder: (context, index) {
                                    if (index >=
                                        controller.allLeaveRequests.length) {
                                      return const SizedBox.shrink();
                                    }

                                    final request =
                                        controller.allLeaveRequests[index];

                                    final fromDate = request.leaveFrom != null
                                        ? DateTimeConversion.formatDateString(
                                            request.leaveFrom.toString())
                                        : "-";
                                    final toDate = request.leaveTill != null
                                        ? DateTimeConversion.formatDateString(
                                            request.leaveTill.toString())
                                        : "-";

                                    final String statusName = request.status?.toLowerCase() ?? "";
                                    final bool isApproved = statusName == "approved";
                                    final bool showApprovalButtons = statusName == "pending" && controller.shouldShowAnyActionButtons(request);
                                    final bool showCancelButton = controller.shouldShowManagerCancelButton(request);
                                    final bool showCancelIcon = controller.shouldShowCancelIcon(request);

                                    final bool canApprove = bottomNavController
                                            .hasPermissionAction(
                                                'LRT', 'read') ||
                                        bottomNavController.hasPermissionAction(
                                            'LRT', 'approve');
                                    final bool canReject = bottomNavController
                                            .hasPermissionAction(
                                                'LRT', 'read') ||
                                        bottomNavController.hasPermissionAction(
                                            'LRT', 'reject');
final isExpanded = controller.isCardExpanded(index);

                                    return Padding(
                                      padding:
                                          const EdgeInsets.only(bottom: 16),
                                      child: LeaveRequestContainerWidget(
                                        isExpanded: isExpanded,
  onToggle: () => controller.toggleCardExpansion(index),
                                        index: index,
                                        firstname: request.user?.firstName ??
                                            "Unknown User",
                                        lastname: request.user?.lastName ??
                                            "Unknown User",
                                        leaveType: request.leaveType ??
                                            "Unknown Leave Type",
                                        status: request.status ?? "",
                                        fromDate: fromDate,
                                        toDate: toDate,
                                        reason: request.leaveReason ??
                                            "No reason provided",
                                        showApprovalButtons: showApprovalButtons &&
                                                (canApprove || canReject),
                                        isApproved: isApproved,
                                        onApprove: canApprove
                                            ? () {
                                                controller.approveLeave(
                                                    request.id, "approved");
                                              }
                                            : () {},
                                        onReject: canReject
                                            ? () {
                                                AddReasonSheet.showCommentSheet(
                                                  addCallBack: (value) async {
                                                    if (value.isNotEmpty) {
                                                      LoggerService.log(
                                                          "📝 Reject reason provided: $value");
                                                      controller.approveLeave(
                                                          request.id, "rejected",
                                                          reason: value);
                                                    }
                                                  },
                                                );
                                              }
                                            : () {},
                                        noOfDays: (request.noOfDays ==
                                                request.noOfDays
                                                    ?.truncateToDouble())
                                            ? request.noOfDays!
                                                .toInt()
                                                .toString()
                                            : request.noOfDays.toString(),
                                        leaveRequest: request,
                                        showCancelButton: showCancelButton,
                                        showCancelIcon: showCancelIcon,
                                        onCancel: showCancelButton
                                            ? () {
                                                EnhancedCancelReasonSheet
                                                    .showCancelSheet(
                                                  leaveType:
                                                      request.leaveType ??
                                                          "Leave",
                                                  leaveDate: request.leaveFrom!,
                                                  addCallBack: (reason) async {
                                                    if (reason.isNotEmpty &&
                                                        request.id != null) {
                                                      // Manager cancellation - directly set status to canceled
                                                      controller.approveLeave(request.id, "canceled", reason: reason);
                                                    }
                                                  },
                                                );
                                              }
                                            : null,
                                        onCancelIconPressed: showCancelIcon
                                            ? () {
                                                // Direct cancel for pending_for_cancel status
                                                controller.approveLeave(request.id, "canceled");
                                              }
                                            : null,
                                            approvedBy: '${request.approvedBy?.firstName} ${request.approvedBy?.lastName}',
                                      ),
                                    );
                                  },
                                  separatorBuilder: (context, index) => 10.height,
                                ),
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