import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import '../../../utils/date_conversion.dart';
import '../../../utils/extension/sized_box_extension.dart';
import '../../../utils/pagination/pagination_widget.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/data_not_found/data_not_found_button_widget.dart';
import '../../../utils/widgets/hc_normal_appbar_widget.dart';
import '../../../features/bottom_nav_bar/bottom_nav_bar_controller.dart';
import '../../leave/widget/enhanced_cancel_reason_sheet.dart';
import '../../leave_request/controller/leave_request_controller.dart';
import '../../leave_request/widget/comment_bottom_sheet_widget.dart';
import '../../leave_request/widget/leave_request_container_widget.dart';
import '../controller/regularization_controller.dart';
import '../controller/draggable_fab_controller.dart';
import '../widget/regulation_widget.dart';
import '../widget/draggable_filter_fab.dart';
import '../model/regulation_request_response_model.dart';
import '../widget/cancel_regularization_bottom_sheet.dart';
import '../widget/break_adjustment_card_widget.dart';
import 'leave_workflow_screen.dart';
import 'hybrid_workflow_screen.dart';
import '../../notice_board/widget/search_widget.dart';


class RegularizationRequestScreen extends StatefulWidget {
  const RegularizationRequestScreen({super.key});

  @override
  State<RegularizationRequestScreen> createState() => _RegulationRequestScreenState();
}

class _RegulationRequestScreenState extends State<RegularizationRequestScreen> with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late TabController _tabController;
  int _lastTabIndex = -1;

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


  Widget _buildMasterCheckbox({
    required bool value,
    required ValueChanged<bool?> onChanged,
    required String label,
  }) {
    return GestureDetector(
      onTap: () {
        onChanged(!value);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: value
                ? [
                    AppColors.parentBgColor.withValues(alpha: 0.2),
                    AppColors.parentBgColor.withValues(alpha: 0.1),
                  ]
                : [
                    Colors.white.withValues(alpha: 0.05),
                    Colors.white.withValues(alpha: 0.02),
                  ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: value 
                ? AppColors.parentBgColor
                : Colors.white.withValues(alpha: 0.2),
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: value ? AppColors.parentBgColor : Colors.transparent,
                border: Border.all(
                  color: value ? AppColors.parentBgColor : Colors.grey.shade600,
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(6),
              ),
              child: value
                  ? const Icon(
                      Icons.check_rounded,
                      size: 16,
                      color: Colors.white,
                    )
                  : null,
            ),
            12.width,
            Text(
              label,
              style: AppTextStyle.mediumNormalText.copyWith(
                color: Colors.white,
                fontSize: 14,
                fontWeight: value ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }


  Widget _buildApproveButton({
    required VoidCallback onPressed,
    required int selectedCount,
  }) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.green.shade600,
            Colors.green.shade700,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.green.withValues(alpha:0.3),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Container(
                //   padding: const EdgeInsets.all(4),
                //   decoration: BoxDecoration(
                //     color: Colors.white.withOpacity(0.2),
                //     shape: BoxShape.circle,
                //   ),
                //   child: Text(
                //     '$selectedCount',
                //     style: AppTextStyle.mediumNormalText.copyWith(
                //       color: Colors.white,
                //       fontSize: 12,
                //       fontWeight: FontWeight.bold,
                //     ),
                //   ),
                // ),
                // 10.width,
                const Icon(
                  Icons.check_circle_rounded,
                  color: Colors.white,
                  size: 20,
                ),
                6.width,
                Text(
                  'Approve',
                  style: AppTextStyle.mediumNormalText.copyWith(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

   Future<bool?> _showRegularizationActionDialog({
    required BuildContext context,
    required RegularizationRequest request,
    required bool isApprove,
    required Function(String reason) onConfirm,
  }) async {
    final TextEditingController reasonController = TextEditingController();
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();

    const Duration istOffset = Duration(hours: 5, minutes: 30);

    String formatTime(DateTime? utc) {
      if (utc == null) return "00:00";
      return DateFormat('hh:mm a')
          .format((utc.isUtc ? utc : utc.toUtc()).add(istOffset));
    }

    String formatAttendance(dynamic att) {
      if (att == null || att.toString().trim().isEmpty || att.toString() == 'null') return "00:00";
      try {
        String s = att.toString();
        if (s.contains('T') || (s.contains('-') && s.length > 10)) {
          final dt = DateTime.parse(s);
          return DateFormat('hh:mm a').format(dt.isUtc ? dt.toLocal() : dt);
        }
        return s;
      } catch (e) {
        return "00:00";
      }
    }

    final reqIn = formatTime(request.inTime);
    final reqOut = formatTime(request.outTime);
    final prevIn = formatAttendance(request.attendance?.attendanceInTime);
    final prevOut = formatAttendance(request.attendance?.attendanceOutTime);

    return await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        String? errorMessage;
        return StatefulBuilder(
          builder: (context, setState) => Dialog(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            backgroundColor: AppColors.cardBackgroundColor,
            child: SingleChildScrollView(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: const Color(0xFF2C2C3E),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20.0),
                            child: Text(
                              isApprove ? 'Confirm Approve' : 'Confirm Reject',
                              style: AppTextStyle.largeHeader.copyWith(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                      
                        ],
                      ),
                      20.height,
                      Text(
                        'Are you sure you want to ${isApprove ? 'approve' : 'reject'} this regularization request?',
                        textAlign: TextAlign.center,
                        style: AppTextStyle.mediumNormalText.copyWith(
                          color: Colors.white.withValues(alpha:0.7),
                          fontSize: 14,
                        ),
                      ),
                      24.height,
                      Column(
                        children: [
                          Container(
                            width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: Colors.white.withValues(alpha:0.7),
                                width: 1,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  "Previous Time :",
                                  style: AppTextStyle.mediumNormalText.copyWith(
                                    color: Colors.white.withValues(alpha:0.7),
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                16.height,
                                Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                                  children: [
                                    Column(
                                      children: [
                                        Text(
                                          "Previous In",
                                      style: AppTextStyle.mediumNormalText.copyWith(
                                        color: Colors.white.withValues(alpha:0.4),
                                            fontSize: 14,
                                          ),
                                        ),
                                        6.height,
                                        Text(
                                          prevIn,
                                      style: AppTextStyle.mediumNormalText.copyWith(
                                            color: Colors.white,
                                            fontSize: 13,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Column(
                                      children: [
                                        Text(
                                          "Previous Out",
                                      style: AppTextStyle.mediumNormalText.copyWith(
                                        color: Colors.white.withValues(alpha:0.4),
                                            fontSize: 14,
                                          ),
                                        ),
                                        6.height,
                                        Text(
                                          prevOut,
                                      style: AppTextStyle.mediumNormalText.copyWith(
                                            color: Colors.white,
                                            fontSize: 13,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          12.height,
                          Container(
                            width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: Colors.white.withValues(alpha:0.1),
                                width: 1,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  "Regularization Time :",
                                  style: AppTextStyle.mediumNormalText.copyWith(
                                    color: Colors.white.withValues(alpha:0.7),
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                16.height,
                                Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                                  children: [
                                    Column(
                                      children: [
                                        Text(
                                          "In Time",
                                      style: AppTextStyle.mediumNormalText.copyWith(
                                        color: Colors.white.withValues(alpha:0.4),
                                            fontSize: 14,
                                          ),
                                        ),
                                        6.height,
                                        Text(
                                          reqIn,
                                      style: AppTextStyle.mediumNormalText.copyWith(
                                            color: Colors.white,
                                            fontSize: 13,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Column(
                                      children: [
                                        Text(
                                          "Out Time",
                                      style: AppTextStyle.mediumNormalText.copyWith(
                                        color: Colors.white.withValues(alpha:0.4),
                                            fontSize: 10,
                                          ),
                                        ),
                                        6.height,
                                        Text(
                                          reqOut,
                                      style: AppTextStyle.mediumNormalText.copyWith(
                                            color: Colors.white,
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      if (!isApprove) ...[
                        20.height,
                        Align(
                          alignment: Alignment.centerLeft,
                          child: RichText(
                            text: TextSpan(
                              text: 'Reason for Rejection ',
                              style: AppTextStyle.mediumNormalText.copyWith(
                                color: Colors.white.withValues(alpha:0.7),
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                              ),
                             children: const [
                                TextSpan(
                                  text: '*',
                                  style: TextStyle(color: Colors.red),
                                ),
                              ],
                            ),
                          ),
                        ),
                        8.height,
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha:0.05),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: errorMessage != null
                                  ? Colors.red
                                  : Colors.white.withValues(alpha:0.1),
                            ),
                          ),
                          child: TextFormField(
                            controller: reasonController,
                        style: const TextStyle(color: Colors.white, fontSize: 13),
                            maxLines: 4,
                            decoration: InputDecoration(
                              hintText: "Enter reason for rejection...",
                              hintStyle: TextStyle(
                                color: Colors.white.withValues(alpha:0.3),
                                fontSize: 13,
                              ),
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.all(16),
                              errorStyle: const TextStyle(height: 0),
                            ),
                            onChanged: (value) {
                              if (errorMessage != null) {
                                setState(() {
                                  errorMessage = null;
                                });
                              }
                            },
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return '';
                              }
                              return null;
                            },
                          ),
                        ),
                        if (errorMessage != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 8.0, left: 4.0),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                errorMessage!,
                                style: AppTextStyle.mediumNormalText.copyWith(
                                  color: Colors.red,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ),
                      ],
                      24.height,
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => Navigator.pop(context, false),
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(
                                    color: Colors.white.withValues(alpha:0.3),
                                    width: 1.5),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12)),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 12),
                              ),
                              child: Text(
                                'Cancel',
                                style: AppTextStyle.mediumNormalText.copyWith(
                                  color: Colors.white.withValues(alpha:0.9),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                          12.width,
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () {
                                if (!isApprove) {
                                  if (formKey.currentState?.validate() ??
                                      false) {
                                    onConfirm(reasonController.text.trim());
                                    Navigator.pop(context, true);
                                  } else {
                                    setState(() {
                                      errorMessage = "Please enter a reason";
                                    });
                                  }
                                } else {
                                  onConfirm("");
                                  Navigator.pop(context, true);
                                }
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    isApprove ? Colors.green : Colors.red,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12)),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 12),
                              ),
                              child: Text(
                                isApprove ? 'Approve' : 'Reject',
                                style: AppTextStyle.mediumNormalText.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<bool?> _showEnhancedApproveDialog(
      BuildContext context, int count) async {
    return await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        backgroundColor: AppColors.backgroundColor,
        child: Container(
          
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.cardBackgroundColor,
            borderRadius: BorderRadius.circular(24),
        
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha:0.2),
                  shape: BoxShape.circle,
                ),
                child:const  Icon(
                  Icons.check_circle_outline_rounded,
                  color: Colors.green,
                  size: 48,
                ),
              ),
              20.height,
              Text(
                'Confirm Approve',
                style: AppTextStyle.largeHeader.copyWith(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              12.height,
              Text(
                'Are you sure you want to approve the selected requests?',
                textAlign: TextAlign.center,
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: Colors.white.withValues(alpha:0.8),
                  fontSize: 15,
                ),
              ),
              24.height,
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context, false),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(
                          color: Colors.white.withValues(alpha:0.3),
                          width: 1.5,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        'Cancel',
                        style: AppTextStyle.mediumNormalText.copyWith(
                          color: Colors.white.withValues(alpha:0.9),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  12.width,
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed:  () => Navigator.pop(context, true),
                      label: Text(
                        'Approve',
                        style: AppTextStyle.largeHeader.copyWith(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.parentBgColor,
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    
    final BottomNavBarController bottomNavController = Get.find<BottomNavBarController>();
    final bool hasBreakAdjustmentPermission = bottomNavController.hasPermissionAction('BA', 'read');
    final bool hasHybridPermission = bottomNavController.hasPermissionAction('HW', 'approve');
    final bool hasInvpPermission = bottomNavController.hasPermissionAction('INVP', 'request');
    final bool hasOutdoorPermission = bottomNavController.hasPermissionAction('ODTD', 'approve') || bottomNavController.hasPermissionAction('ODTD', 'AP');
    
    int tabLength = 3; 
    if (hasBreakAdjustmentPermission) tabLength++;
    if (hasHybridPermission) tabLength++;
    if (hasInvpPermission) tabLength++;
    if (hasOutdoorPermission) tabLength++;

    final RegularizationController controller = Get.find<RegularizationController>();
    final LeaveRequestController leaveController = Get.find<LeaveRequestController>();

    int initialIndex = 0;
    controller.selectedType = 'regularization';
    
    _tabController = TabController(length: tabLength, vsync: this, initialIndex: 0);
    _lastTabIndex = _tabController.index;

    _tabController.addListener(_handleTabChange);

    controller.clearSelectionsForCurrentTab();
    
    if (initialIndex == 0) {
      controller.getAllRegulizationRequest(page: 1, pageSize: controller.pageSize, reset: true);
    } else if (initialIndex == 1) {
      controller.getAllComOffRequest(page: 1, pageSize: controller.pageSize, reset: true);
    } else if (initialIndex == 2) {
      leaveController.getAllLeaveRequest(searchQuery: controller.searchQuery);
    } else {
      int outdoorIndex = 3;
      if (hasBreakAdjustmentPermission) outdoorIndex++;
      if (hasHybridPermission) outdoorIndex++;
      if (hasInvpPermission) outdoorIndex++;

      if (hasOutdoorPermission && initialIndex == outdoorIndex) {
        controller.setSelectedType('outdoor');
      } else {
        int currentIndex = 3;
        if (hasBreakAdjustmentPermission) {
          if (initialIndex == currentIndex) {
            controller.getAllBreakAdjustmentRequest(page: 1, pageSize: controller.pageSize, reset: true);
          }
          currentIndex++;
        }
        if (hasHybridPermission) {
          if (initialIndex == currentIndex) {
            controller.getAllHybridApprovalRequest(page: 1, pageSize: controller.pageSize, reset: true);
          }
          currentIndex++;
        }
        if (hasInvpPermission) {
          if (initialIndex == currentIndex) {
            controller.getAllInvalidAttendanceRequest(page: 1, pageSize: controller.pageSize, reset: true);
          }
          currentIndex++;
        }
      }
    }

    if (!Get.isRegistered<DraggableFabController>()) {
      Get.put(DraggableFabController());
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
  }

  void _handleTabChange() {
    final RegularizationController controller = Get.find<RegularizationController>();
    final LeaveRequestController leaveController =
        Get.find<LeaveRequestController>();
    final int currentIndex = _tabController.index;
            final BottomNavBarController navController = Get.find<BottomNavBarController>();

      final bool hasBreakAdjustmentPermission = navController.hasPermissionAction('BA', 'read');
      final bool hasHybridPermission = navController.hasPermissionAction('HW', 'approve');
      final bool hasInvpPermission = navController.hasPermissionAction('INVP', 'request');
      final bool hasOutdoorPermission = navController.hasPermissionAction('ODTD', 'approve') || navController.hasPermissionAction('ODTD', 'AP');

    // If tab index is changing, immediately clear all selections
    if (_tabController.indexIsChanging) {
      // Only clear if this is a new tab change (not the same tab)
      if (currentIndex != _lastTabIndex) {
        controller.clearAllSelectionsImmediately();
        leaveController.clearSelections();

        // Force immediate UI update
        controller.update([RegularizationController.uiUpdate]);
        controller.update();
        leaveController.update([LeaveRequestController.leaveRequestWidgetKey]);
        leaveController.update();

        _lastTabIndex = currentIndex;
      }
    } else {
      // Tab change completed - ensure clean state and load data
      final int index = _tabController.index;

      // CRITICAL: Clear ALL selections when switching tabs to prevent state persistence
      // This ensures that when coming back to a tab, the state is clean
      controller.clearAllSelectionsImmediately();
      leaveController.clearSelections();

      // Force immediate UI update to ensure state is reflected immediately, especially on mobile
      controller.update([RegularizationController.uiUpdate]);
      controller.update();
      leaveController.update([LeaveRequestController.leaveRequestWidgetKey]);
      leaveController.update();

      if (index == 0) {
        controller.setSelectedType('regularization');
      } else if (index == 1) {
        controller.setSelectedType('comp-off');
      } else if (index == 2) {
        controller.setSelectedType('leaves');
        leaveController.getAllLeaveRequest(searchQuery: controller.searchQuery);
      } else {
        int outdoorIndex = 3;
        if (hasBreakAdjustmentPermission) outdoorIndex++;
        if (hasHybridPermission) outdoorIndex++;
        if (hasInvpPermission) outdoorIndex++;

        if (hasOutdoorPermission && index == outdoorIndex) {
          controller.setSelectedType('outdoor');
        } else {
          int currentIndex = 3;
          if (hasBreakAdjustmentPermission) {
            if (index == currentIndex) {
              controller.setSelectedType('break-adjustment');
            }
            currentIndex++;
          }
          if (hasHybridPermission) {
            if (index == currentIndex) {
              controller.setSelectedType('hybrid-work');
            }
            currentIndex++;
          }
          if (hasInvpPermission) {
            if (index == currentIndex) {
              controller.setSelectedType('invalid-attendance');
            }
            currentIndex++;
          }
        }
      }

      _lastTabIndex = index;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _tabController.removeListener(_handleTabChange);
    _tabController.dispose();

    final RegularizationController controller = Get.find<RegularizationController>();
    final LeaveRequestController leaveController = Get.find<LeaveRequestController>();

    controller.clearAllSelections();
    leaveController.clearSelections();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final RegularizationController controller = Get.find<RegularizationController>();
    final BottomNavBarController bottomNavController =
        Get.find<BottomNavBarController>();
    final double screenHeight = MediaQuery.of(context).size.height;
    final double headerHeight = screenHeight * 0.17;
    final bool hasBreakAdjustmentPermission = bottomNavController.hasPermissionAction('BA', 'read');
    final bool hasHybridPermission = bottomNavController.hasPermissionAction('HW', 'approve');
    final bool hasInvpPermission = bottomNavController.hasPermissionAction('INVP', 'request');
    final bool hasOutdoorPermission = bottomNavController.hasPermissionAction('ODTD', 'approve') || bottomNavController.hasPermissionAction('ODTD', 'AP');
    
    int tabLength = 3;
    if (hasBreakAdjustmentPermission) tabLength++;
    if (hasHybridPermission) tabLength++;
    if (hasInvpPermission) tabLength++;
    if (hasOutdoorPermission) tabLength++;
    
    // if (controller.selectedType != 'regularization') {
    //   controller.resetToDefaultTab();
    // }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final LeaveRequestController leaveRequestController =
          Get.find<LeaveRequestController>();
      if (leaveRequestController.allLeaveRequests.isEmpty) {
        leaveRequestController.getAllLeaveRequest();
      }
    });

    return SafeArea(
      bottom: true,
      top: false,
      child: Scaffold(
        backgroundColor: AppColors.backgroundColor,
        body: Stack(
          children: [
            const Column(
              children: [
                // BackgroundImageWidget(
                //   mobileHeightFactor: 0.25,
                //   webHeight: 0.2,
                //   imagePath: AppImages.dashboardScreenBgImage,
                // ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(top: 0, right: 16, left: 16),
              child: DefaultTabController(
                length: tabLength,
                initialIndex: controller.selectedType == 'regularization'
                    ? 0
                    : controller.selectedType == 'comp-off'
                        ? 1
                        : controller.selectedType == 'leaves'
                            ? 2
                            : () {
                                int outdoorIndex = 3;
                                if (hasBreakAdjustmentPermission) outdoorIndex++;
                                if (hasHybridPermission) outdoorIndex++;
                                if (hasInvpPermission) outdoorIndex++;

                                if (hasOutdoorPermission && controller.selectedType == 'outdoor') return outdoorIndex;

                                int idx = 3;
                                if (hasBreakAdjustmentPermission) {
                                  if (controller.selectedType == 'break-adjustment') return idx;
                                  idx++;
                                }
                                if (hasHybridPermission) {
                                  if (controller.selectedType == 'hybrid-work') return idx;
                                  idx++;
                                }
                                if (hasInvpPermission) {
                                  if (controller.selectedType == 'invalid-attendance') return idx;
                                  idx++;
                                }
                                return 0;
                              }(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    HcNormalAppbarWidget(
                      title: 'Team Requests',
                      textColor: AppColors.white,
                    ),
                    20.height,
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: AppColors.white.withValues(alpha:0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: TabBar(
                        controller: _tabController,
                        padding: EdgeInsets.zero,
                        labelPadding: const EdgeInsets.symmetric(horizontal: 5),
                        isScrollable: true,
                        tabAlignment: TabAlignment.start,
                        indicatorSize: TabBarIndicatorSize.tab,
                        indicator: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        labelColor: AppColors.parentBgColor,
                        unselectedLabelColor: AppColors.white,
                        labelStyle: AppTextStyle.mediumHeader.copyWith(fontSize: 13, fontWeight: FontWeight.bold),
                        unselectedLabelStyle: AppTextStyle.mediumHeader.copyWith(fontSize: 13),
                        dividerColor: AppColors.transparent,
                        overlayColor: const WidgetStatePropertyAll(AppColors.transparent),
                        tabs: [
                          Tab(
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              margin: const EdgeInsets.symmetric(horizontal: 3),
                              child: const Center(child: Text("Regularization")),
                            ),
                          ),
                          Tab(
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              margin: const EdgeInsets.symmetric(horizontal: 3),
                              child: const Center(child: Text("Comp-Off")),
                            ),
                          ),
                          Tab(
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              margin: const EdgeInsets.symmetric(horizontal: 3),
                              child: const Center(child: Text("Leaves")),
                            ),
                          ),
                          if (hasBreakAdjustmentPermission)
                            Tab(
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                margin: const EdgeInsets.symmetric(horizontal: 3),
                                child: const Center(child: Text("Break-Adjustment")),
                              ),
                            ),
                          if (hasHybridPermission)
                            Tab(
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                margin: const EdgeInsets.symmetric(horizontal: 3),
                                child: const Center(child: Text("Work From Home")),
                              ),
                            ),
                          if (hasInvpPermission)
                            Tab(
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                margin: const EdgeInsets.symmetric(horizontal: 3),
                                child: const Center(child: Text("Invalid Attendance")),
                              ),
                            ),
                          if (hasOutdoorPermission)
                          Tab(
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              margin: const EdgeInsets.symmetric(horizontal: 3),
                              child: const Center(child: Text("Outdoor Duty")),
                            ),
                          ),
                        ],
                      ),
                    ),
                    10.height,
                    GetBuilder<RegularizationController>(
                      id: RegularizationController.uiUpdate,
                      builder: (c) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 0),
                          child: SearchTextField(
                            controller: c.searchController,
                            hintText: c.getSearchHintForCurrentTab(),
                            onChanged: (value) {
                              c.setSearchQuery(value);
                            },
                            onClear: () {
                              c.clearSearch();
                              c.setSearchQuery('');
                            },
                          ),
                        );
                      },
                    ),
                    10.height,
                    Expanded(
                      child: TabBarView(

                        controller: _tabController,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 0),
                            child: _buildRegularizationTab(controller, bottomNavController),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 0),
                            child: _buildCompensatoryOffTab(controller, bottomNavController),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 0),
                            child: _buildLeaveRequestsTab(controller, bottomNavController),
                          ),
                          if (hasBreakAdjustmentPermission)
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 0),
                              child: _buildBreakAdjustmentTab(
                                  controller, bottomNavController),
                            ),
                           if (hasHybridPermission)
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 0),
                              child: _buildHybridWorkTab(controller, bottomNavController),
                            ),
                          if (hasInvpPermission)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 0),
                            child: _buildInvalidAttendanceTab(controller, bottomNavController),
                          ),
                          if (hasOutdoorPermission)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 0),
                            child: _buildOutdoorTab(controller, bottomNavController),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            DraggableFilterFab(
              onTap: () => _openFilterBottomSheet(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRegularizationTab(RegularizationController controller, BottomNavBarController bottomNavController) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        15.height,
        GetBuilder<RegularizationController>(
          id: RegularizationController.uiUpdate,
          builder: (_) {
            return GetBuilder<RegularizationController>(
              id: RegularizationController.selectionUpdate,
              builder: (_) {
                final currentStatus = controller.currentSelectedStatus;

                if (currentStatus.toLowerCase() == 'all') {
                  return const SizedBox.shrink();
                }
                final pendingExists = controller.allregularizationrequests.any((r) => (r.status ?? '').toLowerCase() == 'pending');
                if (!pendingExists) {
                  return const SizedBox.shrink();
                }
                if (currentStatus.toLowerCase() != 'pending') {
                  return const SizedBox.shrink();
                }

                final hasSelections = controller.hasAnySelectionInCurrentTab;
                final selectedCount = controller.pageSize;
                final masterChecked = controller.masterCheckedForTab('regularization');

                return Padding(
                  padding: const EdgeInsets.only(left: 4, bottom: 12, right: 4),
                  child: Row(
                    children: [
                      _buildMasterCheckbox(
                        value: masterChecked,
                        onChanged: (v) {
                          controller.toggleMasterCheckboxForCurrentTab(v ?? false, forceTab: 'regularization');
                        },
                        label: 'Select all',
                      ),
                      const Spacer(),
                      if (hasSelections)
                        _buildApproveButton(
                          selectedCount: selectedCount,
                          onPressed: () async {
                            final confirmed = await _showEnhancedApproveDialog(context, selectedCount);
                            if (confirmed == true) {
                              await controller.bulkApproveSelected();
                            }
                          },
                        ),
                    ],
                  ),
                );
              },
            );
          },
        ),

        Expanded(
          child: GetBuilder<RegularizationController>(
            id: RegularizationController.uiUpdate,
            builder: (ctrl) {
              if (ctrl.isLoading && ctrl.allregularizationrequests.isEmpty) {
                return const Center(
                  child: CircularProgressIndicator(color: AppColors.parentBgColor),
                );
              }

              final allRequests = ctrl.allregularizationrequests;

              if (!ctrl.isLoading && allRequests.isEmpty) {
                return const Center(
                  child: DataNotFoundButtonWidget(
                    title: "No requests available",
                    des: "",
                    buttonActive: false,
                  ),
                );
              }

              final totalRecords = ctrl.totalRequests;

              return RefreshIndicator(
                color: AppColors.parentBgColor,
                backgroundColor: AppColors.cardBackgroundColor,
                onRefresh: () async {
                  await ctrl.getAllRegulizationRequest(
                    page: 1,
                    pageSize: ctrl.pageSize,
                    reset: true,
                  );
                },
                child: GetBuilder<RegularizationController>(
                  id: RegularizationController.selectionUpdate,
                  builder: (selectionCtrl) {
                    final rebuildKey = selectionCtrl.selectionRebuildKey;
                    final selectedCount = selectionCtrl.selectionCountForCurrentTab;
                    final selectionKey = ValueKey('reg_selection_${selectedCount}_rebuild_${rebuildKey}_search_${ctrl.searchQuery}');

                    return PaginationWidget(
                      key: selectionKey,
                      totalRecords: totalRecords,
                      itemCount: allRequests.length,
                      fetchData: ctrl.fetchRegularizationRequests,
                      shimmer: ctrl.isPaginationLoading
                          ? const Padding(
                              padding: EdgeInsets.all(16.0),
                              child: Center(
                              child: CircularProgressIndicator(color: AppColors.parentBgColor),
                              ),
                            )
                          : const SizedBox.shrink(),
                      noResultFound: const DataNotFoundButtonWidget(des: ""),
                      itemBuilder: (context, index) {
                        final request = allRequests[index];
                        final date = request.date != null
                        ? DateTimeConversion.formatBackendDateWithIST(request.date.toString())
                            : "-";

                        DateTime? inUtc = request.inTime;
                        DateTime? outUtc = request.outTime;
                    const Duration istOffset = Duration(hours: 5, minutes: 30);

                        final inTime = inUtc != null
                        ? DateFormat('hh:mm a').format((inUtc.isUtc ? inUtc : inUtc.toUtc()).add(istOffset))
                            : "-";

                        final outTime = outUtc != null
                        ? DateFormat('hh:mm a').format((outUtc.isUtc ? outUtc : outUtc.toUtc()).add(istOffset))
                            : "-";

                    final bool showInAndOutTime = (inUtc != null || outUtc != null);

                    final isApproved = request.status?.toLowerCase() == "approved";
                    final isPending = request.status?.toLowerCase() == "pending";

                    final canApprove = bottomNavController.hasPermissionAction('RR', 'Approve');
                    final canReject = bottomNavController.hasPermissionAction('RR', 'Reject');
                        final isExpanded = ctrl.isCardExpanded(index);
                        final totalHours = _getTotalHours(request);
                        final shiftTotalTime = _getShiftTotalTime(request);

                    final isCancelExpanded = ctrl.isCancelReasonExpanded(index);
                        final currentStatus = ctrl.currentSelectedStatus;
                    final bool eligible = isPending && ctrl.selectedType == 'regularization'
                                ? ctrl.canSelectRegularization(request)
                                : isPending;

                        return GetBuilder<RegularizationController>(
                          id: RegularizationController.selectionUpdate,
                          builder: (_) {
                        final currentController = Get.find<RegularizationController>();
                            final requestId = request.id ?? '';
                        final currentIsSelected = currentController.isCardSelected(requestId, forceTab: 'regularization');

                            final bool showCheckbox = eligible &&
                            currentController.shouldShowCheckboxesForTab('regularization') &&
                                currentStatus.toLowerCase() == 'pending';

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 15.0),
                              child: RegulationWidget(
                            key: ValueKey('reg_${requestId}_sel_$currentIsSelected'),
                                isExpanded: isExpanded,
                                onToggle: () => ctrl.toggleCardExpansion(index),
                                index: index,
                            employeeName: request.user?.name ?? "Unknown Employee",
                                status: request.status,
                                cancelReason: request.cancelReason ?? "",
                                isCancelReasonExpanded: isCancelExpanded,
                            onCancelReasonToggle: () => ctrl.toggleCancelReasonExpansion(index),
                                date: date,
                                inTime: inTime,
                                outTime: outTime,
                                showInAndOutTime: showInAndOutTime,
                                totalHours: totalHours,
                                shiftTotalTime: shiftTotalTime,
                                reason: request.reason ?? "No reason provided",
                                isApproved: isApproved,
                                onApprove: (isPending && canApprove)
                                    ? () async {
                                        await _showRegularizationActionDialog(
                                          context: context,
                                          request: request,
                                          isApprove: true,
                                          onConfirm: (reason) async {
                                            await ctrl
                                                .updateRegulizationRequest(
                                              request.id,
                                              "approved",
                                              reason: reason,
                                            );
                                          },
                                        );
                                      }
                                    : null,
                                onReject: (isPending && canReject)
                                    ? () async {
                                        await _showRegularizationActionDialog(
                                          context: context,
                                          request: request,
                                          isApprove: false,
                                          onConfirm: (reason) async {
                                            await ctrl
                                                .updateRegulizationRequest(
                                              request.id,
                                              "rejected",
                                              reason: reason,
                                            );
                                          },
                                        );
                                      }
                                    : null,
                                onCancel: (isApproved)
                                    ? () {
                                        CancelRegularizationBottomSheet
                                            .showCancelSheet(
                                          regularizationId: request.id ?? '',
                                          employeeName: request.user?.name ??
                                              "Unknown Employee",
                                          date: date,
                                          inTime: inTime,
                                          outTime: outTime,
                                          clientId: GetStorage()
                                                  .read(LocalStorageKeyStrings
                                                      .clientId)
                                                  ?.toString() ??
                                              '',
                                          onFetchApprover: (id) async {
                                            return await ctrl
                                                .fetchApproverName(id);
                                          },
                                          addCallBack: (cancelReason) async {
                                            if (cancelReason.isNotEmpty &&
                                                request.id != null) {
                                              await ctrl
                                                  .updateRegulizationRequest(
                                                request.id,
                                                "cancelled",
                                                reason: cancelReason,
                                              );
                                            }
                                          },
                                        );
                                      }
                                    : null,
                                showSelection: showCheckbox,
                                isSelected: currentIsSelected,
                                onSelectionChanged: (v) {
                                  final id = request.id;
                                  if (id != null) {
                                    currentController.toggleCardSelection(
                                        id, v ?? false);
                                  }
                                },
                              ),
                            );
                          },
                        );
                      },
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

  Widget _buildCompensatoryOffTab(RegularizationController controller, BottomNavBarController bottomNavController) {
    return Padding(
      padding: const EdgeInsets.only(top: 15),
      child: Column(
        children: [
          GetBuilder<RegularizationController>(
            id: RegularizationController.uiUpdate,
            builder: (_) {
              return GetBuilder<RegularizationController>(
                id: RegularizationController.selectionUpdate,
                builder: (_) {
                  final currentStatus = controller.currentSelectedStatus;
                  if (currentStatus.toLowerCase() == 'all') return const SizedBox.shrink();
                  final pendingExists = controller.allcompensatoryOffRequests.any((r) => (r.status ?? '').toLowerCase() == 'pending');
                  if (!pendingExists) return const SizedBox.shrink();
                  if (currentStatus.toLowerCase() != 'pending') return const SizedBox.shrink();

                  final hasSelections = controller.hasAnySelectionInCurrentTab;
                  final selectedCount = controller.pageSize;
                  final masterChecked = controller.masterCheckedForTab('comp-off');

                  return Padding(
                    padding: const EdgeInsets.only(left: 4, bottom: 12, right: 4),
                    child: Row(
                      children: [
                        _buildMasterCheckbox(
                          value: masterChecked,
                          onChanged: (v) {
                            controller.toggleMasterCheckboxForCurrentTab(v ?? false, forceTab: 'comp-off');
                          },
                          label: 'Select all',
                        ),
                        const Spacer(),
                        // if (hasSelections)
                        //   _buildApproveButton(
                        //     selectedCount: selectedCount,
                        //     onPressed: () async {
                        //       final confirmed = await _showEnhancedApproveDialog(context, selectedCount);
                        //       if (confirmed == true) {
                        //         await controller.bulkApproveSelected();
                        //       }
                        //     },
                        //   ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
          Expanded(
            child: GetBuilder<RegularizationController>(
              id: RegularizationController.uiUpdate,
              builder: (ctrl) {
                if (ctrl.isLoading && ctrl.allcompensatoryOffRequests.isEmpty) {
                  return const Center(
                    child: CircularProgressIndicator(color: AppColors.parentBgColor),
                  );
                }

                final allRequests = ctrl.allcompensatoryOffRequests;

                if (!ctrl.isLoading && allRequests.isEmpty) {
                  return const Center(
                    child: DataNotFoundButtonWidget(
                      title: "No compensatory off requests available",
                      des: "",
                      buttonActive: false,
                    ),
                  );
                }

                final totalRecords = ctrl.totalRequests;
                return RefreshIndicator(
                  color: AppColors.parentBgColor,
                  backgroundColor: AppColors.cardBackgroundColor,
                  onRefresh: () async {
                    await ctrl.getAllComOffRequest(
                      page: 1,
                      pageSize: ctrl.pageSize,
                      reset: true,
                    );
                  },
                  child: GetBuilder<RegularizationController>(
                    id: RegularizationController.selectionUpdate,
                    builder: (selectionCtrl) {
                      final rebuildKey = selectionCtrl.selectionRebuildKey;
                      final selectedCount = selectionCtrl.selectionCountForCurrentTab;
                      final selectionKey = ValueKey('comoff_selection_${selectedCount}_rebuild_${rebuildKey}_search_${ctrl.searchQuery}');

                      return PaginationWidget(
                        key: selectionKey,
                        totalRecords: totalRecords,
                        itemCount: allRequests.length,
                        fetchData: (page, limit) async {
                          await ctrl.fetchComOffRequests(page, limit);
                        },
                        shimmer: ctrl.isPaginationLoading
                            ? const Padding(
                                padding: EdgeInsets.all(16.0),
                                child: Center(
                                child: CircularProgressIndicator(color: AppColors.parentBgColor),
                                ),
                              )
                            : const SizedBox.shrink(),
                        noResultFound: const DataNotFoundButtonWidget(
                          des: "",
                          buttonActive: false,
                        ),
                        itemBuilder: (context, index) {
                          final request = allRequests[index];
                          final date = request.date != null
                          ? DateTimeConversion.formatBackendDateWithIST(request.date.toString())
                              : "-";

                      final isApproved = request.status?.toLowerCase() == "approved";
                      final isPending = request.status?.toLowerCase() == "pending";

                      final canApprove = bottomNavController.hasPermissionAction('RR', 'Approve');
                      final canReject = bottomNavController.hasPermissionAction('RR', 'Reject');
                          final isExpanded = ctrl.isCardExpanded(index);
                      final isCancelExpanded = ctrl.isCancelReasonExpanded(index);
                          final currentStatus = ctrl.currentSelectedStatus;

                          return GetBuilder<RegularizationController>(
                            id: RegularizationController.selectionUpdate,
                            builder: (_) {
                          final currentController = Get.find<RegularizationController>();
                              final requestId = request.id ?? '';
                          final currentIsSelected = currentController.isCardSelected(requestId, forceTab: 'comp-off');

                              final bool showCheckbox = isPending &&
                              currentController.shouldShowCheckboxesForTab('comp-off') &&
                                  currentStatus.toLowerCase() == 'pending';

                              return Padding(
                                padding: const EdgeInsets.only(bottom: 15.0),
                                child: RegulationWidget(
                              key: ValueKey('comoff_${requestId}_sel_$currentIsSelected'),
                                  isExpanded: isExpanded,
                              onToggle: () => ctrl.toggleCardExpansion(index),
                                  index: index,
                                  status: request.status,
                                  cancelReason: request.cancelReason ?? "",
                                  isCancelReasonExpanded: isCancelExpanded,
                              onCancelReasonToggle: () => ctrl.toggleCancelReasonExpansion(index),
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
                                          await ctrl.updateComOffRequest(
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
                                          if (value.isNotEmpty) {
                                                await ctrl.updateComOffRequest(
                                                  request.id,
                                                  "rejected",
                                                  reason: value,
                                                );
                                              }
                                            },
                                          );
                                        }
                                      : null,
                                  showSelection: showCheckbox,
                                  isSelected: currentIsSelected,
                                  onSelectionChanged: (v) {
                                    final id = request.id;
                                    if (id != null) {
                                  currentController.toggleCardSelection(id, v ?? false);
                                    }
                                  },
                                ),
                              );
                            },
                          );
                        },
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

  Widget _buildLeaveRequestsTab(RegularizationController controller, BottomNavBarController bottomNavController) {
    final LeaveRequestController leaveCtrl = Get.find<LeaveRequestController>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        15.height,
        GetBuilder<LeaveRequestController>(
          id: LeaveRequestController.leaveRequestWidgetKey,
          builder: (_) {
            final currentStatus = leaveCtrl.selectedStatus;
            if (currentStatus.toLowerCase() == 'all') return const SizedBox.shrink();
            final pendingExists = leaveCtrl.allLeaveRequests.any((r) => (r.status?.name ?? '').toLowerCase() == 'pending');
            if (!pendingExists) return const SizedBox.shrink();
            if (currentStatus.toLowerCase() != 'pending') return const SizedBox.shrink();

            final hasSelections = leaveCtrl.hasAnySelection;
            final selectedCount = leaveCtrl.totalPages;

            return Padding(
              padding: const EdgeInsets.only(left: 2, bottom: 12, right: 4),
              child: Row(
                children: [
                  _buildMasterCheckbox(
                    value: leaveCtrl.masterChecked,
                    onChanged: (v) => leaveCtrl.toggleMasterCheckbox(v ?? false),
                    label: 'Select all',
                  ),
                  const Spacer(),
                  if (hasSelections)
                    _buildApproveButton(
                      selectedCount: selectedCount,
                      onPressed: () async {
                        final confirmed = await _showEnhancedApproveDialog(context, selectedCount);
                        if (confirmed == true) {
                          await leaveCtrl.bulkApproveSelected();
                        }
                      },
                    ),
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
                  child: CircularProgressIndicator(color: AppColors.parentBgColor),
                );
              }

              if (!controller.isLoading && controller.allLeaveRequests.isEmpty) {
                return const Center(
                  child: DataNotFoundButtonWidget(
                    title: "No leave requests available",
                    des: "",
                    buttonActive: false,
                  ),
                );
              }

              return RefreshIndicator(
                color: AppColors.parentBgColor,
                backgroundColor: AppColors.cardBackgroundColor,
                onRefresh: () async {
                  leaveCtrl.clearSelections();
                  await controller.getAllLeaveRequest();
                },
                child: PaginationWidget(
                  key: ValueKey('leave_status_${controller.selectedStatus}_count_${controller.allLeaveRequests.length}'),
                  totalRecords: controller.totalLeaveRequests,
                  itemCount: controller.allLeaveRequests.length,
                  pageSize: controller.pageSize,
                  fetchData: (page, limit) async {
                    await controller.fetchLeaveRequestsForPagination(page, limit);
                  },
                  itemBuilder: (context, index) {
                    if (index >= controller.allLeaveRequests.length) {
                      return const SizedBox.shrink();
                    }

                    final request = controller.allLeaveRequests[index];

                    final fromDate = request.leaveFrom != null
                        ? DateTimeConversion.formatDateString(request.leaveFrom.toString())
                        : "-";
                    final toDate = request.leaveTill != null
                        ? DateTimeConversion.formatDateString(request.leaveTill.toString())
                        : "-";

                    final String statusName = request.status?.name.toLowerCase() ?? "";
                    final bool isApproved = statusName == "approved";
                    final bool showApprovalButtons = statusName == "pending" &&
                        controller.shouldShowAnyActionButtons(request);
                    final bool showCancelButton = controller.shouldShowManagerCancelButton(request);
                    final bool showCancelIcon = controller.shouldShowCancelIcon(request);

                    final bool canApprove = bottomNavController.hasPermissionAction('LRT', 'read') ||
                        bottomNavController.hasPermissionAction('LRT', 'approve');
                    final bool canReject = bottomNavController.hasPermissionAction('LRT', 'read') ||
                        bottomNavController.hasPermissionAction('LRT', 'reject');
                    final isReasonExpanded = controller.isSectionExpanded(index, 'reason');
                    final isCancelExpanded = controller.isSectionExpanded(index, 'cancel');
                    final isLeaveTypeExpanded = controller.isSectionExpanded(index, 'leaveType');

                    final String statusLower = (request.status?.name ?? '').toLowerCase();
                    final bool isPending = statusLower == 'pending';
                    final bool hasCancelReason = (request.cancelReason != null && request.cancelReason!.isNotEmpty);
                    final currentStatus = controller.selectedStatus;
                    final bool showCheckbox = isPending &&
                        !hasCancelReason &&
                        controller.shouldShowCheckboxes &&
                        currentStatus.toLowerCase() == 'pending';

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: LeaveRequestContainerWidget(
                        isReasonExpanded: isReasonExpanded,
                        isCancelExpanded: isCancelExpanded,
                        isLeaveTypeExpanded: isLeaveTypeExpanded,
                        onToggleReason: () => controller.toggleCardSection(index, 'reason'),
                        onToggleCancel: () => controller.toggleCardSection(index, 'cancel'),
                        onToggleLeaveType: () => controller.toggleCardSection(index, 'leaveType'),
                        index: index,
                        firstname: request.user?.firstName ?? "Unknown User",
                        lastname: request.user?.lastName ?? "Unknown User",
                        leaveType: _formatLeaveType(request.leaveTypeDetails.name, 
                            requesterRole: (request.user?.userMapping != null && request.user!.userMapping.isNotEmpty) 
                                ? request.user!.userMapping.first.role.name 
                                : null),
                        status: request.status?.name.toLowerCase() ?? "",
                        fromDate: fromDate,
                        toDate: toDate,
                        reason: request.leaveReason ?? "No reason provided",
                        isApproved: isApproved,
                        onApprove: null,
                        onReject: null,
                        showApprovalButtons: false,
                        showWorkflowIndicator: true,
                        onTap: () {
                          if (request.id != null) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => LeaveWorkflowScreen(
                                  triggerId: request.id!,
                                  title: 'Leave Approval Workflow',
                                  leaveRequest: request,
                                ),
                              ),
                            );
                          }
                        },
                        noOfDays: _formatNoOfDays(request.noOfDays),
                        leaveRequest: request,
                        showCancelButton: showCancelButton,
                        showCancelIcon: showCancelIcon,
                        onCancel: showCancelButton
                            ? () {
                                final DateTime safeDate = request.leaveFrom ?? request.leaveTill ?? DateTime.now();
                                EnhancedCancelReasonSheet.showCancelSheet(
                                  leaveType: _formatLeaveType(request.leaveTypeDetails.name, 
                                    requesterRole: (request.user?.userMapping != null && request.user!.userMapping.isNotEmpty) 
                                        ? request.user!.userMapping.first.role.name 
                                        : null),
                                  leaveDate: safeDate,
                                  leaveFrom: request.leaveFrom ?? safeDate,
                                  leaveTill: request.leaveTill ?? safeDate,
                                  addCallBack: (reason) async {
                                    if (reason.isNotEmpty && request.id != null) {
                                      controller.approveLeave(request.id, "cancelled", reason: reason);
                                    }
                                  },
                                );
                              }
                            : null,
                        onCancelIconPressed: showCancelIcon
                            ? () {
                                controller.approveLeave(request.id, "cancelled");
                              }
                            : null,
                        // approvedBy: '${request.approvedBy?.firstName ?? ""} ${request.approvedBy?.lastName ?? ""}',
                        showSelection: showCheckbox,
                        isSelected: controller.isCardSelected(request.id ?? ''),
                        onSelectionChanged: (v) {
                          final id = request.id;
                          if (id != null) {
                            controller.toggleCardSelection(id, v ?? false);
                          }
                        },
                        showViewButton: (request.leaveAttachmentMapping != null &&
                                request.leaveAttachmentMapping!.isNotEmpty &&
                request.leaveAttachmentMapping!.first.leaveAttachment.isNotEmpty &&
                                (canApprove || canReject)),
onViewAttachment: (request.leaveAttachmentMapping != null &&
                                request.leaveAttachmentMapping!.isNotEmpty &&
                request.leaveAttachmentMapping!.first.leaveAttachment.isNotEmpty)
                            ? () {
                                controller.viewLeaveAttachment(
                                  request.leaveAttachmentMapping,
                                  context,
                                );
                              }
                            : null,
                      ),
                    );
                  },
                  noResultFound: const DataNotFoundButtonWidget(
                    buttonActive: false,
                  ),
                  shimmer: const Center(
                    child: CircularProgressIndicator(
                        color: AppColors.parentBgColor),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  void _openFilterBottomSheet(BuildContext context) {
    final RegularizationController regCtrl = Get.find<RegularizationController>();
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

    String currentStatus = 'pending';
    if (regCtrl.selectedType == 'leaves') {
      currentStatus = leaveCtrl.selectedStatus;
    } else {
      currentStatus = regCtrl.currentSelectedStatus;
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) {
        String tempSelection = currentStatus;
        final TextEditingController searchCtrl = TextEditingController(text: regCtrl.breakAdjustmentSearch);
        DateTime? tempStartDate = regCtrl.breakAdjustmentStartDate;
        DateTime? tempEndDate = regCtrl.breakAdjustmentEndDate;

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
                    color: Colors.black.withValues(alpha:0.3),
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
                          color: Colors.white.withValues(alpha:0.3),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.parentBgColor.withValues(alpha:0.15),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const  Icon(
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
                          if (regCtrl.selectedType == 'break-adjustment' && (tempSelection != 'pending' || searchCtrl.text.isNotEmpty || tempStartDate != null || tempEndDate != null))
                            TextButton(
                              onPressed: () {
                                setState(() {
                                  tempSelection = 'pending';
                                  searchCtrl.clear();
                                  tempStartDate = null;
                                  tempEndDate = null;
                                });
                              },
                              child: Text(
                                'Clear All',
                                style: AppTextStyle.mediumNormalText.copyWith(
                                  color: AppColors.parentBgColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          IconButton(
                            onPressed: () => Navigator.of(context).pop(),
                            icon: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha:0.1),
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
                      Padding(
                        padding: const EdgeInsets.only(left: 4, bottom: 12),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            "Status",
                            style: AppTextStyle.mediumHeader.copyWith(color: Colors.white70, fontSize: 14),
                          ),
                        ),
                      ),
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxHeight: MediaQuery.of(context).size.height * 0.4,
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
                                          ? AppColors.parentBgColor.withValues(alpha:0.15)
                                          : Colors.white.withValues(alpha:0.05),
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: selected
                                            ? AppColors.parentBgColor
                                            : Colors.white.withValues(alpha:0.1),
                                        width: selected ? 2 : 1,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(10),
                                          decoration: BoxDecoration(
                                            color: (statusData['color'] as Color).withValues(alpha:0.15),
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
                                              fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                                            ),
                                          ),
                                        ),
                                        AnimatedContainer(
                                          duration: const Duration(milliseconds: 200),
                                          width: 24,
                                          height: 24,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: selected ? AppColors.parentBgColor : Colors.transparent,
                                            border: Border.all(
                                              color: selected
                                                  ? AppColors.parentBgColor
                                                  : Colors.white.withValues(alpha:0.4),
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
                                AppColors.parentBgColor.withValues(alpha:0.8),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.parentBgColor.withValues(alpha:0.4),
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
                              } else if (regCtrl.selectedType == 'break-adjustment') {
                                regCtrl.breakAdjustmentSearch = searchCtrl.text;
                                regCtrl.breakAdjustmentStartDate = tempStartDate;
                                regCtrl.breakAdjustmentEndDate = tempEndDate;
                                regCtrl.setSelectedStatusForCurrentTab(tempSelection);
                                await regCtrl.getAllBreakAdjustmentRequest(
                                  page: 1,
                                  pageSize: regCtrl.pageSize,
                                  reset: true,
                                );
                              } else if (regCtrl.selectedType == 'hybrid-work') {
                                regCtrl.setSelectedStatusForCurrentTab(tempSelection);
                                await regCtrl.getAllHybridApprovalRequest(
                                  page: 1,
                                  pageSize: regCtrl.pageSize,
                                  reset: true,
                                );
                              } else if (regCtrl.selectedType == 'invalid-attendance') {
                                regCtrl.setSelectedStatusForCurrentTab(tempSelection);
                                await regCtrl.getAllInvalidAttendanceRequest(
                                  page: 1,
                                  pageSize: regCtrl.pageSize,
                                  reset: true,
                                );
                              } else if (regCtrl.selectedType == 'outdoor') {
                                regCtrl.setSelectedStatusForCurrentTab(tempSelection);
                                await regCtrl.getAllOutdoorDutyRequest(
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

  Widget _buildBreakAdjustmentTab(RegularizationController controller,
      BottomNavBarController bottomNavController) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        15.height,
        Expanded(
          child: GetBuilder<RegularizationController>(
            id: RegularizationController.uiUpdate,
            builder: (ctrl) {
              if (ctrl.isLoading && ctrl.allBreakAdjustmentRequests.isEmpty) {
                return const Center(
                  child: CircularProgressIndicator(color: AppColors.parentBgColor),
                );
              }

              final allRequests = ctrl.allBreakAdjustmentRequests;

              if (!ctrl.isLoading && allRequests.isEmpty) {
                return const SingleChildScrollView(
                  child:  Center(
                    child: DataNotFoundButtonWidget(
                      title: "No requests available",
                      des: "",
                      buttonActive: false,
                    ),
                  ),
                );
              }

              final totalRecords = ctrl.totalRequests;

              return RefreshIndicator(
                color: AppColors.parentBgColor,
                backgroundColor: AppColors.cardBackgroundColor,
                onRefresh: () async {
                  await ctrl.getAllBreakAdjustmentRequest(
                    page: 1,
                    pageSize: ctrl.pageSize,
                    reset: true,
                  );
                },
                child: PaginationWidget(
                  key: ValueKey('${ctrl.searchQuery}_${ctrl.currentSelectedStatus}'),
                  totalRecords: totalRecords,
                  itemCount: allRequests.length,
                  fetchData: ctrl.fetchBreakAdjustmentRequests,
                  shimmer: ctrl.isPaginationLoading
                      ? const Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Center(
                            child: CircularProgressIndicator(color: AppColors.parentBgColor),
                          ),
                        )
                      : const SizedBox.shrink(),
                  noResultFound: const DataNotFoundButtonWidget(
                    des: "",
                    buttonActive: false,
                  ),
                  itemBuilder: (context, index) {
                    final request = allRequests[index];
                    final date = DateTimeConversion.formatBackendDateWithIST(
                            request.date.toString());

                    final isPending =
                        request.status.toLowerCase() == "pending";
                    final isExpanded = ctrl.isCardExpanded(index);
                    final List<String> proofUrls = request.proofs
                        .map((proof) => proof.url.toString() )
                        .where((url) => url.isNotEmpty)
                        .toList();
                        


                    return Padding(
                      padding: const EdgeInsets.only(bottom: 15.0),
                      child: BreakAdjustmentCardWidget(                           
                        index: index,
                        isExpanded: isExpanded,
                        onToggle: () => ctrl.toggleCardExpansion(index),
                        isSubRowExpanded: (id) => ctrl.isInfoExpanded(id),
                        onToggleSubRow: (id) => ctrl.toggleInfoExpansion(id),
      employeeName: "${request.createdByUser.firstName} ${request.createdByUser.lastName}",
                        status: request.status,
                        date: date,
                        existingHours: request.existingLogs.isNotEmpty
          ? request.existingLogs.first.breakPeriod.durationFormatted 
                            : "-",
                        breakStartTime: DateTimeConversion.formatTimeWithIST(request.breakStartTime),
                        resumedTime: DateTimeConversion.formatTimeWithIST(request.resumedTime),
      adjustedHours: request.adjustLog.adjustmentPeriod.durationFormatted,
                        reason: request.reason ?? "No reason provided",
                        rejectionReason: request.rejectedReason,
                        proof: proofUrls, 
                        onApprove: isPending
                            ? () async {
                                final confirmed =
                                    await _showEnhancedApproveDialog(
                                        context, 1);
                                if (confirmed == true) {
                                  await ctrl.updateBreakAdjustmentRequest(
                                      request.id, "approved");
                                }
                              }
                            : null,
                        onReject: isPending
                            ? () {
                                AddReasonSheet.showCommentSheet(
                                  addCallBack: (value) async {
                                    if (value.isNotEmpty) {
                                      await ctrl.updateBreakAdjustmentRequest(
                                        request.id,
                                        "rejected",
                                        reason: value,
                                      );
                                    }
                                  },
                                );
                              }
                            : null,
                        onViewProof: proofUrls
                                .isNotEmpty 
                            ? () {
                                ctrl.viewProofAttachment(proofUrls, context);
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

  Widget _buildHybridWorkTab(RegularizationController controller,
      BottomNavBarController bottomNavController) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        15.height,
        Expanded(
          child: GetBuilder<RegularizationController>(
            id: RegularizationController.uiUpdate,
            builder: (ctrl) {
              if (ctrl.isLoading && ctrl.allHybridApprovalRequests.isEmpty) {
                return const Center(
                  child: CircularProgressIndicator(color: AppColors.parentBgColor),
                );
              }

              final allRequests = ctrl.allHybridApprovalRequests;

              if (!ctrl.isLoading && allRequests.isEmpty) {
                return const SingleChildScrollView(
                  child: Center(
                    child: DataNotFoundButtonWidget(
                      title: "No hybrid work requests available",
                      des: "",
                      buttonActive: false,
                    ),
                  ),
                );
              }

              final totalRecords = ctrl.totalRequests;

              return RefreshIndicator(
                color: AppColors.parentBgColor,
                backgroundColor: AppColors.cardBackgroundColor,
                onRefresh: () async {
                  await ctrl.getAllHybridApprovalRequest(
                    page: 1,
                    pageSize: ctrl.pageSize,
                    reset: true,
                  );
                },
                child: PaginationWidget(
                  key: ValueKey('${ctrl.searchQuery}_${ctrl.currentSelectedStatus}_hybrid'),
                  totalRecords: totalRecords,
                  itemCount: allRequests.length,
                  fetchData: ctrl.fetchHybridApprovalRequests,
                  shimmer: ctrl.isPaginationLoading
                      ? const Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Center(
                            child: CircularProgressIndicator(color: AppColors.parentBgColor),
                          ),
                        )
                      : const SizedBox.shrink(),
                  noResultFound: const DataNotFoundButtonWidget(
                    des: "",
                    buttonActive: false,
                  ),
                  itemBuilder: (context, index) {
                    final request = allRequests[index];
                    final startDate = DateTimeConversion.formatBackendDateWithIST(request.workStartDate.toString());
                    final endDate = DateTimeConversion.formatBackendDateWithIST(request.workEndDate.toString());
                    
                   final workflowStatus = (request.workflowLevelStatus ?? request.status).trim();
                   String formattedStatus = workflowStatus.isNotEmpty
                       ? workflowStatus[0].toUpperCase() + workflowStatus.substring(1).toLowerCase()
                       : 'Unknown';

                    final isExpanded = ctrl.isCardExpanded(index);
                    
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 15.0),
                      child: RegulationWidget(
                        index: index,
                        isExpanded: isExpanded,
                        onToggle: () => ctrl.toggleCardExpansion(index),
                        employeeName: "${request.user.firstName} ${request.user.lastName}",
                        status: formattedStatus,
                        showStatusInHeader: true,
                        showDateInHeader: false,
                        dateLabel: "Start Date",
                        date: startDate,
                        inTimeLabel: "End Date",
                        inTime: endDate,
                        outTime: '',
                        showInAndOutTime: true,
                        reason: request.reason,
                        isApproved: formattedStatus.toLowerCase() == 'approved',
                        onApprove: null,
                        onReject: null,
                        isCancelReasonExpanded: false,
                        onCancelReasonToggle: () {},
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => HybridWorkflowScreen(
                                triggerId: request.id,
                                title: 'Hybrid Approval Workflow',
                              ),
                            ),
                          );
                          ctrl.getAllHybridApprovalRequest(
                            page: 1,
                            pageSize: ctrl.pageSize,
                            reset: true,
                          );
                                                },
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

  Widget _buildInvalidAttendanceTab(RegularizationController controller, BottomNavBarController bottomNavController) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        15.height,
        Expanded(
          child: GetBuilder<RegularizationController>(
            id: RegularizationController.uiUpdate,
            builder: (ctrl) {
              if (ctrl.isLoading && ctrl.allInvalidAttendanceRequests.isEmpty) {
                return const Center(child: CircularProgressIndicator(color: AppColors.parentBgColor));
              }

              final allRequests = ctrl.allInvalidAttendanceRequests;

              if (!ctrl.isLoading && allRequests.isEmpty) {
                return const SingleChildScrollView(
                  child: Center(
                    child: DataNotFoundButtonWidget(
                      title: "No Invalidate Requests Found",
                      des: "",
                      buttonActive: false,
                    ),
                  ),
                );
              }

              final totalRecords = ctrl.totalRequests;

              return RefreshIndicator(
                color: AppColors.parentBgColor,
                backgroundColor: AppColors.cardBackgroundColor,
                onRefresh: () async {
                  await ctrl.getAllInvalidAttendanceRequest(
                    page: 1,
                    pageSize: ctrl.pageSize,
                    reset: true,
                  );
                },
                child: PaginationWidget(
                  key: ValueKey('${ctrl.searchQuery}_${ctrl.currentSelectedStatus}_invalid_attendance'),
                  totalRecords: totalRecords,
                  itemCount: allRequests.length,
                  fetchData: ctrl.fetchInvalidAttendanceRequests,
                  shimmer: ctrl.isPaginationLoading
                      ? const Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Center(
                            child: CircularProgressIndicator(color: AppColors.parentBgColor),
                          ),
                        )
                      : const SizedBox.shrink(),
                  noResultFound: const DataNotFoundButtonWidget(
                    des: "",
                    buttonActive: false,
                  ),
                  itemBuilder: (context, index) {
                    final request = allRequests[index];
                    final date = DateTimeConversion.formatBackendDateWithIST(request.date.toString());

                 final getStatus = request.workflowLevelStatus!.trim();
                 String formattedStatus = getStatus.isNotEmpty
                     ? getStatus[0].toUpperCase() + getStatus.substring(1)
                     : 'Unknown';
                    final isExpanded = ctrl.isCardExpanded(index);
                    final userName = '${request.user.firstName} ${request.user.lastName}'.trim();

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 15.0),
                      child: RegulationWidget(
                        index: index,
                        isExpanded: isExpanded,
                        onToggle: () => ctrl.toggleCardExpansion(index),
                        employeeName: userName.isEmpty ? 'Unknown Employee' : userName,
                        status: formattedStatus,
                        showStatusInHeader: true,
                        showDateInHeader: false,
                        dateLabel: "Date",
                        date: date,
                        inTimeLabel: "",
                        inTime: "",
                        outTime: '',
                        showInAndOutTime: true,
                        reason: request.reason.isNotEmpty ? request.reason : "No reason provided",
                        cancelReason: "",
                        isCancelReasonExpanded: false,
                        onCancelReasonToggle: () {},
                        isApproved: formattedStatus.toLowerCase() == 'approved',
                        onApprove: null,
                        onReject: null,
                        totalHours: null,
                        shiftTotalTime: null,
                        onTap: () async {
                          if (request.id.isNotEmpty) {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => HybridWorkflowScreen(
                                  triggerId: request.id,
                                  title: 'Invalid Attendance Workflow',
                                ),
                              ),
                            );
                            ctrl.getAllInvalidAttendanceRequest(
                              page: 1,
                              pageSize: ctrl.pageSize,
                              reset: true,
                            );
                          }
                        },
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





  Widget _buildOutdoorTab(
      RegularizationController controller, BottomNavBarController bottomNavController) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 15),
        Expanded(
          child: GetBuilder<RegularizationController>(
            id: RegularizationController.uiUpdate,
            builder: (ctrl) {
              if (ctrl.isLoading && ctrl.allOutdoorDutyRequests.isEmpty) {
                return const Center(child: CircularProgressIndicator(color: AppColors.parentBgColor,));
              }

              if (ctrl.allOutdoorDutyRequests.isEmpty) {
                return const Center(
                  child: DataNotFoundButtonWidget(
                    title: "No outdoor duty requests available",
                    des: "",
                    buttonActive: false,
                  ),
                );
              }

              return RefreshIndicator(
                color: AppColors.parentBgColor,
                backgroundColor: AppColors.cardBackgroundColor,
                onRefresh: () async {
                  await ctrl.getAllOutdoorDutyRequest(
                    page: 1,
                    pageSize: ctrl.pageSize,
                    reset: true,
                  );
                },
                child: PaginationWidget(
                  key: ValueKey('${ctrl.searchQuery}_${ctrl.currentSelectedStatus}'),
                  totalRecords: ctrl.totalRequests,
                  itemCount: ctrl.allOutdoorDutyRequests.length,
                  fetchData: ctrl.fetchOutdoorDutyRequests,
                  shimmer: ctrl.isPaginationLoading
                      ? const Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Center(
                            child: CircularProgressIndicator(color: AppColors.parentBgColor),
                          ),
                        )
                      : const SizedBox.shrink(),
                  noResultFound: const DataNotFoundButtonWidget(
                    title: "No outdoor duty requests available",
                    des: "",
                    buttonActive: false,
                  ),
                  itemBuilder: (context, index) {
                    final request = ctrl.allOutdoorDutyRequests[index];
                    final startDate = DateTimeConversion.formatDateTimeWithIST(request.workStartDate);
                    final endDate = DateTimeConversion.formatDateTimeWithIST(request.workEndDate);
                    
                    String rawStatus = request.workflowLevelStatus.toLowerCase();
                    String formattedStatus;
                    if (rawStatus == 'p' || rawStatus == 'pending') {
                      formattedStatus = 'Pending';
                    } else if (rawStatus == 'c' || rawStatus == 'approved') {
                      formattedStatus = 'Approved';
                    } else if (rawStatus == 'r' || rawStatus == 'rejected') {
                      formattedStatus = 'Rejected';
                    } else if (rawStatus == 'cl' || rawStatus == 'cancelled') {
                      formattedStatus = 'Cancelled';
                    } else {
                      formattedStatus = rawStatus.isNotEmpty 
                          ? rawStatus[0].toUpperCase() + rawStatus.substring(1)
                          : 'Unknown';
                    }
                    
                    final isExpanded = ctrl.isCardExpanded(index);
                    final isCancelExpanded = ctrl.isCancelReasonExpanded(index);
                    final userName = '${request.user.firstName} ${request.user.lastName}'.trim();

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 15.0),
                      child: RegulationWidget(
                        index: index,
                        isExpanded: isExpanded,
                        onToggle: () => ctrl.toggleCardExpansion(index),
                        employeeName: userName.isEmpty ? 'Unknown Employee' : userName,
                        status: formattedStatus,
                        showStatusInHeader: true,
                        showDateInHeader: false,
                        dateLabel: "Start",
                        date: startDate,
                        inTimeLabel: "End",
                        inTime: endDate,
                        outTime: '',
                        showInAndOutTime: true,
                        reason: request.reason.isNotEmpty ? request.reason : "No reason provided",
                        cancelReason: request.rejectedReason ?? "",
                        isCancelReasonExpanded: isCancelExpanded,
                        onCancelReasonToggle: () => ctrl.toggleCancelReasonExpansion(index),
                        isApproved: formattedStatus.toLowerCase() == 'approved',
                        onApprove: null,
                        onReject: null,
                        totalHours: null,
                        shiftTotalTime: null,
                        onTap: () async {
                          if (request.id.isNotEmpty) {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => HybridWorkflowScreen(
                                  triggerId: request.id,
                                  title: 'Outdoor Duty Workflow',
                                ),
                              ),
                            );
                            ctrl.getAllOutdoorDutyRequest(
                              page: 1,
                              pageSize: ctrl.pageSize,
                              reset: true,
                            );
                          }
                        },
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
}
