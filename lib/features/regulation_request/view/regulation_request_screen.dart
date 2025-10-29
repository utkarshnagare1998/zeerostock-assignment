import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:office_book_app/utils/date_conversion.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/pagination/pagination_widget.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/data_not_found/data_not_found_button_widget.dart';
import '../../../utils/widgets/hc_normal_appbar_widget.dart';
import '../../../features/bottom_nav_bar/bottom_nav_bar_controller.dart';
import '../../leave_request/controller/leave_request_controller.dart';
import '../../leave_request/widget/comment_bottom_sheet_widget.dart';
import '../../leave_request/widget/leave_request_container_widget.dart';
import '../controller/regulation_controller.dart';
import '../widget/regulation_widget.dart';
import '../model/regulation_request_response_model.dart';

class RegulationRequestScreen extends StatelessWidget {
  const RegulationRequestScreen({super.key});

  String? _getTotalHours(RegularizationRequest request) {
    try {
      final logs = request.logs;
      if (logs != null && logs is List && logs.isNotEmpty) {
        for (var log in logs) {
          if (log is Map && log.containsKey('total_hours')) {
            String totalHours = log['total_hours'].toString();
            final parts = totalHours.split(':');
            if (parts.length >= 2) {
              return '${parts[0].padLeft(2, '0')}:${parts[1].padLeft(2, '0')}';
            }
            return totalHours;
          }
        }
      }
    } catch (e) {
    }
    return null;
  }

  String? _getShiftTotalTime(RegularizationRequest request) {
    try {
      final shift = request.shift;
      if (shift != null) {
        final totalTime = shift.totalTime;
        if (totalTime != null && totalTime.isNotEmpty) {
          final parts = totalTime.split(':');
          if (parts.length >= 2) {
            return '${parts[0].padLeft(2, '0')}:${parts[1].padLeft(2, '0')}';
          }
          return totalTime;
        }
      }
    } catch (e) {
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
  final RegulationController controller = Get.find<RegulationController>();
  final BottomNavBarController bottomNavController =
      Get.find<BottomNavBarController>();
    final double screenHeight = MediaQuery.of(context).size.height;
    final double headerHeight = screenHeight * 0.17;
     if (controller.selectedType != 'regularization') {
    controller.resetToDefaultTab();
  }


    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (controller.allregularizationrequests.isEmpty) {
      controller.getAllRegulizationRequest(
        page: 1,
        pageSize: controller.pageSize,
        reset: true,
      );
    }      final LeaveRequestController leaveRequestController =
          Get.find<LeaveRequestController>();
       if (leaveRequestController.allLeaveRequests.isEmpty) {
      leaveRequestController.getAllLeaveRequest();
    }
    });

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      floatingActionButton: _buildFilterFab(context),
      floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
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
            padding: const EdgeInsets.only(top: 20,right: 10,left:10),
            child: DefaultTabController(
              length: 3,
              initialIndex: controller.selectedType == 'regularization'
              ? 0
              : controller.selectedType == 'comp-off'
                  ? 1
                  : 2,
                      
              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                      
                children: [
                     HcNormalAppbarWidget(
                      title: 'Team Requests',
                    ),
              SizedBox(height: headerHeight - 20),
                  TabBar(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
                    labelPadding: const EdgeInsets.symmetric(horizontal: 1),
                    isScrollable: false,
                    indicatorSize: TabBarIndicatorSize.tab,
                    indicator: BoxDecoration(
                      color: AppColors.parentBgColor,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    indicatorPadding: const EdgeInsets.symmetric(
                      horizontal: 5,
                    ),
                    labelColor: AppColors.white,
                    unselectedLabelColor: AppColors.white.withOpacity(0.75),
                    labelStyle: AppTextStyle.mediumHeader.copyWith(fontSize: 13),
                    unselectedLabelStyle:
                        AppTextStyle.mediumHeader.copyWith(fontSize: 13),
                    dividerColor: Colors.transparent,
                    overlayColor: MaterialStatePropertyAll(Colors.transparent),
                    onTap: (index) {
                      if (index == 0) {
                        controller.setSelectedType('regularization');
                      } else if (index == 1) {
                        controller.setSelectedType('comp-off');
                      } else {
                        controller.setSelectedType('leaves');
                      }
                    },
                  
                    tabs: [
                      Tab(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              vertical: 2),
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(
                                width: 1, color: AppColors.textGreyColor),
                          ),
                          child: const Center(child: Text('Regularization')),
                        ),
                      ),
                      Tab(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              vertical: 2),
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(
                                width: 1, color: AppColors.textGreyColor),
                          ),
                          child: const Center(child: Text('Compensatory Off')),
                        ),
                      ),
                      Tab(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              vertical: 2),
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(
                                width: 1, color: AppColors.textGreyColor),
                          ),
                          child: const Center(child: Text('Leaves')),
                        ),
                      ),
                      
                    ],
                  ),
                   Expanded(
              child: TabBarView(
                children: [
                  // Regularization Tab
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 9, ),
                    child: _buildRegularizationTab(
                        controller, bottomNavController),
                  ),
                  // Compensatory Off Tab
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 9),
                    child: _buildCompensatoryOffTab(
                        controller, bottomNavController),
                  ),
                  // Leave Requests Tab
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 9),
                    child: _buildLeaveRequestsTab(
                        controller, bottomNavController),
                  ),
                ],
              ),
            ),
                ],
              ),
            ),
          ),
        
        ],
      ),
    );
  }

  // Regularization Tab Content
  Widget _buildRegularizationTab(RegulationController controller,
      BottomNavBarController bottomNavController) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
      15.height,

        Expanded(
          child: GetBuilder<RegulationController>(
            id: RegulationController.uiUpdate,
            builder: (_) {
              if (controller.isLoading &&
                  controller.allregularizationrequests.isEmpty) {
                return const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.parentBgColor,
                  ),
                );
              }

              final allRequests = controller.allregularizationrequests;

              if (!controller.isLoading && allRequests.isEmpty) {
                return const Center(
                  child: DataNotFoundButtonWidget(
                    title: "No requests available",
                    des: "",
                  ),
                );
              }

              final totalRecords = controller.totalRequests;
              
              return RefreshIndicator(
                color: AppColors.parentBgColor,
                backgroundColor: AppColors.cardBackgroundColor,
                onRefresh: () async {
                  await controller.getAllRegulizationRequest(
                    page: 1,
                    pageSize: controller.pageSize,
                    reset: true,
                  );
                },
                child: PaginationWidget(
                  totalRecords: totalRecords,
                  itemCount: allRequests.length,
                  fetchData: controller.fetchRegularizationRequests,
                  shimmer: controller.isPaginationLoading
                      ? const Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Center(
                            child: CircularProgressIndicator(
                              color: AppColors.parentBgColor,
                            ),
                          ),
                        )
                      : const SizedBox.shrink(),
                  noResultFound: const DataNotFoundButtonWidget(
                    des: "",
                  ),
                  itemBuilder: (context, index) {
                    final request = allRequests[index];
                    final date = request.date != null
                        ? DateTimeConversion.formatBackendDateWithIST(
                            request.date.toString())
                        : "-";

                    DateTime? inUtc = request.inTime;
                    DateTime? outUtc = request.outTime;
                    final Duration istOffset =
                        const Duration(hours: 5, minutes: 30);

                    final inTime = inUtc != null
                        ? DateFormat('hh:mm a').format(
                            (inUtc.isUtc ? inUtc : inUtc.toUtc())
                                .add(istOffset),
                          )
                        : "-";

                    final outTime = outUtc != null
                        ? DateFormat('hh:mm a').format(
                            (outUtc.isUtc ? outUtc : outUtc.toUtc())
                                .add(istOffset),
                          )
                        : "-";

                        final bool showInAndOutTime = (inUtc != null || outUtc != null);


                    final isApproved =
                        request.status?.toLowerCase() == "approved";
                    final isPending =
                        request.status?.toLowerCase() == "pending";

                    final canApprove = bottomNavController.hasPermissionAction(
                        'RR', 'Approve');
                    final canReject =
                        bottomNavController.hasPermissionAction('RR', 'Reject');
                    final isExpanded = controller.isCardExpanded(index);
                      final totalHours = _getTotalHours(request);
                              final shiftTotalTime = _getShiftTotalTime(request);

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 15.0),
                      child: RegulationWidget(
                        isExpanded: isExpanded,
                        onToggle: () => controller.toggleCardExpansion(index),
                        index: index,
                        employeeName: request.user?.name ?? "Unknown Employee",
                        status: request.status,
                        date: date,
                        inTime: inTime,
                        outTime: outTime,
                        showInAndOutTime:showInAndOutTime,
                             totalHours: totalHours,
                                  shiftTotalTime: shiftTotalTime,
                        reason: request.reason ?? "No reason provided",
                        isApproved: isApproved,
                        onApprove: (isPending && canApprove)
                            ? () async {
                                await controller.updateRegulizationRequest(
                                  request.id,
                                  "approved",
                                  reason: "",
                                );
                              }
                            : null,
                        onReject: (isPending && canReject)
                            ? () {
                                AddReasonSheet.showCommentSheet(
                                  addCallBack: (value) async {
                                    if (value != null && value.isNotEmpty) {
                                      await controller
                                          .updateRegulizationRequest(
                                        request.id,
                                        "rejected",
                                        reason: value,
                                      );
                                    }
                                  },
                                );
                              }
                            : null,
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildFilterFab(BuildContext context) {
    return FloatingActionButton(
      backgroundColor: AppColors.parentBgColor,
      onPressed: () => _openFilterBottomSheet(context),
      child: const Icon(Icons.filter_list, color: Colors.white),
    );
  }

  void _openFilterBottomSheet(BuildContext context) {
    final RegulationController regCtrl = Get.find<RegulationController>();
    final LeaveRequestController leaveCtrl = Get.find<LeaveRequestController>();

    final List<String> statuses = ['all', 'approved', 'pending', 'rejected', 'cancelled'];
    String current = regCtrl.selectedType == 'leaves'
        ? leaveCtrl.selectedStatus
        : regCtrl.currentSelectedStatus;

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.cardBackgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      isScrollControlled: true,
      builder: (_) {
        String tempSelection = current;
        return StatefulBuilder(
          builder: (context, setState) {
            return SafeArea(
              child: Padding(
                padding: EdgeInsets.only(
                  left: 16,
                  right: 16,
                  top: 10,
                  bottom: MediaQuery.of(context).viewInsets.bottom + 10,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(context).size.height * 0.6,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                    Row(
                      children: [
                        Text(
                          'Filter',
                          style: AppTextStyle.mediumHeader.copyWith(
                            color: AppColors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.close, color: Colors.white),
                        )
                      ],
                    ),
                   8.height,
                    Expanded(
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: statuses.length,
                        itemBuilder: (context, i) {
                          final s = statuses[i];
                      final letter = s.isNotEmpty ? s.substring(0, 1).toUpperCase() : '?';
                          final selected = tempSelection == s;
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                              children: [
                                Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: AppColors.parentBgColor.withOpacity(0.15),
                                    border: Border.all(color: AppColors.parentBgColor, width: 1),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    letter,
                                    style: AppTextStyle.mediumNormalText.copyWith(
                                      color: AppColors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                12.width,
                                Expanded(
                                  child: Text(
                                    s[0].toUpperCase() + s.substring(1),
                                    style: AppTextStyle.mediumNormalText.copyWith(
                                      color: AppColors.white,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                                Checkbox(
                                  value: selected,
                                  onChanged: (_) {
                                    setState(() => tempSelection = s);
                                  },
                                  shape: const CircleBorder(),
                                  side: const BorderSide(color: Colors.white70),
                                  activeColor: AppColors.parentBgColor,
                                  checkColor: Colors.white,
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    7.height,
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.parentBgColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        onPressed: () async {
                          if (regCtrl.selectedType == 'leaves') {
                            leaveCtrl.setSelectedStatus(tempSelection);
                            await leaveCtrl.getAllLeaveRequest();
                          } else if (regCtrl.selectedType == 'regularization') {
                            regCtrl.setSelectedStatusForCurrentTab(tempSelection);
                            await regCtrl.getAllRegulizationRequest(
                              page: 1,
                              pageSize: regCtrl.pageSize,
                              reset: true,
                            );
                          } else if (regCtrl.selectedType == 'comp-off') {
                            regCtrl.setSelectedStatusForCurrentTab(tempSelection);
                            await regCtrl.getAllComOffRequest(
                              page: 1,
                              pageSize: regCtrl.pageSize,
                              reset: true,
                            );
                          }
                          if (context.mounted) Navigator.of(context).pop();
                        },
                        child: Text(
                          'Apply',
                          style: AppTextStyle.mediumNormalText.copyWith(
                            color: AppColors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    8.height,
                  ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  // Compensatory Off Tab Content
Widget _buildCompensatoryOffTab(
    RegulationController controller,
    BottomNavBarController bottomNavController,
  ) {
  return Padding(
    padding: const EdgeInsets.only(top: 15),
    child: Column(
      children: [
        Expanded(
          child: GetBuilder<RegulationController>(
        id: RegulationController.uiUpdate,
        builder: (_) {
          if (controller.isLoading &&
              controller.allcompensatoryOffRequests.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(
                color: AppColors.parentBgColor,
              ),
            );
          }
    
          final allRequests = controller.allcompensatoryOffRequests;
    
          if (!controller.isLoading && allRequests.isEmpty) {
            return const Center(
              child: DataNotFoundButtonWidget(
                title: "No compensatory off requests available",
                des: "",
              ),
            );
          }
    
          final totalRecords = controller.totalRequests;
          return RefreshIndicator(
            color: AppColors.parentBgColor,
            backgroundColor: AppColors.cardBackgroundColor,
            onRefresh: () async {
              await controller.getAllComOffRequest(
                page: 1,
                pageSize: controller.pageSize,
                reset: true,
              );
            },
            child: PaginationWidget(
              totalRecords: totalRecords,
              itemCount: allRequests.length,
              fetchData: (page, limit) async {
                await controller.fetchComOffRequests(page, limit);
              },
              shimmer: controller.isPaginationLoading
                  ? const Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Center(
                        child: CircularProgressIndicator(
                          color: AppColors.parentBgColor,
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
              noResultFound: const DataNotFoundButtonWidget(des: ""),
              itemBuilder: (context, index) {
                final request = allRequests[index];
                final date = request.date != null
                    ? DateTimeConversion.formatBackendDateWithIST(
                        request.date.toString())
                    : "-";
    
                final isApproved = request.status?.toLowerCase() == "approved";
                final isPending = request.status?.toLowerCase() == "pending";
    
                final canApprove =
                    bottomNavController.hasPermissionAction('RR', 'Approve');
                final canReject =
                    bottomNavController.hasPermissionAction('RR', 'Reject');
                final isExpanded = controller.isCardExpanded(index);
    
                return Padding(
                  padding: const EdgeInsets.only(bottom: 15.0),
                  child: RegulationWidget(
                    isExpanded: isExpanded,
                    onToggle: () => controller.toggleCardExpansion(index),
                    index: index,
                    employeeName: request.user?.name ?? "Unknown Employee",
                    date: date,
                    inTime: '',
                    outTime: '',
                    showInAndOutTime: false,
                    reason: request.reason ?? "No reason provided",
                    isApproved: isApproved,
                    totalHours: null,
                    shiftTotalTime: null,
                    onApprove: (isPending && canApprove)
                        ? () async {
                            await controller.updateComOffRequest(
                              request.id,
                              "approved",
                              reason: "",
                            );
                          }
                        : null,
                    onReject: (isPending && canReject)
                        ? () {
                            AddReasonSheet.showCommentSheet(
                              addCallBack: (value) async {
                                if (value != null && value.isNotEmpty) {
                                  await controller.updateComOffRequest(
                                    request.id,
                                    "rejected",
                                    reason: value,
                                  );
                                }
                              },
                            );
                          }
                        : null,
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
  );
}

  // Leave Requests Tab Content
  Widget _buildLeaveRequestsTab(RegulationController controller,
      BottomNavBarController bottomNavController ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
                          15.height,

        Expanded(
          child: GetBuilder<LeaveRequestController>(
            id: LeaveRequestController.leaveRequestWidgetKey,
            builder: (controller) {
              if (controller.isLoading && controller.allLeaveRequests.isEmpty) {
                return const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.parentBgColor,
                  ),
                );
              }

              if (!controller.isLoading &&
                  controller.allLeaveRequests.isEmpty) {
                return const Center(
                  child: DataNotFoundButtonWidget(
                    title: "No leave requests available",
                    des: "",
                  ),
                );
              }

              return RefreshIndicator(
                color: AppColors.parentBgColor,
                backgroundColor: AppColors.cardBackgroundColor,
                onRefresh: () async {
                  await controller.getAllLeaveRequest();
                },
                child: PaginationWidget(
                  totalRecords: controller.totalLeaveRequests,
                  itemCount: controller.allLeaveRequests.length,
                  pageSize: controller.pageSize,
                  fetchData: (page, limit) async {
                    await controller.fetchLeaveRequestsForPagination(
                        page, limit);
                  },
                  itemBuilder: (context, index) {
                    final leave = controller.allLeaveRequests[index];
                    final formattedDateFrom = leave.leaveFrom != null
                        ? DateTimeConversion.formatDateTimeWithIST(
                            leave.leaveFrom)
                        : "";
                    final formattedDateTo = leave.leaveTill != null
                        ? DateTimeConversion.formatDateTimeWithIST(
                            leave.leaveTill)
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
                    final isReasonExpanded =
                        controller.isSectionExpanded(index, 'reason');
                    final isCancelExpanded =
                        controller.isSectionExpanded(index, 'cancel');
                    final isLeaveTypeExpanded =
                        controller.isSectionExpanded(index, 'leaveType');
                           final request =
                                        controller.allLeaveRequests[index];

                    return LeaveRequestContainerWidget(
                      firstname: leave.user?.firstName ?? "Unknown",
                      lastname: leave.user?.lastName ?? "",
                      leaveType: _formatLeaveType(leave.leaveType),
                      fromDate: formattedDateFrom,
                      toDate: formattedDateTo,
                      reason: leave.leaveReason ?? '',
                      status: leave.status ?? '',
                      noOfDays: _formatNoOfDays(leave.noOfDays),
                      leaveRequest: leave,
                      index: index,
                      isReasonExpanded: isReasonExpanded,
                      isCancelExpanded: isCancelExpanded,
                      isLeaveTypeExpanded: isLeaveTypeExpanded,
                      onToggleReason: () =>
                          controller.toggleCardSection(index, 'reason'),
                      onToggleCancel: () =>
                          controller.toggleCardSection(index, 'cancel'),
                      onToggleLeaveType: () =>
                          controller.toggleCardSection(index, 'leaveType'),
                      showApprovalButtons: bottomNavController
                          .hasPermissionAction('LR', 'Approve'),
                      isApproved: leave.status?.toLowerCase() == 'approved',
                      onApprove: leave.status?.toLowerCase() == 'pending'
                          ? () => controller.approveLeave(leave.id, 'approved')
                          : null,
                      onReject: leave.status?.toLowerCase() == 'pending'
                          ? () => AddReasonSheet.showCommentSheet(
                                addCallBack: (value) async {
                                  if (value != null && value.isNotEmpty) {
                                    await controller.approveLeave(
                                        leave.id, 'rejected',
                                        reason: value);
                                  }
                                },
                              )
                          : null,
                      showCancelButton:
                          controller.shouldShowManagerCancelButton(leave),
                      showCancelIcon: controller.shouldShowCancelIcon(leave),
                      onCancel: controller.shouldShowManagerCancelButton(leave)
                          ? () => controller.approveLeave(leave.id, 'cancelled')
                          : null,
                      approvedBy:
                                            '${request.approvedBy?.firstName ?? ""} ${request.approvedBy?.lastName ?? ""}',
                    );
                  },
                  noResultFound: const DataNotFoundButtonWidget(),
                  shimmer: const Center(
                      child: CircularProgressIndicator(
                          color: AppColors.parentBgColor)),
                ),
              );
            },
          ),
        ),
      ],
    );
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

   String _formatLeaveType(String? leaveType) {
    if (leaveType == null || leaveType.isEmpty) {
      return "Unknown Leave Type";
    }
    
    final words = leaveType.split(RegExp(r'[\s_-]+'));
    
    final formattedWords = words.map((word) {
      if (word.isEmpty) return word;
      return word[0].toUpperCase() + word.substring(1).toLowerCase();
    });
    
    return formattedWords.join(' ');
  }
}
