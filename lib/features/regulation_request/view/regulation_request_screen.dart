import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/hc_normal_appbar_widget.dart';
import '../../leave_request/widget/comment_bottom_sheet_widget.dart';
import '../../shimmer/leave_request_shimmer_lodder.dart';
import '../controller/regulation_controller.dart';
import '../widget/regulation_widget.dart';

class RegulationRequestScreen extends StatelessWidget {
  const RegulationRequestScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final RegulationController controller = Get.find<RegulationController>();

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
                  id: controller.regulationRequestShimmerKey,
                  builder: (controller) {
                    if (controller.isLoading) {
                      return SizedBox(
                        height: MediaQuery.of(context).size.height * 0.7,
                        child: const LeaveRequestShimmerLoader(),
                      );
                    }

                    final requests = controller
                        .regulationResponseData?.regularizationRequest;

                    if (requests == null || requests.isEmpty) {
                      return Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              size: 50,
                              Icons.history_outlined,
                              color: AppColors.textGreyColor,
                            ),
                            Center(
                              child: Text(
                                "No regularization requests available",
                                style: AppTextStyle.mediumNormalText.copyWith(
                                    color: AppColors.textGreyColor,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500),
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    return Expanded(
                      child: ListView.builder(
                        padding: EdgeInsets.zero,
                        physics: const BouncingScrollPhysics(),
                        itemCount: requests.length,
                        itemBuilder: (context, index) {
                          final request = requests[index];

                          // Format dates for display
                          final date = request.date != null
                              ? DateFormat('dd/MM/yyyy').format(request.date!)
                              : "N/A";

                          final inTime = request.inTime != null
                              ? DateFormat('HH:mm').format(request.inTime!)
                              : "N/A";

                          final outTime = request.outTime != null
                              ? DateFormat('HH:mm').format(request.outTime!)
                              : "N/A";

                          final isApproved =
                              request.status?.toLowerCase() == "approved";
                          final isPending =
                              request.status?.toLowerCase() == "pending";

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
                              onApprove: isPending
                                  ? () {
                                      AddReasonSheet.showCommentSheet(
                                        addCallBack: (value) async {
                                          if (value != null &&
                                              value.isNotEmpty) {
                                            controller
                                                .updateRegulizationRequest(
                                                    request.id, "approved",
                                                    reason: value);
                                          }
                                        },
                                      );
                                    }
                                  : null,
                              onReject: isPending
                                  ? () {
                                      AddReasonSheet.showCommentSheet(
                                        addCallBack: (value) async {
                                          if (value != null &&
                                              value.isNotEmpty) {
                                            controller
                                                .updateRegulizationRequest(
                                                    request.id, "rejected",
                                                    reason: value);
                                          }
                                        },
                                      );                                    }
                                  : null,
                            ),
                          );
                        },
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
