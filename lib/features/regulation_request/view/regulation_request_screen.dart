import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:office_book_app/utils/date_conversion.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/pagination/pagination_widget.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/data_not_found/data_not_found_button_widget.dart';
import '../../../utils/widgets/hc_normal_appbar_widget.dart';
import '../../../features/bottom_nav_bar/bottom_nav_bar_controller.dart';
import '../../leave/widget/enhanced_cancel_reason_sheet.dart';
import '../../leave_request/controller/leave_request_controller.dart';
import '../../leave_request/widget/comment_bottom_sheet_widget.dart';
import '../../leave_request/widget/leave_request_container_widget.dart';
import '../controller/regulation_controller.dart';
import '../widget/regulation_widget.dart';
import '../model/regulation_request_response_model.dart';

class RegulationRequestScreen extends StatefulWidget {
  const RegulationRequestScreen({super.key});

  @override
  State<RegulationRequestScreen> createState() => _RegulationRequestScreenState();
}

class _RegulationRequestScreenState extends State<RegulationRequestScreen> {

  String? _getTotalHours(RegularizationRequest request) {
  try {
    final logs = request.logs;
    if (logs != null && logs is List && logs.isNotEmpty) {
      for (var log in logs) {
        if (log is Map && log.containsKey('total_hours')) {
          return log['total_hours']?.toString();
        }
      }
    }
  } catch (e) {
    print("Error while getting total hours: $e");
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
  void initState() {
    super.initState();
    final RegulationController controller = Get.find<RegulationController>();
    final LeaveRequestController leaveController = Get.find<LeaveRequestController>();
    controller.selectedType = 'regularization';
    controller.resetAllStatusesToPending();
    controller.allregularizationrequests.clear();
    controller.allcompensatoryOffRequests.clear();
    controller.totalRequests = 0;
    controller.hasMoreData = true;
    // Reset Leaves tab to pending and clear cached list
    leaveController.resetToPendingDefault();
    controller.getAllRegulizationRequest(page: 1, pageSize: controller.pageSize, reset: true);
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
      final LeaveRequestController leaveRequestController =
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
        // Master checkbox - always visible when pending items exist
        GetBuilder<RegulationController>(
          id: RegulationController.uiUpdate,
          builder: (_) {
            final pendingExists = controller.allregularizationrequests.any((r) => (r.status ?? '').toLowerCase() == 'pending');
            if (!pendingExists) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 8),
              child: Row(
                children: [
                  Checkbox(
                    value: controller.masterCheckedForCurrentTab,
                    onChanged: (v) => controller.toggleMasterCheckboxForCurrentTab(v ?? false),
                  ),
                  const Text('Select all pending', style: TextStyle(color: Colors.white)),
                ],
              ),
            );
          },
        ),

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

                     final isCancelExpanded = controller.isCancelReasonExpanded(index);
                    final bool eligible = isPending && controller.selectedType == 'regularization'
                        ? controller.canSelectRegularization(request)
                        : isPending;
                    // Show checkbox if eligible AND selection mode is active
                    final bool showCheckbox = eligible && controller.shouldShowCheckboxesForCurrentTab;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 15.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (showCheckbox)
                            Padding(
                              padding: const EdgeInsets.only(right: 8.0, top: 8.0),
                              child: GetBuilder<RegulationController>(
                                id: RegulationController.uiUpdate,
                                builder: (_) => Checkbox(
                                  value: controller.isCardSelected(request.id ?? ''),
                                  onChanged: (v) {
                                    final id = request.id;
                                    if (id != null) {
                                      controller.toggleCardSelection(id, v ?? false);
                                    }
                                  },
                                ),
                              ),
                            ),
                          Expanded(
                            child: RegulationWidget(
                              isExpanded: isExpanded,
                              onToggle: () => controller.toggleCardExpansion(index),
                              index: index,
                              employeeName: request.user?.name ?? "Unknown Employee",
                              status: request.status,
                              cancelReason: request.cancelReason ?? "",
                              isCancelReasonExpanded: isCancelExpanded,
                              onCancelReasonToggle: () => controller.toggleCancelReasonExpansion(index),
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
        // Approve bar
        GetBuilder<RegulationController>(
          id: RegulationController.uiUpdate,
          builder: (_) => controller.hasAnySelectionInCurrentTab
              ? Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  color: AppColors.cardBackgroundColor,
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle, color: Colors.green),
                      const SizedBox(width: 8),
                      const Expanded(child: Text('Approve selected requests?', style: TextStyle(color: Colors.white))),
                      TextButton(
                        onPressed: () async {
                          final confirmed = await showDialog<bool>(
                            context: context,
                            builder: (_) => AlertDialog(
                              title: const Text('Confirm Approve'),
                              content: const Text('Are you sure you want to approve the selected requests?'),
                              actions: [
                                TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Close')),
                                TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Approve')),
                              ],
                            ),
                          );
                          if (confirmed == true) {
                            await controller.bulkApproveSelected();
                          }
                        },
                        child: const Text('Approve'),
                      )
                    ],
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }


Widget _buildFilterFab(BuildContext context) {
  return Container(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(16),
      gradient: LinearGradient(
        colors: [
          AppColors.parentBgColor,
          AppColors.parentBgColor.withOpacity(0.8),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      boxShadow: [
        BoxShadow(
          color: AppColors.parentBgColor.withOpacity(0.4),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ],
    ),
    child: Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _openFilterBottomSheet(context),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.tune_rounded,
                color: Colors.white,
                size: 24,
              ),
             
            ],
          ),
        ),
      ),
    ),
  );
}

void _openFilterBottomSheet(BuildContext context) {
  final RegulationController regCtrl = Get.find<RegulationController>();
  final LeaveRequestController leaveCtrl = Get.find<LeaveRequestController>();

  final List<Map<String, dynamic>> statuses = [
    {
      'value': 'all',
      'label': 'All Requests',
      'icon': Icons.list_alt_rounded,
      'color': Colors.blue,
    },
    {
      'value': 'approved',
      'label': 'Approved',
      'icon': Icons.check_circle_rounded,
      'color': Colors.green,
    },
    {
      'value': 'pending',
      'label': 'Pending',
      'icon': Icons.schedule_rounded,
      'color': Colors.orange,
    },
    {
      'value': 'rejected',
      'label': 'Rejected',
      'icon': Icons.cancel_rounded,
      'color': Colors.red,
    },
    {
      'value': 'cancelled',
      'label': 'Cancelled',
      'icon': Icons.block_rounded,
      'color': Colors.grey,
    },
  ];

  String current = regCtrl.selectedType == 'leaves'
      ? leaveCtrl.selectedStatus
      : regCtrl.currentSelectedStatus;

  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (_) {
      String tempSelection = current;
      return StatefulBuilder(
        builder: (context, setState) {
          return Container(
            decoration: BoxDecoration(
              color: AppColors.cardBackgroundColor,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(28),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: SafeArea(
              child: Padding(
                padding: EdgeInsets.only(
                  left: 20,
                  right: 20,
                  top: 8,
                  bottom: MediaQuery.of(context).viewInsets.bottom + 20,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 20),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),

                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.parentBgColor.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.filter_list_rounded,
                            color: AppColors.parentBgColor,
                            size: 24,
                          ),
                        ),
                        12.width,
                        Text(
                          'Filter Requests',
                          style: AppTextStyle.mediumHeader.copyWith(
                            color: AppColors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.1),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.close_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    ),

                    20.height,

                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: MediaQuery.of(context).size.height * 0.5,
                      ),
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: statuses.length,
                        itemBuilder: (context, i) {
                          final statusData = statuses[i];
                          final statusValue = statusData['value'] as String;
                          final selected = tempSelection == statusValue;

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: () {
                                  setState(() => tempSelection = statusValue);
                                },
                                borderRadius: BorderRadius.circular(16),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 16,
                                  ),
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? AppColors.parentBgColor.withOpacity(0.15)
                                        : Colors.white.withOpacity(0.05),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: selected
                                          ? AppColors.parentBgColor
                                          : Colors.white.withOpacity(0.1),
                                      width: selected ? 2 : 1,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(10),
                                        decoration: BoxDecoration(
                                          color: (statusData['color'] as Color)
                                              .withOpacity(0.15),
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: Icon(
                                          statusData['icon'] as IconData,
                                          color: statusData['color'] as Color,
                                          size: 22,
                                        ),
                                      ),
                                      16.width,

                                      Expanded(
                                        child: Text(
                                          statusData['label'] as String,
                                          style: AppTextStyle.mediumNormalText.copyWith(
                                            color: AppColors.white,
                                            fontSize: 15,
                                            fontWeight: selected
                                                ? FontWeight.w600
                                                : FontWeight.normal,
                                          ),
                                        ),
                                      ),

                                      AnimatedContainer(
                                        duration: const Duration(milliseconds: 200),
                                        width: 24,
                                        height: 24,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: selected
                                              ? AppColors.parentBgColor
                                              : Colors.transparent,
                                          border: Border.all(
                                            color: selected
                                                ? AppColors.parentBgColor
                                                : Colors.white.withOpacity(0.4),
                                            width: 2,
                                          ),
                                        ),
                                        child: selected
                                            ? const Icon(
                                                Icons.check,
                                                color: Colors.white,
                                                size: 16,
                                              )
                                            : null,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    20.height,

                    SizedBox(
                      width: double.infinity,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppColors.parentBgColor,
                              AppColors.parentBgColor.withOpacity(0.8),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.parentBgColor.withOpacity(0.4),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 16),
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
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.check_circle_rounded,
                                color: Colors.white,
                                size: 20,
                              ),
                              8.width,
                              Text(
                                'Apply Filter',
                                style: AppTextStyle.mediumNormalText.copyWith(
                                  color: AppColors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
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
        // Master checkbox - always visible when pending items exist
        GetBuilder<RegulationController>(
          id: RegulationController.uiUpdate,
          builder: (_) {
            final pendingExists = controller.allcompensatoryOffRequests.any((r) => (r.status ?? '').toLowerCase() == 'pending');
            if (!pendingExists) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 8),
              child: Row(
                children: [
                  Checkbox(
                    value: controller.masterCheckedForCurrentTab,
                    onChanged: (v) => controller.toggleMasterCheckboxForCurrentTab(v ?? false),
                  ),
                  const Text('Select all pending', style: TextStyle(color: Colors.white)),
                ],
              ),
            );
          },
        ),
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
                 final isCancelExpanded = controller.isCancelReasonExpanded(index);
                // Show checkbox if pending AND selection mode is active
                final bool showCheckbox = isPending && controller.shouldShowCheckboxesForCurrentTab;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 15.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (showCheckbox)
                        Padding(
                          padding: const EdgeInsets.only(right: 8.0, top: 8.0),
                          child: GetBuilder<RegulationController>(
                            id: RegulationController.uiUpdate,
                            builder: (_) => Checkbox(
                              value: controller.isCardSelected(request.id ?? ''),
                              onChanged: (v) {
                                final id = request.id;
                                if (id != null) {
                                  controller.toggleCardSelection(id, v ?? false);
                                }
                              },
                            ),
                          ),
                        ),
                      Expanded(
                        child: RegulationWidget(
                          isExpanded: isExpanded,
                          onToggle: () => controller.toggleCardExpansion(index),
                          index: index,
                          status: request.status,
                          cancelReason: request.cancelReason ?? "",
                          isCancelReasonExpanded: isCancelExpanded,
                          onCancelReasonToggle: () => controller.toggleCancelReasonExpansion(index),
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
        // Approve bar
        GetBuilder<RegulationController>(
          id: RegulationController.uiUpdate,
          builder: (_) => controller.hasAnySelectionInCurrentTab
              ? Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  color: AppColors.cardBackgroundColor,
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle, color: Colors.green),
                      const SizedBox(width: 8),
                      const Expanded(child: Text('Approve selected requests?', style: TextStyle(color: Colors.white))),
                      TextButton(
                        onPressed: () async {
                          final confirmed = await showDialog<bool>(
                            context: context,
                            builder: (_) => AlertDialog(
                              title: const Text('Confirm Approve'),
                              content: const Text('Are you sure you want to approve the selected requests?'),
                              actions: [
                                TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Close')),
                                TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Approve')),
                              ],
                            ),
                          );
                          if (confirmed == true) {
                            await controller.bulkApproveSelected();
                          }
                        },
                        child: const Text('Approve'),
                      )
                    ],
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    ),
  );
}

  // Leave Requests Tab Content
  Widget _buildLeaveRequestsTab(RegulationController controller,
      BottomNavBarController bottomNavController ) {
    final LeaveRequestController leaveCtrl = Get.find<LeaveRequestController>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
                          15.height,
        // Master checkbox - always visible when pending items exist
        GetBuilder<LeaveRequestController>(
          id: LeaveRequestController.leaveRequestWidgetKey,
          builder: (_) {
            final pendingExists = leaveCtrl.allLeaveRequests.any((r) => (r.status ?? '').toLowerCase() == 'pending');
            if (!pendingExists) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 8),
              child: Row(
                children: [
                  Checkbox(
                    value: leaveCtrl.masterChecked,
                    onChanged: (v) => leaveCtrl.toggleMasterCheckbox(v ?? false),
                  ),
                  const Text('Select all pending', style: TextStyle(color: Colors.white)),
                ],
              ),
            );
          },
        ),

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
                                        request.status?.toLowerCase() ?? "";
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

                                    final bool isPending = (request.status ?? '').toLowerCase() == 'pending';
                                    // Show checkbox if pending AND selection mode is active
                                    final bool showCheckbox = isPending && leaveCtrl.shouldShowCheckboxes;
                                    return Padding(
                                      padding:
                                          const EdgeInsets.only(bottom: 16),
                                      child: Row(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          if (showCheckbox)
                                            Padding(
                                              padding: const EdgeInsets.only(right: 8.0, top: 8.0),
                                              child: GetBuilder<LeaveRequestController>(
                                                id: LeaveRequestController.leaveRequestWidgetKey,
                                                builder: (_) => Checkbox(
                                                  value: controller.isCardSelected(request.id ?? ''),
                                                  onChanged: (v) {
                                                    final id = request.id;
                                                    if (id != null) {
                                                      controller.toggleCardSelection(id, v ?? false);
                                                    }
                                                  },
                                                ),
                                              ),
                                            ),
                                          Expanded(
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
                                        leaveType: _formatLeaveType(request.leaveType),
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
                                                final DateTime safeDate =
                                                    request.leaveFrom ??
                                                    request.leaveTill ??
                                                    DateTime.now();
                                                EnhancedCancelReasonSheet
                                                    .showCancelSheet(
                                                  leaveType:
                                                      _formatLeaveType(request.leaveType),
                                                  leaveDate: safeDate,
                                                  leaveFrom:
                                                      request.leaveFrom ?? safeDate,
                                                  leaveTill:
                                                      request.leaveTill ?? safeDate,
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
                                        approvedBy:
                                            '${request.approvedBy?.firstName ?? ""} ${request.approvedBy?.lastName ?? ""}',
                                      ),
                                          ),
                                        ],
                                      ),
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
        GetBuilder<LeaveRequestController>(
          id: LeaveRequestController.leaveRequestWidgetKey,
          builder: (_) => leaveCtrl.hasAnySelection
              ? Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  color: AppColors.cardBackgroundColor,
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle, color: Colors.green),
                      const SizedBox(width: 8),
                      const Expanded(child: Text('Approve selected requests?', style: TextStyle(color: Colors.white))),
                      TextButton(
                        onPressed: () async {
                          final confirmed = await showDialog<bool>(
                            context: context,
                            builder: (_) => AlertDialog(
                              title: const Text('Confirm Approve'),
                              content: const Text('Are you sure you want to approve the selected requests?'),
                              actions: [
                                TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Close')),
                                TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Approve')),
                              ],
                            ),
                          );
                          if (confirmed == true) {
                            await leaveCtrl.bulkApproveSelected();
                          }
                        },
                        child: const Text('Approve'),
                      )
                    ],
                  ),
                )
              : const SizedBox.shrink(),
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
