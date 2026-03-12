import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:async';
import 'package:office_book_app/features/hostel/getpass/controller/gatepass_draggable_fab_controller.dart';
import 'package:office_book_app/features/hostel/getpass/widgets/gatepass_draggable_filter_fab.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:get_storage/get_storage.dart';
import '../../../../utils/constants/local_storage_key_strings.dart';
import '../../../../utils/networks/toast_services/toast_services.dart';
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
          FocusScope.of(context).unfocus();
          setState(() => _isManualClear = true);
          searchController.clear();
          gatepassRequestController.clearSearch();
          gatepassRequestController.update(['search_clear_icon']);
          gatepassRequestController.resetFilterToDefault();
          setState(() => _isManualClear = false);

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

  bool _isManualClear = false;

  void _handleSearch(String value) {
    if (_isManualClear) return;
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
                    unselectedLabelColor: AppColors.white.withValues(alpha:0.75),
                  labelStyle: AppTextStyle.mediumHeader.copyWith(fontSize: 13),
                  unselectedLabelStyle: AppTextStyle.mediumHeader.copyWith(fontSize: 13),
                    dividerColor: Colors.transparent,
                    overlayColor: const MaterialStatePropertyAll(Colors.transparent),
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
              20.height,
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.cardBackgroundColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.white.withValues(alpha:0.2),
                    ),
                  ),
                  child: TextFormField(
                    controller: searchController,
                    style: const TextStyle(color: Colors.white),
                    textInputAction: TextInputAction.search,
                    onChanged: (value) {
                      gatepassRequestController.update(['search_clear_icon']);
                      if (_debounce?.isActive ?? false) _debounce!.cancel();
                      _debounce = Timer(const Duration(milliseconds: 500), () {
                        _handleSearch(value);
                      });
                    },
                    decoration: InputDecoration(
                      hintText: 'Search gatepass',
                      hintStyle: TextStyle(
                        color: AppColors.white.withValues(alpha:0.5),
                      ),
                      prefixIcon: Icon(
                        Icons.search,
                        color: AppColors.white.withValues(alpha:0.5),
                      ),
                      suffixIcon: GetBuilder<GatepassRequestController>(
                        id: 'search_clear_icon',
                        builder: (controller) {
                          return searchController.text.isNotEmpty
                              ? GestureDetector(
                                  onTap: () {
                                    searchController.clear();
                                    _handleSearch("");
                                    gatepassRequestController
                                        .update(['search_clear_icon']);
                                  },
                                  child: Icon(
                                    Icons.clear,
                                    color: AppColors.white.withValues(alpha:0.5),
                                    size: 20,
                                  ),
                                )
                              : const SizedBox.shrink();
                        },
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
              noResultFound: const SingleChildScrollView(
                  child: DataNotFoundButtonWidget(
                title: 'No Gatepass Available',
                des: '',
                buttonActive: false,
              )),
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

                final bool canCheckInOut = bottomNavController
                    .hasPermissionAction('VAGA', 'check_in_out');
                final bool isPaid = request.paidStatus ?? false;
                final bool isFineCancelled = request.fineCancelReason != null &&
                    request.fineCancelReason!.isNotEmpty;

                return GatepassRequestContainerWidget(
                  onTap: () {
                    if (request.gatepassId != null) {
                      if (!Get.isRegistered<GatepassController>()) {
                        Get.put(GatepassController());
                      }

          Navigator.of(context)
                          .push(
                        MaterialPageRoute(
                          builder: (context) => GatepassWorkflowScreen(
                            gatepassId: request.gatepassId.toString(),
                            isEditable: true,
                            userName:
                                "${request.gatepassUser?.firstName ?? ''} ${request.gatepassUser?.lastName ?? ''}"
                                    .trim(),
                            reason: request.reason,
                          ),
                        ),
                      )
                          .then((_) {
                        gatepassRequestController.refreshGatepassRequests();
                      });
                    }
                  },
                  firstname: request.gatepassUser?.firstName ?? "Unknown User",
                  lastname: request.gatepassUser?.lastName ?? "Unknown User",
                  reason: request.reason ?? "No reason provided",
                  status: (request.status?.toLowerCase() == "approved")
                      ? (request.returnedDate != null
                          ? "in"
                          : (request.outDate != null
                              ? "out"
                              : (request.status ?? "")))
                      : (request.status ?? ""),
                  startDate: startDate,
                  returnDate: returnDate,
                  outDate: outDate,
                  fineCancelReason: request.fineCancelReason?.toString(),
                  returnedDate: returnedDate,
                  fineAmount: request.fineAmount ?? 0,
                  showApprovalButtons: shouldShowButtons,
                  isApproved: isApproved,
                  isRejected: isRejected,
                  isPaid: request.paidStatus ?? false,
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
                  canShowOut: false,
                  canShowIn: false,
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
                            clientId: GetStorage()
                                    .read(LocalStorageKeyStrings.clientId) ??
                                '',
                            templateId: '',
                            feesDetailsId: '',
                            installmentId: '',
                            academicSessionId: '',
                            amount: (request.fineAmount ?? 0).toDouble(),
                            referenceId: request.gatepassId.toString(),
                            userId: GetStorage().read(
                                    LocalStorageKeyStrings.loggedInUserId) ??
                                '',
                            receivedBy: GetStorage().read(
                                    LocalStorageKeyStrings.loggedInUserId) ??
                                '',
                            returnUrl: '',
                            installment: null,
                            template: null,
                            type: 'hostel',
                            requestedBy: GetStorage().read(
                                    LocalStorageKeyStrings.loggedInUserId) ??
                                '',
                            subtype: 'gatepass',
                            paymentMode: 'upi',
                          ).then((_) {
                            controller.refreshGatepassRequests();
                          });
                        }
                      : null,
                  onCancelFine: (request.fineAmount != null &&
                          request.fineAmount! > 0 &&
                          !isPaid &&
                          !isFineCancelled)
                      ? () => _showCancelFineBottomSheet(
                            context,
                            gatepassId: request.gatepassId.toString(),
                            memberName:
                                "${request.gatepassUser?.firstName ?? ''} ${request.gatepassUser?.lastName ?? ''}",
                            reason: request.reason ?? "N/A",
                            returnDate: returnDate,
                            returnedDate: returnedDate ?? "N/A",
                            fineAmount: request.fineAmount ?? 0,
                          )
                      : null,
                  onDownload: isPaid
                      ? () {
                          String admissionId =
                              request.gatepassRequester.toString();
                          String paymentId = request.hostelPayment?.id ?? "";
                          String clientId = request.clientId.toString();

                          controller.downloadGatepassReceipt(
                            paymentId: paymentId,
                            clientId: clientId,
                            admissionId: admissionId,
                          );
                        }
                      : null,
                  isDownloading: controller.isGatepassDownloading(
                      request.hostelPayment?.id ?? ""),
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
              return const Center(
                  child: SingleChildScrollView(
                      child: DataNotFoundButtonWidget(
                title: 'No In/Out Gatepass Available',
                des: '',
                buttonActive: false,
              )));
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

                final bool isFineCancelled =
                    gatepassRequestController.isFineCancelled(request);
                final bool isPaid = request.paidStatus == true;
                final String displayStatus = request.status;

                final bool canCheckInOut = bottomNavController
                    .hasPermissionAction('VAGA', 'check_in_out');

                return GatepassRequestContainerWidget(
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
                  isPaid: isPaid,
                  familyPhone: request.gatepassUser.userFamilyInformation.isNotEmpty 
                      ? request.gatepassUser.userFamilyInformation[0].phoneNo 
                      : null,
                  onApprove: () {},
                  onReject: () {},
                  canShowOut: canCheckInOut &&
                      isApproved &&
                      (request.startDate != null &&
                          DateTime(
                                  request.startDate.toLocal().year,
                                  request.startDate.toLocal().month,
                                  request.startDate.toLocal().day)
                              .isAtSameMomentAs(DateTime(DateTime.now().year,
                                  DateTime.now().month, DateTime.now().day))) &&
                      request.outTime == null,
                  canShowIn: canCheckInOut &&
                      request.outTime != null &&
                      request.returnedDate == null,
                  isReturnedLate: isReturnedLate,
                  onOut: () => _showStatusUpdateDialog(
                      context, request.gatepassId.toString(), "out",
                      startDate: request.startDate,
                      returnDate: request.returnDate,
                      phoneNo: request.gatepassUser.userFamilyInformation.isNotEmpty ? request.gatepassUser.userFamilyInformation[0].phoneNo : null),
                  onIn: () => _showStatusUpdateDialog(
                      context, request.gatepassId.toString(), "in",
                      outTime: request.outTime,
                      phoneNo: request.gatepassUser.userFamilyInformation.isNotEmpty ? request.gatepassUser.userFamilyInformation[0].phoneNo : null),
                  onDownload: isPaid ? () {
                    String admissionId = request.gatepassId.toString();
                    String paymentId = request.hostelPayment?.id ?? "";
                    String clientId = GetStorage().read(LocalStorageKeyStrings.clientId) ?? "";

                    
                    controller.downloadGatepassReceipt(
                      paymentId: paymentId,
                      clientId: clientId,
                      admissionId: admissionId,
                    );
                  } : null,
                  isDownloading: controller.isGatepassDownloading(
                      request.hostelPayment?.id ?? ""),

                  onPay: (request.fineAmount > 0)
                      ? () {
                          PaymentBottomSheet.show(
                            context: context,
                            clientId: GetStorage()
                                    .read(LocalStorageKeyStrings.clientId) ??
                                '',
                            templateId: '',
                            feesDetailsId: '',
                            installmentId: '',
                            academicSessionId: '',
                            amount: (request.fineAmount).toDouble(),
                            referenceId: request.gatepassId.toString(),
                            userId: GetStorage().read(
                                    LocalStorageKeyStrings.loggedInUserId) ??
                                '',
                            receivedBy: GetStorage().read(
                                    LocalStorageKeyStrings.loggedInUserId) ??
                                '',
                            returnUrl: '',
                            installment: null,
                            template: null,
                            type: 'hostel',
                            requestedBy: GetStorage().read(
                                    LocalStorageKeyStrings.loggedInUserId) ??
                                '',
                            subtype: 'gatepass',
                            paymentMode: 'upi',
                          ).then((_) {
                            controller.fetchAllInOutGatepassRequests();
                          });
                        }
                      : null,
                  onCancelFine:
                      (request.fineAmount > 0 && !isPaid && !isFineCancelled)
                          ? () => _showCancelFineBottomSheet(
                                context,
                                gatepassId: request.gatepassId.toString(),
                                memberName:
                                    "${request.gatepassUser.firstName} ${request.gatepassUser.lastName}",
                                reason: request.reason,
                                returnDate: returnDate,
                                returnedDate: returnedDate ?? "N/A",
                                fineAmount: request.fineAmount,
                              )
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
    final GatepassRequestController controller =
        Get.find<GatepassRequestController>();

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
        'value': 'cancelled',
        'label': 'Cancelled',
        'icon': Icons.block_rounded,
        'color': Colors.grey,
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
      {
        'value': 'paid',
        'label': 'Paid',
        'icon': Icons.account_balance_wallet_rounded,
        'color': Colors.indigo,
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
                            child: const Icon(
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
      {
        'value': 'paid',
        'label': 'Paid',
        'icon': Icons.account_balance_wallet_rounded,
        'color': Colors.indigo,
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
                            child: const Icon(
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
  void _showStatusUpdateDialog(BuildContext context, String gatepassId, String status, {DateTime? startDate, DateTime? returnDate, DateTime? outTime, String? phoneNo}) {
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);

    final ValueNotifier<DateTime> selectedDateTimeNotifier = ValueNotifier(now);
    final ValueNotifier<String?> dateErrorNotifier = ValueNotifier<String?>(null);
    final ValueNotifier<String?> timeErrorNotifier = ValueNotifier<String?>(null);

    final TextEditingController dateController = TextEditingController(text: DateTimeConversion.formatDateString(now.toString()));
    final TextEditingController timeController = TextEditingController(text: DateFormat('hh:mm a').format(now));
    final TextEditingController phoneController = TextEditingController(text: (phoneNo == null || phoneNo.isEmpty || phoneNo == "N/A") ? "" : phoneNo);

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
                  color: Colors.white.withValues(alpha:0.1),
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
                      borderSide: BorderSide(color: AppColors.textGreyColor.withValues(alpha:0.4), width: 1.5),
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
                                foregroundColor:const Color(0xFFCDDC39),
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
                      borderSide: BorderSide(color: AppColors.textGreyColor.withValues(alpha:0.4), width: 1.5),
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
                                  : Colors.white.withValues(alpha:0.1)
                              ),
                              dayPeriodTextColor: MaterialStateColor.resolveWith((states) => 
                                      states.contains(MaterialState.selected)
                                          ? Colors.black
                                  : Colors.white
                              ),
                              dialHandColor: const Color(0xFFCDDC39),
                              dialBackgroundColor: Colors.white.withValues(alpha:0.1),
                              hourMinuteColor: MaterialStateColor.resolveWith((states) => 
                                      states.contains(MaterialState.selected)
                                          ? const Color(0xFFCDDC39)
                                  : Colors.white.withValues(alpha:0.1)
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
             12.height,
              Text(
              "Parent Contact No.",
              style: AppTextStyle.hintStyle.copyWith(
                color: AppColors.textGreyColor,
                fontSize: 16,
              ),
            ),
            6.height,
          TextFormField(
  controller: phoneController,
  readOnly: true,
  enabled: false,
  style: AppTextStyle.mediumNormalText.copyWith(
    color: AppColors.white,
    fontWeight: FontWeight.bold,
    fontSize: 16,
  ),
  decoration: InputDecoration(
    hintText: (phoneController.text.isEmpty || phoneController.text.trim().isEmpty) 
        ? "No number available" 
        : null,
    hintStyle: AppTextStyle.mediumNormalText.copyWith(
      color: AppColors.textGreyColor.withValues(alpha:0.6),
      fontSize: 16,
      fontWeight: FontWeight.normal,
    ),
    suffixIcon: const Icon(Icons.phone, color: AppColors.textGreyColor),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    disabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: AppColors.textGreyColor.withValues(alpha:0.4), width: 1.5),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: AppColors.textGreyColor.withValues(alpha:0.4), width: 1.5),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: Color(0xFFCDDC39), width: 1.5),
    ),
  ),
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
                if (dateErrorNotifier.value != null)
                  fullErrorMessage += "${dateErrorNotifier.value}\n";
                if (timeErrorNotifier.value != null)
                  fullErrorMessage += timeErrorNotifier.value!;

                ToastServices.showToast(
                  title: "Validation Error",
                  message: fullErrorMessage.trim(),
                  backgroundColor: AppColors.errorToastBgColor1,
                  textColor: Colors.white,
                  bubbleColor: AppColors.errorBubbleColor,
                  leadingIcon: AppImages.errorToastIcon,
                );
                return;
              }

              final selectedDateTime = selectedDateTimeNotifier.value;
              Map<String, dynamic> data = {
                'action': isCheckOut ? 'hostel_out' : 'hostel_in',
                'date': selectedDateTime.toUtc().toIso8601String(),
                'time': selectedDateTime.toUtc().toIso8601String(),
              };
              Navigator.pop(context);
              final success =
                  await gatepassRequestController.updateGatepassStatus(
                gatepassId: gatepassId,
                data: data,
              );
              gatepassRequestController.fetchAllInOutGatepassRequests();
            },
            child: Text(actionText,
                style: const TextStyle(color: AppColors.white)),
          ),
        ],
      ),
    );
  }
void _showCancelFineBottomSheet(
  BuildContext context, {
  required String gatepassId,
  required String memberName,
  required String reason,
  required String returnDate,
  required String returnedDate,
  required int fineAmount,
}) {
  final TextEditingController reasonController = TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => StatefulBuilder(
      builder: (context, setModalState) {
        return Container(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).padding.bottom,
             top: MediaQuery.of(context).padding.top,
          ),
          decoration: const BoxDecoration(
            color: AppColors.cardBackgroundColor,
            borderRadius:  BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: SingleChildScrollView(
              child: Form( 
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(bottom: 4.0),
                              child: Text(
                                'Cancel Gatepass Fine',
                                style: AppTextStyle.mediumHeader.copyWith(
                                  color: Colors.white,
                                  fontSize: 18,
                                ),
                              ),
                            ),
                            Text(
                              'Cancel the fine amount for this gatepass.',
                              style: AppTextStyle.mediumNormalText.copyWith(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.cancel, color: Colors.white54),
                        ),
                      ],
                    ),
                    const Divider(color: Colors.white10, height: 32),
                    Text(
                      'Gatepass Details',
                      style: AppTextStyle.mediumHeader.copyWith(
                        color: Colors.white,
                        fontSize: 16,
                      ),
                    ),
                    16.height,
                    _buildDetailRowInfo('Member:', memberName),
                    8.height,
                    _buildDetailRowInfo('Reason:', reason),
                    8.height,
                    _buildDetailRowInfo('Return Date:', returnDate),
                    8.height,
                    _buildDetailRowInfo('Returned Date:', returnedDate),
                    16.height,
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Fine Amount:',
                          style: AppTextStyle.mediumHeader.copyWith(
                            color: Colors.white,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          '₹$fineAmount',
                          style: AppTextStyle.mediumHeader.copyWith(
                            color: Colors.redAccent,
                            fontSize: 18,
                          ),
                        ),
                      ],
                    ),
                    24.height,
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: "Cancellation Reason ",
                            style: AppTextStyle.mediumNormalText.copyWith(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                          ),
                          const TextSpan(
                            text: "*",
                            style: TextStyle(color: Colors.redAccent),
                          ),
                        ],
                      ),
                    ),
                    8.height,
                    TextFormField(
                      controller: reasonController,
                      maxLines: 4,
                      style: const TextStyle(color: Colors.white),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please provide a cancellation reason';
                        }
                        return null;
                      },
                      decoration: InputDecoration(
                        hintText: 'Enter reason for cancelling the fine...',
                        hintStyle: const TextStyle(color: Colors.white38),
                        filled: true,
                        fillColor: Colors.white.withValues(alpha:0.05),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: Colors.white12),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: Colors.white10),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: Colors.white30),
                        ),
                        errorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: Colors.redAccent),
                        ),
                        focusedErrorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: Colors.redAccent),
                        ),
                      ),
                    ),
                    24.height,
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () async {
                              // Validate the form
                              if (formKey.currentState!.validate()) {
                                final cancelReason = reasonController.text.trim();
                                
                                final success = await gatepassRequestController.fineCancel(
                                  gatepassId: gatepassId,
                                  reason: cancelReason,
                                );

                                if (success && context.mounted) {
                                  Navigator.pop(context);
                                }
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.parentBgColor,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              'Cancel Fine',
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ),
                        16.width,
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(context),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              side: const BorderSide(color: Colors.white24),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              'Cancel',
                              style: TextStyle(color: Colors.white70),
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
        );
      }
    ),
  );
}

  Widget _buildDetailRowInfo(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: AppTextStyle.mediumNormalText.copyWith(
                color: Colors.white54,
                fontSize: 14,
              ),
            ),
          ),
          8.width,
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: AppTextStyle.mediumNormalText.copyWith(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
              maxLines: 4,
              overflow: TextOverflow.visible,
            ),
          ),
        ],
      ),
    );
  }
}
