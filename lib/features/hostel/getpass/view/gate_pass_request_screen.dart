import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/constants/app_images.dart';
import '../../../../utils/date_conversion.dart';
import '../../../../utils/themes/app_text_style.dart';
import '../../../../utils/widgets/backgourn_image_widget.dart';
import '../../../../utils/widgets/data_not_found/data_not_found_button_widget.dart';
import '../../../../utils/widgets/hc_normal_appbar_widget.dart';
import '../../../../features/bottom_nav_bar/bottom_nav_bar_controller.dart';
import '../../../leave_request/widget/comment_bottom_sheet_widget.dart';
import '../../../shimmer/leave_request_shimmer_lodder.dart';
import '../controller/gatepass_request_controller.dart';
import '../widgets/gatepass_request_widget.dart';


class GatePassRequestScreen extends StatelessWidget {
  const GatePassRequestScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final GatepassRequestController gatepassRequestController =
        Get.find<GatepassRequestController>();
    final BottomNavBarController bottomNavController = Get.find<BottomNavBarController>();
        
    WidgetsBinding.instance.addPostFrameCallback((_) {
      gatepassRequestController.getAllGatepassRequest();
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
                    onRefresh: () async {
                      await gatepassRequestController.getAllGatepassRequest();
                    },
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        HcNormalAppbarWidget(title: 'Gatepass Requests'),
                        20.height,
                        Text(
                          "REQUESTS",
                          style: AppTextStyle.mediumHeader.copyWith(
                            fontSize: 15,
                            color: AppColors.white,
                          ),
                        ),
                        20.height,
                        GetBuilder<GatepassRequestController>(
                          id: gatepassRequestController.gatepassRequestWidgetKey,
                          builder: (controller) {
                            if (controller.isLoading) {
                              return SizedBox(
                                height: MediaQuery.of(context).size.height * 0.7,
                                child: const LeaveRequestShimmerLoader(),
                              );
                            }
                            final gatepassRequests =
                                controller.gatepassRequestResponse?.gatepass;
                    
                            if (gatepassRequests == null || gatepassRequests.isEmpty) {
                              return const Expanded(
                                child: DataNotFoundButtonWidget(),
                              );
                            }
                    
                            return Expanded(
                              child: ListView.builder(
                                padding: EdgeInsets.zero,
                                physics: const BouncingScrollPhysics(),
                                itemCount: gatepassRequests.length,
                                itemBuilder: (context, index) {
                                  final request = gatepassRequests[index];
                                  final startDate = request.startDate != null
                                      ? DateTimeConversion.formatDateString(request.startDate.toString())
                                      : "N/A";
                                  final returnDate = request.returnDate != null
                                      ? DateTimeConversion.formatDateString(request.returnDate.toString())
                                      : "N/A";
                                  
                                  final returnedDate = request.returnedDate != null
                                      ? DateTimeConversion.formatDateString(request.returnedDate.toString())
                                      : null;
                    
                                  // final String fullName = [
                                  //   request.gatepassUser?.firstName ?? "",
                                  //   request.gatepassUser?.lastName ?? ""
                                  // ].where((name) => name.isNotEmpty).join(" ");
                    
                                  final bool isApproved =
                                      request.status?.toLowerCase() == "approved";
                                  
                                  final bool isRejected =
                                      request.status?.toLowerCase() == "rejected";
                    
                                  final bool showApprovalButtons =
                                      request.status?.toLowerCase() == "pending";
                                  
                                  // Check permissions for gatepass approval actions
                                  // Using GRA (Gatepass Request Approvals) permission code
                                  final bool canApprove = bottomNavController.hasPermissionAction('GRA', 'create') ||
                                                         bottomNavController.hasPermissionAction('GRA', 'read');
                                  
                                  final bool canReject = bottomNavController.hasPermissionAction('GRA', 'create') ||
                                                        bottomNavController.hasPermissionAction('GRA', 'read');
                    
                                  return GatepassRequestContainerWidget(
                                    firstname: request.gatepassUser?.firstName ?? "Unknown User",
                                    lastname: request.gatepassUser?.lastName ?? "Unknown User",
                                    reason: request.reason ?? "No reason provided",
                                    status: request.status ?? "",
                                    startDate: startDate,
                                    returnDate: returnDate,
                                    returnedDate: returnedDate,
                                    fineAmount: request.fineAmount ?? 0,
                                    showApprovalButtons: showApprovalButtons && (canApprove || canReject),
                                    isApproved: isApproved,
                                    isRejected: isRejected,
                                    onApprove: canApprove 
                                        ? () => controller.approveGatepass(request.gatepassApprovalId.toString(), "approved")
                                        : () {},
                                    onReject: canReject 
                                        ? () {
                                            AddReasonSheet.showCommentSheet(
                                              addCallBack: (value) async {
                                                if (value != null && value.isNotEmpty) {
                                                  controller.approveGatepass(
                                                      request.gatepassApprovalId.toString(), "rejected",
                                                      reason: value);
                                                }
                                              },
                                            );
                                          }
                                        : () {}, // Empty function if no permission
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