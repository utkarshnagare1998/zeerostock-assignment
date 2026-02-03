import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:async';
import 'package:office_book_app/features/hostel/getpass/controller/gatepass_draggable_fab_controller.dart';
import 'package:office_book_app/features/hostel/getpass/widgets/gatepass_draggable_filter_fab.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:get_storage/get_storage.dart';
import '../../../../utils/constants/local_storage_key_strings.dart';
import '../../../payement_gateway/widget/payment_bottom_sheet.dart';

import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/constants/app_images.dart';
import '../../../../utils/date_conversion.dart';
import '../../../../utils/pagination/pagination_widget.dart';
import '../../../../utils/themes/app_text_style.dart';
import '../../../../utils/widgets/backgourn_image_widget.dart';
import 'package:intl/intl.dart';
import '../../../../utils/widgets/data_not_found/data_not_found_button_widget.dart';
import '../../../../utils/widgets/hc_normal_appbar_widget.dart';
import '../../../../features/bottom_nav_bar/bottom_nav_bar_controller.dart';
import '../../../leave_request/widget/comment_bottom_sheet_widget.dart';
import '../../../shimmer/leave_request_shimmer_lodder.dart';
import '../controller/gatepass_request_controller.dart';
import '../controller/getpass_controller.dart';
import '../widgets/gatepass_request_widget.dart';
import 'gatepass_workflow_screen.dart';

class GatePassRequestScreen extends StatefulWidget {
  const GatePassRequestScreen({super.key});

  @override
  State<GatePassRequestScreen> createState() => _GatePassRequestScreenState();
}

class _GatePassRequestScreenState extends State<GatePassRequestScreen>
    with SingleTickerProviderStateMixin {
  late final GatepassRequestController gatepassRequestController;
  late final BottomNavBarController bottomNavController;
  late TabController _tabController;
  final pageSize = 10;
  final TextEditingController searchController = TextEditingController();
  Timer? _debounce;
  bool hasHGA = false;
  bool hasVAGA = false;

  @override
  void initState() {
    super.initState();
    gatepassRequestController = Get.find<GatepassRequestController>();
    bottomNavController = Get.find<BottomNavBarController>();

    hasHGA = bottomNavController.hasPermissionAction('HGA', 'read');
    hasVAGA = bottomNavController.hasPermissionAction('VAGA', 'read');

    int tabLength = (hasHGA && hasVAGA) ? 2 : 1;
    _tabController = TabController(length: tabLength, vsync: this);

    if (hasHGA && hasVAGA) {
      _tabController.addListener(() {
        if (!_tabController.indexIsChanging) {
          searchController.clear();
          gatepassRequestController.clearSearch();
          
          if (_tabController.index == 1) {
            gatepassRequestController.fetchAllInOutGatepassRequests();
          } else {
            gatepassRequestController.getAllGatepassRequest(page: 1, pageSize: pageSize);
          }
        }
      });
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      gatepassRequestController.resetFilterToDefault();
      if (hasHGA) {
        gatepassRequestController.getAllGatepassRequest(
            page: 1, pageSize: pageSize);
      } else if (hasVAGA) {
        gatepassRequestController.fetchAllInOutGatepassRequests();
      }
    });

    if (!Get.isRegistered<GatepassDraggableFabController>()) {
      Get.put(GatepassDraggableFabController());
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    searchController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  void _handleSearch(String value) {
    if (hasHGA && hasVAGA) {
      if (_tabController.index == 0) {
        gatepassRequestController.updateSearchQuery(value);
      } else {
        gatepassRequestController.updateInOutSearchQuery(value);
      }
    } else if (hasVAGA) {
      gatepassRequestController.updateInOutSearchQuery(value);
    } else if (hasHGA) {
      gatepassRequestController.updateSearchQuery(value);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Get the bottom padding for system navigation bar
    final bottomPadding = MediaQuery.of(context).viewPadding.bottom;
    
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: Stack(
        children: [
          Column(
            children: [
              const BackgroundImageWidget(
                mobileHeightFactor: 0.25,
                webHeight: 0.2,
                imagePath: AppImages.dashboardScreenBgImage,
              ),
              20.height,
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.cardBackgroundColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.white.withOpacity(0.2),
                    ),
                  ),
                  child: TextFormField(
                    controller: searchController,
                    style: const TextStyle(color: Colors.white),
                    textInputAction: TextInputAction.search,
                    onChanged: (value) {
                      if (_debounce?.isActive ?? false) _debounce!.cancel();
                      _debounce = Timer(const Duration(milliseconds: 500), () {
                        _handleSearch(value);
                      });
                    },
                    decoration: InputDecoration(
                      hintText: 'Search gatepass',
                      hintStyle: TextStyle(
                        color: AppColors.white.withOpacity(0.5),
                      ),
                      prefixIcon: Icon(
                        Icons.search,
                        color: AppColors.white.withOpacity(0.5),
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                    ),
                    onFieldSubmitted: (value) {
                      _handleSearch(value);
                    },
                  ),
                ),
              ),
              20.height,
              if (hasHGA && hasVAGA)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: TabBar(
                    controller: _tabController,
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
                    labelPadding: const EdgeInsets.symmetric(horizontal: 1),
                    isScrollable: false,
                    indicatorSize: TabBarIndicatorSize.tab,
                    indicator: BoxDecoration(
                      color: AppColors.parentBgColor,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    indicatorPadding: const EdgeInsets.symmetric(horizontal: 5),
                    labelColor: AppColors.white,
                    unselectedLabelColor: AppColors.white.withOpacity(0.75),
                  labelStyle: AppTextStyle.mediumHeader.copyWith(fontSize: 13),
                  unselectedLabelStyle: AppTextStyle.mediumHeader.copyWith(fontSize: 13),
                    dividerColor: Colors.transparent,
                  overlayColor: MaterialStatePropertyAll(Colors.transparent),
                    tabs: [
                      Tab(
                        child: AnimatedBuilder(
                          animation: _tabController.animation!,
                          builder: (context, child) {
                            final isSelected = _tabController.index == 0;
                            return Container(
                              padding: const EdgeInsets.symmetric(vertical: 2),
                              margin: const EdgeInsets.symmetric(horizontal: 3),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(22),
                                border: Border.all(
                                  width: 1.5,
                                color: isSelected ? AppColors.parentBgColor : AppColors.textGreyColor,
                                ),
                              ),
                            child: const Center(child: Text('Gatepass Request')),
                            );
                          },
                        ),
                      ),
                      Tab(
                        child: AnimatedBuilder(
                          animation: _tabController.animation!,
                          builder: (context, child) {
                            final isSelected = _tabController.index == 1;
                            return Container(
                              padding: const EdgeInsets.symmetric(vertical: 2),
                              margin: const EdgeInsets.symmetric(horizontal: 3),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(22),
                                border: Border.all(
                                  width: 1.5,
                                color: isSelected ? AppColors.parentBgColor : AppColors.textGreyColor,
                                ),
                              ),
                            child: const Center(child: Text('In/Out Requests')),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              Expanded(
                child: (hasHGA && hasVAGA)
                    ? TabBarView(
                        controller: _tabController,
                        children: [
                          _buildRequestsTab(bottomPadding),
                          _buildInOutTab(bottomPadding),
                        ],
                      )
                    : hasVAGA
                        ? _buildInOutTab(bottomPadding)
                        : _buildRequestsTab(bottomPadding),
              ),
            ],
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Padding(
              padding: const EdgeInsets.only(top: 20, left: 20, right: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  HcNormalAppbarWidget(
                    title: (hasHGA && hasVAGA)
                        ? 'Gatepass Requests'
                        : hasVAGA
                            ? 'In / Out Gatepass Request'
                            : 'Gatepass Request',
                  ),
                ],
              ),
            ),
          ),
          GatepassDraggableFilterFab(
            onTap: () {
              if (hasHGA && hasVAGA) {
                if (_tabController.index == 0) {
                  _openFilterBottomSheet(context);
                } else {
                  _openInOutFilterBottomSheet(context);
                }
              } else if (hasVAGA) {
                _openInOutFilterBottomSheet(context);
              } else {
                _openFilterBottomSheet(context);
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildRequestsTab(double bottomPadding) {
    return Padding(
      padding: EdgeInsets.only(
        top: 20,
        left: 20,
        right: 20,
        bottom: bottomPadding > 0 ? bottomPadding : 16,
      ),
      child: RefreshIndicator.adaptive(
        backgroundColor: AppColors.cardBackgroundColor,
        color: AppColors.parentBgColor,
        onRefresh: () async {
          await gatepassRequestController.refreshGatepassRequests();
        },
        child: GetBuilder<GatepassRequestController>(
          id: gatepassRequestController.gatepassRequestWidgetKey,
          builder: (controller) {
            if (controller.isLoading) {
              return SizedBox(
                height: MediaQuery.of(context).size.height * 0.7,
                child: const LeaveRequestShimmerLoader(),
              );
            }

            final gatepassRequests = List.from(controller.allGatepassRequests);

            final totalRecords = controller.totalRecords;

            return PaginationWidget(
              totalRecords: totalRecords,
              itemCount: gatepassRequests.length,
              pageSize: controller.pageSize,
              fetchData: controller.fetchGatepassRequestsPaginated,
              shimmer: const Center(
                child: CircularProgressIndicator(
                  color: AppColors.parentBgColor,
                ),
              ),
              noResultFound:const SingleChildScrollView(child:  DataNotFoundButtonWidget(title: 'No Gatepass Available', des: '')),
              itemBuilder: (context, index) {
                final request = gatepassRequests[index];
                final startDate = request.startDate != null
                    ? DateTimeConversion.formatDateString(
                        request.startDate.toString())
                    : "N/A";
                final returnDate = request.returnDate != null
                    ? DateTimeConversion.formatDateString(
                        request.returnDate.toString())
                    : "N/A";

                final outDate = request.outDate != null
                    ? DateTimeConversion.formatDateTimeString(request.outDate.toString())
                    : null;

                final returnedDate = request.returnedDate != null
                    ? DateTimeConversion.formatDateTimeString(request.returnedDate.toString())
                    : null;

                bool isReturnedLate = false;
                if (request.returnedDate != null && request.startDate != null) {
                  final returned = request.returnedDate!.toLocal();
                  final start = request.startDate!.toLocal();

                  final returnedDay = DateTime(returned.year, returned.month, returned.day);
                  final startDay = DateTime(start.year, start.month, start.day);

                  isReturnedLate = returnedDay.isAfter(startDay);
                }

                final bool isApproved =
                    request.status?.toLowerCase() == "approved";

                final bool isRejected =
                    request.status?.toLowerCase() == "rejected";

                final bool showApprovalButtons =
                    request.status?.toLowerCase() == "pending";

                final bool canApprove =
                    bottomNavController.hasPermissionAction(
                            'HGA', 'create') ||
                        bottomNavController.hasPermissionAction(
                            'HGA', 'read');

                final bool canReject =
                    bottomNavController.hasPermissionAction(
                            'HGA', 'create') ||
                        bottomNavController.hasPermissionAction(
                            'HGA', 'read');

                final bool hasUserActed = controller.hasUserAlreadyActed(
                    request.gatepassApprovalId);

                bool isDateValid = false;
                if (request.startDate != null) {
                  final start = request.startDate!.toLocal();
                  final now = DateTime.now();
                  final today = DateTime(now.year, now.month, now.day);
                  final requestDate = DateTime(start.year, start.month, start.day);
                  
                  isDateValid = !requestDate.isBefore(today);
                }

                final bool shouldShowButtons = showApprovalButtons && 
                    !hasUserActed && 
                    (canApprove || canReject) &&
                    isDateValid;

                final bool canCheckInOut = bottomNavController.hasPermissionAction('VAGA', 'check_in_out');

                return GatepassRequestContainerWidget(
                  onTap: () {
                    if (request.gatepassId != null) {
                      if (!Get.isRegistered<GatepassController>()) {
                        Get.put(GatepassController());
                      }

                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => GatepassWorkflowScreen(
                            gatepassId: request.gatepassId.toString(),
                            isEditable: true,
                            userName: "${request.gatepassUser?.firstName ?? ''} ${request.gatepassUser?.lastName ?? ''}".trim(),
                            reason: request.reason,
                          ),
                        ),
                      );
                    }
                  },
                  firstname: request.gatepassUser?.firstName ??
                      "Unknown User",
                  lastname: request.gatepassUser?.lastName ??
                      "Unknown User",
                  reason: request.reason ?? "No reason provided",
                  status: request.status ?? "",
                  startDate: startDate,
                  returnDate: returnDate,
                  outDate: outDate,
                  fineCancelReason: request.fineCancelReason?.toString(),
                  returnedDate: returnedDate,
                  fineAmount: request.fineAmount ?? 0,
                  showApprovalButtons: shouldShowButtons,
                  isApproved: isApproved,
                  isRejected: isRejected,
                  // onApprove: canApprove && !hasUserActed
                  //     ? () => controller.approveGatepass(
                  //         request.gatepassApprovalId.toString(),
                  //         "approved")
                  //     : () {},
                  // onReject: canReject && !hasUserActed
                  //     ? () {
                  //         AddReasonSheet.showCommentSheet(
                  //           addCallBack: (value) async {
                  //             if (value != null && value.isNotEmpty) {
                  //               controller.approveGatepass(
                  //                   request.gatepassApprovalId
                  //                       .toString(),
                  //                   "rejected",
                  //                   reason: value);
                  //             }
                  //           },
                  //         );
                  //       }
                  //     : () {},
                  canShowOut: canCheckInOut && isApproved &&
                      (request.fineAmount == null || request.fineAmount == 0) &&
                      request.startDate != null &&
                      request.startDate!.year == DateTime.now().year &&
                      request.startDate!.month == DateTime.now().month &&
                      request.startDate!.day == DateTime.now().day,
                  canShowIn: canCheckInOut && request.status?.toLowerCase() == "out",
                  isReturnedLate: isReturnedLate,
                  onOut: () => _showStatusUpdateDialog(
                      context, request.gatepassId.toString(), "out",
                      startDate: request.startDate,
                      returnDate: request.returnDate),
                  onIn: () => _showStatusUpdateDialog(
                      context, request.gatepassId.toString(), "in",
                      outTime: request.outDate),
                  onPay: (request.fineAmount != null && request.fineAmount! > 0)
                      ? () {
                          PaymentBottomSheet.show(
                            context: context,
                            clientId: GetStorage().read(LocalStorageKeyStrings.clientId) ?? '',
                            templateId: '',
                            feesDetailsId: '',
                            installmentId: '',
                            academicSessionId: '',
                            amount: (request.fineAmount ?? 0).toDouble(),
                            referenceId: request.gatepassId.toString(),
                            userId: GetStorage().read(LocalStorageKeyStrings.loggedInUserId) ?? '',
                            receivedBy: GetStorage().read(LocalStorageKeyStrings.loggedInUserId) ?? '',
                            returnUrl: '',
                            installment: null,
                            template: null,
                            type: 'hostel',
                            requestedBy: GetStorage().read(LocalStorageKeyStrings.loggedInUserId) ?? '',
                            subtype: 'gatepass',
                            paymentMode: 'upi',
                          ).then((_) {
                            controller.refreshGatepassRequests();
                          });
                        }
                      : null,
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildInOutTab(double bottomPadding) {
    return Padding(
      padding: EdgeInsets.only(
        top: 20,
        left: 20,
        right: 20,
        bottom: bottomPadding > 0 ? bottomPadding : 16,
      ),
      child: RefreshIndicator.adaptive(
        backgroundColor: AppColors.cardBackgroundColor,
        color: AppColors.parentBgColor,
        onRefresh: () async {
          await gatepassRequestController.fetchAllInOutGatepassRequests();
        },
        child: GetBuilder<GatepassRequestController>(
          id: gatepassRequestController.gatepassRequestWidgetKey,
          builder: (controller) {
            if (controller.isInOutLoading) {
              return SizedBox(
                height: MediaQuery.of(context).size.height * 0.7,
                child: const LeaveRequestShimmerLoader(),
              );
            }

            final gatepassRequests = controller.allInOutGatepassRequests;

            if (gatepassRequests.isEmpty) {
              return  Center(child: SingleChildScrollView(child: DataNotFoundButtonWidget(title: 'No In/Out Gatepass Available', des: '')));
            }

            final totalRecords = controller.inOutTotalRecords;

            return PaginationWidget(
              totalRecords: totalRecords,
              itemCount: gatepassRequests.length,
              pageSize: controller.pageSize,
              fetchData: controller.fetchInOutGatepassRequestsPaginated,
              shimmer: const Center(
                child: CircularProgressIndicator(
                  color: AppColors.parentBgColor,
                ),
              ),
              noResultFound:const SingleChildScrollView(child: DataNotFoundButtonWidget(title: 'No In/Out Gatepass Available', des: '')),
              itemBuilder: (context, index) {
                final request = gatepassRequests[index];
                final startDate = DateTimeConversion.formatDateString(
                    request.startDate.toString());
                final returnDate = DateTimeConversion.formatDateString(
                    request.returnDate.toString());

                final outDate = request.outTime != null
                    ? DateTimeConversion.formatDateTimeString(request.outTime.toString())
                    : null;

                final returnedDate = request.returnedDate != null
                    ? DateTimeConversion.formatDateTimeString(request.returnedDate.toString())
                    : null;

                bool isReturnedLate = false;
                if (request.returnedDate != null) {
                  final returned = request.returnedDate!.toLocal();
                  final start = request.startDate.toLocal();

                  final returnedDay = DateTime(returned.year, returned.month, returned.day);
                  final startDay = DateTime(start.year, start.month, start.day);

                  isReturnedLate = returnedDay.isAfter(startDay);
                }

                final bool isApproved =
                    request.status.toLowerCase() == "approved";

                final bool isRejected =
                    request.status.toLowerCase() == "rejected";

                final bool shouldShowButtons = false;

                final bool isFineCancelled = gatepassRequestController.isFineCancelled(request);
                final String displayStatus = isFineCancelled ? "Fine Cancelled" : request.status;

                final bool canCheckInOut = bottomNavController.hasPermissionAction('VAGA', 'check_in_out');

                return GatepassRequestContainerWidget(
                  onTap: () {
                    if (!Get.isRegistered<GatepassController>()) {
                      Get.put(GatepassController());
                    }

                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => GatepassWorkflowScreen(
                          gatepassId: request.gatepassId.toString(),
                          isEditable: true,
                          userName: "${request.gatepassUser.firstName} ${request.gatepassUser.lastName}".trim(),
                          reason: request.reason,
                        ),
                      ),
                    );
                  },
                  firstname: request.gatepassUser.firstName,
                  lastname: request.gatepassUser.lastName,
                  reason: request.reason,
                  status: displayStatus,
                  startDate: startDate,
                  returnDate: returnDate,
                  outDate: outDate,
                  fineCancelReason: request.fineCancelReason?.toString(),
                  returnedDate: returnedDate,
                  fineAmount: request.fineAmount,
                  showApprovalButtons: shouldShowButtons,
                  isApproved: isApproved,
                  isRejected: isRejected,
                  onApprove: () {},
                  onReject: () {},
                  canShowOut: canCheckInOut && isApproved &&
                      (request.fineAmount == 0) &&
                      request.startDate.year == DateTime.now().year &&
                      request.startDate.month == DateTime.now().month &&
                      request.startDate.day == DateTime.now().day,
                  canShowIn: canCheckInOut && request.status.toLowerCase() == "out",
                  isReturnedLate: isReturnedLate,
                  onOut: () => _showStatusUpdateDialog(
                      context, request.gatepassId.toString(), "out",
                      startDate: request.startDate,
                      returnDate: request.returnDate),
                  onIn: () => _showStatusUpdateDialog(
                      context, request.gatepassId.toString(), "in",
                      outTime: request.outTime),
                  onPay: (request.fineAmount > 0)
                      ? () {
                          PaymentBottomSheet.show(
                            context: context,
                            clientId: GetStorage().read(LocalStorageKeyStrings.clientId) ?? '',
                            templateId: '',
                            feesDetailsId: '',
                            installmentId: '',
                            academicSessionId: '',
                            amount: (request.fineAmount).toDouble(),
                            referenceId: request.gatepassId.toString(),
                            userId: GetStorage().read(LocalStorageKeyStrings.loggedInUserId) ?? '',
                            receivedBy: GetStorage().read(LocalStorageKeyStrings.loggedInUserId) ?? '',
                            returnUrl: '',
                            installment: null,
                            template: null,
                            type: 'hostel',
                            requestedBy: GetStorage().read(LocalStorageKeyStrings.loggedInUserId) ?? '',
                            subtype: 'gatepass',
                            paymentMode: 'upi',
                          ).then((_) {
                            controller.fetchAllInOutGatepassRequests();
                          });
                        }
                      : null,
                );
              },
            );
          },
        ),
      ),
    );
  }

 void _openFilterBottomSheet(BuildContext context) {
  final GatepassRequestController controller = Get.find<GatepassRequestController>();

  final List<Map<String, dynamic>> statuses = [
    {
      'value': 'all',
      'label': 'All Requests',
      'icon': Icons.list_alt_rounded,
      'color': Colors.blue,
    },
    {
      'value': 'pending',
      'label': 'Pending',
      'icon': Icons.schedule_rounded,
      'color': Colors.orange,
    },
    {
      'value': 'approved',
      'label': 'Approved',
      'icon': Icons.check_circle_rounded,
      'color': Colors.green,
    },
    {
      'value': 'rejected',
      'label': 'Rejected',
      'icon': Icons.cancel_rounded,
      'color': Colors.red,
    },
    {
      'value': 'in', 
      'label': 'In',
      'icon': Icons.login_rounded,
      'color': Colors.teal,
    },
    {
      'value': 'out',
      'label': 'Out',
      'icon': Icons.logout_rounded,
      'color': Colors.purple,
    },
    {
      'value': 'late',
      'label': 'Late',
      'icon': Icons.warning_rounded,
      'color': Colors.amber,
    },
  ];

  String currentStatus = controller.selectedStatus;

  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (_) {
      String tempSelection = currentStatus;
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
                                          color: (statusData['color'] as Color).withOpacity(0.15),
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
                            controller.setSelectedStatus(tempSelection);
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

 void _openInOutFilterBottomSheet(BuildContext context) {
  final GatepassRequestController controller = Get.find<GatepassRequestController>();

  final List<Map<String, dynamic>> statuses = [
    {
      'value': 'all',
      'label': 'All Requests',
      'icon': Icons.list_alt_rounded,
      'color': Colors.blue,
    },
    {
      'value': 'pending',
      'label': 'Pending',
      'icon': Icons.schedule_rounded,
      'color': Colors.orange,
    },
    {
      'value': 'approved',
      'label': 'Approved',
      'icon': Icons.check_circle_rounded,
      'color': Colors.green,
    },
    {
      'value': 'rejected',
      'label': 'Rejected',
      'icon': Icons.cancel_rounded,
      'color': Colors.red,
    },
    {
      'value': 'in', 
      'label': 'In',
      'icon': Icons.login_rounded,
      'color': Colors.teal,
    },
    {
      'value': 'out',
      'label': 'Out',
      'icon': Icons.logout_rounded,
      'color': Colors.purple,
    },
    {
      'value': 'late',
      'label': 'Late',
      'icon': Icons.warning_rounded,
      'color': Colors.amber,
    },
    {
      'value': 'fine_cancelled',
      'label': 'Fine Cancelled',
      'icon': Icons.money_off_rounded,
      'color': Colors.pink,
    },
  ];

  String currentStatus = controller.inOutSelectedStatus;

  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (_) {
      String tempSelection = currentStatus;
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
                          'Filter In/Out Requests',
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
                                          color: (statusData['color'] as Color).withOpacity(0.15),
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
                            controller.setInOutSelectedStatus(tempSelection);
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
  void _showStatusUpdateDialog(BuildContext context, String gatepassId, String status, {DateTime? startDate, DateTime? returnDate, DateTime? outTime}) {
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    
    final ValueNotifier<DateTime> selectedDateTimeNotifier = ValueNotifier(now);
    final ValueNotifier<String?> dateErrorNotifier = ValueNotifier<String?>(null);
    final ValueNotifier<String?> timeErrorNotifier = ValueNotifier<String?>(null);
    
    final TextEditingController dateController = TextEditingController(text: DateTimeConversion.formatDateString(now.toString()));
    final TextEditingController timeController = TextEditingController(text: DateFormat('hh:mm a').format(now));

    final isCheckOut = status == 'out';
    final String actionText = isCheckOut ? "Check Out" : "Check In";

    void validateFields(DateTime selected) {
        final DateTime validationNow = DateTime.now();
        // Date check
        if (selected.year != today.year || selected.month != today.month || selected.day != today.day) {
            dateErrorNotifier.value = "Only today's date (${DateTimeConversion.formatDateString(today.toString())}) is allowed";
        } else {
            dateErrorNotifier.value = null;
        }

        // Time check
        if (selected.isAfter(validationNow)) {
            timeErrorNotifier.value = "Future time is not allowed. Please select a past or current time.";
        } else if (!isCheckOut && outTime != null && selected.isBefore(outTime.toLocal())) {
            timeErrorNotifier.value = "Check-in time cannot be before check-out time (${DateFormat('hh:mm a').format(outTime.toLocal())})";
        } else {
            timeErrorNotifier.value = null;
        }
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.cardBackgroundColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              actionText,
              style: AppTextStyle.mediumHeader.copyWith(color: AppColors.white),
            ),
            IconButton(
              onPressed: () => Navigator.pop(context),
              icon: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.close,
                  color: AppColors.white,
                  size: 20,
                ),
              ),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: "Date ",
                    style: AppTextStyle.hintStyle.copyWith(
                      color: AppColors.textGreyColor,
                      fontSize: 16,
                    ),
                  ),
                  TextSpan(
                    text: "*",
                    style: AppTextStyle.hintStyle.copyWith(
                      color: AppColors.redColorDark,
                      fontSize: 19,
                    ),
                  ),
                ],
              ),
            ),
            6.height,
            ValueListenableBuilder<String?>(
              valueListenable: dateErrorNotifier,
              builder: (context, dateError, _) {
                return TextFormField(
                  controller: dateController,
                  readOnly: true,
                  style: AppTextStyle.mediumNormalText.copyWith(
                    color: AppColors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                  decoration: InputDecoration(
                    errorText: dateError,
                    errorMaxLines: 2,
                    errorStyle: const TextStyle(color: AppColors.redColorDark),
                    suffixIcon: const Icon(Icons.calendar_today, color: AppColors.textGreyColor),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: AppColors.textGreyColor.withOpacity(0.4), width: 1.5),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Color(0xFFCDDC39), width: 1.5),
                    ),
                    errorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: AppColors.redColorDark, width: 1.5),
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: AppColors.redColorDark, width: 1.5),
                    ),
                  ),
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: today,
                      firstDate: today,
                      lastDate: today,
                      builder: (BuildContext context, Widget? child) {
                        return Theme(
                          data: ThemeData.dark().copyWith(
                            colorScheme: const ColorScheme.dark(
                              primary: Color(0xFFCDDC39),
                              surface: AppColors.bottomBarBackColor,
                              onSurface: Colors.white,
                              onPrimary: Colors.black,
                            ),
                            dialogTheme: const DialogThemeData(
                              backgroundColor: Color(0xFF263238),
                            ),
                            textButtonTheme: TextButtonThemeData(
                              style: TextButton.styleFrom(
                                foregroundColor: Color(0xFFCDDC39),
                              ),
                            ),
                          ),
                          child: child!,
                        );
                      },
                    );
                    if (date != null) {
                      final currentSelect = selectedDateTimeNotifier.value;
                      final updated = DateTime(
                        date.year,
                        date.month,
                        date.day,
                        currentSelect.hour,
                        currentSelect.minute,
                      );
                      selectedDateTimeNotifier.value = updated;
                      dateController.text = DateTimeConversion.formatDateString(date.toString());
                      validateFields(updated);
                    }
                  },
                );
              },
            ),
            8.height,
            RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: "Time ",
                    style: AppTextStyle.hintStyle.copyWith(
                      color: AppColors.textGreyColor,
                      fontSize: 16,
                    ),
                  ),
                  TextSpan(
                    text: "*",
                    style: AppTextStyle.hintStyle.copyWith(
                      color: AppColors.redColorDark,
                      fontSize: 19,
                    ),
                  ),
                ],
              ),
            ),
            8.height,
            ValueListenableBuilder<String?>(
              valueListenable: timeErrorNotifier,
              builder: (context, timeError, _) {
                return TextFormField(
                  controller: timeController,
                  readOnly: true,
                  style: AppTextStyle.mediumNormalText.copyWith(
                    color: AppColors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                  decoration: InputDecoration(
                    errorText: timeError,
                    errorMaxLines: 2,
                    errorStyle: const TextStyle(color: AppColors.redColorDark),
                    suffixIcon: const Icon(Icons.access_time, color: AppColors.textGreyColor),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: AppColors.textGreyColor.withOpacity(0.4), width: 1.5),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Color(0xFFCDDC39), width: 1.5),
                    ),
                    errorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: AppColors.redColorDark, width: 1.5),
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: AppColors.redColorDark, width: 1.5),
                    ),
                  ),
                  onTap: () async {
                    final time = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.fromDateTime(selectedDateTimeNotifier.value),
                      builder: (BuildContext context, Widget? child) {
                        return Theme(
                          data: ThemeData.dark().copyWith(
                            colorScheme: const ColorScheme.dark(
                              primary: Color(0xFFCDDC39),
                              surface: AppColors.cardBackgroundColor,
                              onSurface: Colors.white,
                              onPrimary: Colors.black,
                            ),
                            timePickerTheme: TimePickerThemeData(
                              backgroundColor: AppColors.cardBackgroundColor,
                              hourMinuteShape: const RoundedRectangleBorder(
                                borderRadius: BorderRadius.all(Radius.circular(12)),
                              ),
                              dayPeriodBorderSide: const BorderSide(color: Colors.white),
                              dayPeriodShape: const RoundedRectangleBorder(
                                borderRadius: BorderRadius.all(Radius.circular(8)),
                              ),
                              dayPeriodColor: MaterialStateColor.resolveWith((states) => 
                                states.contains(MaterialState.selected) 
                                  ? const Color(0xFFCDDC39) 
                                  : Colors.white.withOpacity(0.1)
                              ),
                              dayPeriodTextColor: MaterialStateColor.resolveWith((states) => 
                                states.contains(MaterialState.selected) 
                                  ? Colors.black 
                                  : Colors.white
                              ),
                              dialHandColor: const Color(0xFFCDDC39),
                              dialBackgroundColor: Colors.white.withOpacity(0.1),
                              hourMinuteColor: MaterialStateColor.resolveWith((states) => 
                                states.contains(MaterialState.selected) 
                                  ? const Color(0xFFCDDC39) 
                                  : Colors.white.withOpacity(0.1)
                              ),
                              hourMinuteTextColor: MaterialStateColor.resolveWith((states) => 
                                states.contains(MaterialState.selected) 
                                  ? Colors.black 
                                  : Colors.white
                              ),
                              entryModeIconColor: const Color(0xFFCDDC39),
                            ),
                            textButtonTheme: TextButtonThemeData(
                              style: TextButton.styleFrom(
                                foregroundColor: const Color(0xFFCDDC39),
                              ),
                            ),
                          ),
                          child: child!,
                        );
                      },
                    );
                    if (time != null) {
                      final currentSelect = selectedDateTimeNotifier.value;
                      final updated = DateTime(
                        currentSelect.year,
                        currentSelect.month,
                        currentSelect.day,
                        time.hour,
                        time.minute,
                      );
                      selectedDateTimeNotifier.value = updated;
                      timeController.text = DateFormat('hh:mm a').format(updated);
                      validateFields(updated);
                    }
                  },
                );
              },
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.parentBgColor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () async {
              validateFields(selectedDateTimeNotifier.value);
              
              if (timeErrorNotifier.value != null || dateErrorNotifier.value != null) {
                String fullErrorMessage = "";
                if (dateErrorNotifier.value != null) fullErrorMessage += "${dateErrorNotifier.value}\n";
                if (timeErrorNotifier.value != null) fullErrorMessage += timeErrorNotifier.value!;
                
                Get.snackbar(
                  "Validation Error",
                  fullErrorMessage.trim(),
                  backgroundColor: Colors.red.withOpacity(0.8),
                  colorText: Colors.white,
                  snackPosition: SnackPosition.BOTTOM,
                  duration: const Duration(seconds: 4),
                );
                return;
              }

              final selectedDateTime = selectedDateTimeNotifier.value;
              Map<String, dynamic> data = {
                'action': isCheckOut ? 'hostel_out' : 'hostel_in',
                'date': selectedDateTime.toUtc().toIso8601String(),
                'time': selectedDateTime.toUtc().toIso8601String(),
              };
              final success = await gatepassRequestController.updateGatepassStatus(
                gatepassId: gatepassId,
                data: data,
              );
              if (success && context.mounted) {
                Navigator.pop(context);
              }
            },
            child: Text(actionText, style: const TextStyle(color: AppColors.white)),
          ),
        ],
      ),
    );
  }
}