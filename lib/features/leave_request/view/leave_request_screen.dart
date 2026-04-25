import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/extension/sized_box_extension.dart';
import '../../../utils/logger_service.dart';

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
        leaveRequestController.getAllLeaveRequest(searchQuery: '');
      }
      leaveRequestController.resetCardExpansion();
    });
  }
  String _formatNoOfDays(dynamic noOfDays) {
    if (noOfDays == null) return "0";
    
    if (noOfDays is String) {
      try {
        final doubleValue = double.parse(noOfDays);
        if (doubleValue == doubleValue.truncateToDouble()) {
          return doubleValue.toInt().toString();
        }
        return doubleValue.toString();
      } catch (e) {
        return noOfDays;
      }
    }
    
    if (noOfDays is int) {
      return noOfDays.toString();
    }
    
    if (noOfDays is double) {
      if (noOfDays == noOfDays.truncateToDouble()) {
        return noOfDays.toInt().toString();
      }
      return noOfDays.toString();
    }
    
    return noOfDays.toString();
  }

  String _formatLeaveType(String? leaveType, {String? requesterRole}) {
    if (leaveType == null || leaveType.isEmpty) {
      return "Unknown Leave Type";
    }

    final String loggedInRole =
        GetStorage().read(LocalStorageKeyStrings.roleName)?.toString().toLowerCase() ??
            '';
    final bool isCandidate = loggedInRole == 'candidate' || 
                             (requesterRole?.toLowerCase() == 'candidate');

    final normalized = leaveType.toLowerCase().trim();
    if (isCandidate && (normalized == 'unpaid leave' || normalized == 'unpaid_leave')) {
      return 'Leave';
    }
    
    final words = leaveType.split(RegExp(r'[\s_-]+'));
    
    final formattedWords = words.map((word) {
      if (word.isEmpty) return word;
      return word[0].toUpperCase() + word.substring(1).toLowerCase();
    });
    
    return formattedWords.join(' ');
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
                      leaveRequestController.clearSelections();
                      await leaveRequestController.getAllLeaveRequest(searchQuery: '');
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
                          id: LeaveRequestController.leaveRequestWidgetKey,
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
                                  shimmer: const Center(
                                    child: CircularProgressIndicator(
                                      color: AppColors.parentBgColor,
                                    ),
                                  ),
                                  noResultFound: const DataNotFoundButtonWidget(
                                    title: "No leave request available",des: "",
                                  ),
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

                                    final String statusName =
                                        request.status.toString();
                                    final bool isApproved =
                                        statusName == "approved";
                                    final bool showApprovalButtons =
                                        statusName == "pending" &&
                                            controller
                                                .shouldShowAnyActionButtons(
                                                    request);
                                    final bool showCancelButton = controller
                                        .shouldShowManagerCancelButton(request);
                                    final bool showCancelIcon = controller
                                        .shouldShowCancelIcon(request);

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
                                    final isReasonExpanded = controller.isSectionExpanded(index, 'reason');
                                    final isCancelExpanded = controller.isSectionExpanded(index, 'cancel');
                                    final isLeaveTypeExpanded = controller.isSectionExpanded(index, 'leaveType');

                                    return Padding(
                                      padding:
                                          const EdgeInsets.only(bottom: 16),
                                      child: LeaveRequestContainerWidget(
                                        isReasonExpanded: isReasonExpanded,
                                        isCancelExpanded: isCancelExpanded,
                                        isLeaveTypeExpanded: isLeaveTypeExpanded,
                                        onToggleReason: () => controller.toggleCardSection(index, 'reason'),
                                        onToggleCancel: () => controller.toggleCardSection(index, 'cancel'),
                                        onToggleLeaveType: () => controller.toggleCardSection(index, 'leaveType'),
                                        index: index,
                                        firstname: request.user?.firstName ??
                                            "Unknown User",
                                        lastname: request.user?.lastName ??
                                            "Unknown User",
                                        leaveType: _formatLeaveType(request.leaveTypeDetails.name, 
                                            requesterRole: (request.user?.userMapping != null && request.user!.userMapping.isNotEmpty) 
                                                ? request.user!.userMapping.first.role.name 
                                                : null),
                                        status: request.status?.name.toLowerCase() ?? "",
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
                                                  addCallBack:
                                                      (value) async {
                                                    if (value.isNotEmpty) {
                                                      LoggerService.log(
                                                          "Reject reason provided: $value");
                                                      controller.approveLeave(
                                                          request.id,
                                                          "rejected",
                                                          reason: value);
                                                    }
                                                  },
                                                );
                                              }
                                            : () {},
                                        noOfDays: _formatNoOfDays(
                                            request.noOfDays),
                                        leaveRequest: request,
                                        showCancelButton: showCancelButton,
                                        showCancelIcon: showCancelIcon,
                                        onCancel: showCancelButton
                                            ? () {
                                                EnhancedCancelReasonSheet
                                                    .showCancelSheet(
                                                  leaveType: _formatLeaveType(request.leaveTypeDetails.name, 
                                                      requesterRole: (request.user?.userMapping != null && request.user!.userMapping.isNotEmpty) 
                                                          ? request.user!.userMapping.first.role.name 
                                                          : null),
                                                  leaveDate:
                                                      request.leaveFrom!,
                                                  addCallBack:
                                                      (reason) async {
                                                    if (reason.isNotEmpty &&
                                                        request.id != null) {
                                                      controller.approveLeave(
                                                          request.id,
                                                          "cancelled",
                                                          reason: reason);
                                                    }
                                                  },
                                                );
                                              }
                                            : null,
                                        onCancelIconPressed:
                                            showCancelIcon
                                                ? () {
                                                    controller.approveLeave(
                                                        request.id,
                                                        "cancelled");
                                                  }
                                                : null,
                                        // approvedBy:
                                            // '${request.approvedBy?.firstName ?? ""} ${request.approvedBy?.lastName ?? ""}',
                                      ),
                                    );
                                  },
                                  separatorBuilder: (context, index) =>
                                      10.height,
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