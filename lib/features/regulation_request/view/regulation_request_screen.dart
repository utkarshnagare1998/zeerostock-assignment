import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/pagination/pagination_widget.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/data_not_found/data_not_found_button_widget.dart';
import '../../../utils/widgets/hc_normal_appbar_widget.dart';
import '../../../features/bottom_nav_bar/bottom_nav_bar_controller.dart'; // Add this import
import '../../leave_request/widget/comment_bottom_sheet_widget.dart';
import '../../shimmer/leave_request_shimmer_lodder.dart';
import '../controller/regulation_controller.dart';
import '../widget/regulation_widget.dart';

class RegulationRequestScreen extends StatelessWidget {
  const RegulationRequestScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final RegulationController controller = Get.find<RegulationController>();
    final BottomNavBarController bottomNavController =
        Get.find<BottomNavBarController>();

    // Call API once when screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.getAllRegulizationRequest(
          page: 1, pageSize: controller.pageSize);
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
          Padding(
            padding: const EdgeInsets.only(top: 20, left: 20, right: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HcNormalAppbarWidget(title: 'Regularization'),
                20.height,
                Text(
                  "REQUESTS",
                  style: AppTextStyle.mediumHeader.copyWith(
                    fontSize: 15,
                    color: AppColors.white,
                  ),
                ),
                20.height,
                GetBuilder<RegulationController>(
                  id: controller.uiUpdate,
                  builder: (controller) {
                    final requests = controller
                        .regulationResponseData?.regularizationRequest;

                    if (requests == null || requests.isEmpty) {
                      return const Expanded(
                        child: DataNotFoundButtonWidget(),
                      );
                    }
                    final totalrecords = controller.totalRequests;
                    final allrequests = controller.allregularizationrequests;

                    return Expanded(
                      child: RefreshIndicator(
                        color: AppColors.parentBgColor,
                        backgroundColor: AppColors.cardBackgroundColor,
                        onRefresh: () async {
                          await controller.getAllRegulizationRequest(
                              page: 1, pageSize: controller.pageSize);
                        },
                        
                        child: PaginationWidget(
                          totalRecords: totalrecords,
                          itemCount: allrequests.length,
                          fetchData: controller.fetchRegularizationRequests,
                          itemBuilder: (context, index) {
                            final request = allrequests[index];
                            final date = request.date != null
                                ? DateFormat('dd/MM/yyyy').format(request.date!)
                                : "--";

                            final inTime = request.inTime != null
                                ? DateFormat('HH:mm')
                                    .format(request.inTime!.toLocal())
                                : "--";

                            final outTime = request.outTime != null
                                ? DateFormat('HH:mm')
                                    .format(request.outTime!.toLocal())
                                : "--";

                            final isApproved =
                                request.status?.toLowerCase() == "approved";
                            final isPending =
                                request.status?.toLowerCase() == "pending";

                            // Check permissions for approve/reject actions
                            final bool canApprove = bottomNavController
                                .hasPermissionAction('RR', 'Approve');
                            final bool canReject = bottomNavController
                                .hasPermissionAction('RR', 'Reject');

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 15.0),
                              child: RegulationWidget(
                                employeeName:
                                    request.reason ?? "Unknown Employee",
                                status: request.status?.capitalize ?? "Unknown",
                                date: date,
                                inTime: inTime,
                                outTime: outTime,
                                reason: request.reason ?? "No reason provided",
                                isApproved: isApproved,
                                onApprove: (isPending && canApprove)
                                    ? () {
                                        AddReasonSheet.showCommentSheet(
                                          addCallBack: (value) async {
                                            if (value != null &&
                                                value.isNotEmpty) {
                                              await controller
                                                  .updateRegulizationRequest(
                                                      request.id, "approved",
                                                      reason: value);
                                            }
                                          },
                                        );
                                      }
                                    : null,
                                onReject: (isPending && canReject)
                                    ? () {
                                        AddReasonSheet.showCommentSheet(
                                          addCallBack: (value) async {
                                            if (value != null &&
                                                value.isNotEmpty) {
                                              await controller
                                                  .updateRegulizationRequest(
                                                      request.id, "rejected",
                                                      reason: value);
                                            }
                                          },
                                        );
                                      }
                                    : null,
                              ),
                            );
                          },
                          noResultFound: const DataNotFoundButtonWidget(),
                          shimmer: const Center(
                            child: CircularProgressIndicator(
                              color: AppColors.parentBgColor,
                            ),
                          ),
                        ),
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
