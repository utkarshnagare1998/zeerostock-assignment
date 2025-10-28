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
import '../../leave_request/widget/comment_bottom_sheet_widget.dart';
import '../controller/regulation_controller.dart';
import '../widget/regulation_widget.dart';
import '../model/regulation_request_response_model.dart';

class RegulationRequestScreen extends StatefulWidget {
  const RegulationRequestScreen({super.key});

  @override
  State<RegulationRequestScreen> createState() =>
      _RegulationRequestScreenState();
}

class _RegulationRequestScreenState extends State<RegulationRequestScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final RegulationController controller = Get.find<RegulationController>();
  final BottomNavBarController bottomNavController =
      Get.find<BottomNavBarController>();

  @override
  void initState() {
    super.initState();

    _tabController = TabController(length: 2, vsync: this);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.selectedType = 'regularization';
      controller.getAllRegulizationRequest(
        page: 1,
        pageSize: controller.pageSize,
        reset: true,
      );
    });
    _tabController.addListener(() async {
      if (_tabController.indexIsChanging) return;

      if (_tabController.index == 0) {
        controller.selectedType = 'regularization';
        await controller.getAllRegulizationRequest(
          page: 1,
          pageSize: controller.pageSize,
          reset: true,
        );
      } else {
        controller.selectedType = 'comp-off';
        await controller.getAllComOffRequest(
          page: 1,
          pageSize: controller.pageSize,
          reset: true,
        );
      }
    });
  }

  String? _getTotalHours(RegularizationRequest request) {
    
    try {
      final logs = request.logs;  
      if (logs != null && logs is List && logs.isNotEmpty) {
        for (var log in logs) {
          
          if (log is Map) {
            if (log.containsKey('total_hours')) {
              String totalHours = log['total_hours'].toString();       
              final parts = totalHours.split(':');
              if (parts.length >= 2) {
                String formatted = '${parts[0].padLeft(2, '0')}:${parts[1].padLeft(2, '0')}';
                return formatted;
              }
              return totalHours;
            }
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
            String formatted = '${parts[0].padLeft(2, '0')}:${parts[1].padLeft(2, '0')}';
            return formatted;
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
    final double screenHeight = MediaQuery.of(context).size.height;
    final double headerHeight = screenHeight * 0.17;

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
                HcNormalAppbarWidget(title: 'Regularization'),
                SizedBox(height: headerHeight - 20),
                Container(
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.cardBackgroundColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.white.withOpacity(0.15),
                    ),
                  ),
                  child: TabBar(
                    controller: _tabController,
                    indicatorSize: TabBarIndicatorSize.tab,
                    indicator: BoxDecoration(
                      color: AppColors.parentBgColor,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    labelColor: AppColors.white,
                    unselectedLabelColor: AppColors.white.withOpacity(0.75),
                    labelStyle:
                        AppTextStyle.mediumHeader.copyWith(fontSize: 13),
                    unselectedLabelStyle:
                        AppTextStyle.mediumHeader.copyWith(fontSize: 13),
                    dividerColor: Colors.transparent,
                    overlayColor:
                        const MaterialStatePropertyAll(Colors.transparent),
                    tabs: const [
                      Tab(text: 'Regularization'),
                      Tab(text: 'Compensatory Off'),
                    ],
                  ),
                ),
                12.height,
                Text(
                  "REQUESTS (PENDING)",
                  style: AppTextStyle.mediumHeader.copyWith(
                    fontSize: 15,
                    color: AppColors.white,
                  ),
                ),
                10.height,
                Expanded(
                  child: GetBuilder<RegulationController>(
                    id: RegulationController.uiUpdate,
                    builder: (_) {
                      if (controller.isLoading) {
                        return const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.parentBgColor,
                          ),
                        );
                      }

                      final allRequests = controller.selectedType == 'regularization'
                          ? controller.allregularizationrequests
                          : controller.allcompensatoryOffRequests;

                      if (allRequests.isEmpty) {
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
                          if (controller.selectedType == 'regularization') {
                            await controller.getAllRegulizationRequest(
                              page: 1,
                              pageSize: controller.pageSize,
                              reset: true,
                            );
                          } else {
                            await controller.getAllComOffRequest(
                              page: 1,
                              pageSize: controller.pageSize,
                              reset: true,
                            );
                          }
                        },
                        child: PaginationWidget(
                          totalRecords: totalRecords,
                          itemCount: allRequests.length,
                          fetchData: (page, limit) async {
                            if (controller.selectedType == 'regularization') {
                              await controller.fetchRegularizationRequests(page, limit);
                            } else {
                              await controller.fetchComOffRequests(page, limit);
                            }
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
                          noResultFound: const DataNotFoundButtonWidget(),
                          itemBuilder: (context, index) {
                            if (controller.selectedType == 'regularization') {
                              final request = controller.allregularizationrequests[index];                         
                              final date = request.date != null
                                  ? DateTimeConversion.formatBackendDateWithIST(
                                      request.date.toString())
                                  : "-";

                              DateTime? inUtc = request.inTime;
                              DateTime? outUtc = request.outTime;
                              const istOffset = Duration(hours: 5, minutes: 30);

                              final inTime = inUtc != null
                                  ? DateFormat('hh:mm a').format(
                                      (inUtc.isUtc ? inUtc : inUtc.toUtc())
                                          .add(istOffset))
                                  : "-";

                              final outTime = outUtc != null
                                  ? DateFormat('hh:mm a').format(
                                      (outUtc.isUtc ? outUtc : outUtc.toUtc())
                                          .add(istOffset))
                                  : "-";

                              final isApproved = request.status?.toLowerCase() == "approved";
                              final isPending = request.status?.toLowerCase() == "pending";

                              final canApprove = bottomNavController
                                  .hasPermissionAction('RR', 'Approve');
                              final canReject = bottomNavController
                                  .hasPermissionAction('RR', 'Reject');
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
                                  date: date,
                                  inTime: inTime,
                                  outTime: outTime,
                                  showInAndOutTime: true,
                                  reason: request.reason ?? "No reason provided",
                                  isApproved: isApproved,
                                  totalHours: totalHours,
                                  shiftTotalTime: shiftTotalTime,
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
                                                await controller.updateRegulizationRequest(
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
                            } else {
                              final request = controller.allcompensatoryOffRequests[index];
                              
                              final date = request.date != null
                                  ? DateTimeConversion.formatBackendDateWithIST(
                                      request.date.toString())
                                  : "-";

                              final isApproved = request.status?.toLowerCase() == "approved";
                              final isPending = request.status?.toLowerCase() == "pending";

                              final isExpanded = controller.isCardExpanded(index);

                              return Padding(
                                padding: const EdgeInsets.only(bottom: 15.0),
                                child: RegulationWidget(
                                  isExpanded: isExpanded,
                                  onToggle: () => controller.toggleCardExpansion(index),
                                  index: index,
                                  employeeName: request.user?.name ?? "Unknown Employee",
                                  date: date,
                                  inTime: "-",
                                  outTime: "-",
                                  showInAndOutTime: false,
                                  reason: request.reason ?? "No reason provided",
                                  isApproved: isApproved,
                                  totalHours: null,
                                  shiftTotalTime: null,
                                  onApprove: (isPending)
                                      ? () async {
                                          await controller.updateComOffRequest(
                                            request.id,
                                            "approved",
                                            reason: "",
                                          );
                                        }
                                      : null,
                                  onReject: (isPending)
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
                            }
                          },
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}