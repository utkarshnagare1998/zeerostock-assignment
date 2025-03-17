import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/hc_normal_appbar_widget.dart';
import '../../leave_request/widget/leave_request_container_widget.dart';
import '../../shimmer/leave_request_shimmer_lodder.dart';
import '../controller/leave_request_controller.dart';

class LeaveRequest extends StatelessWidget {
  const LeaveRequest({super.key});

  @override
  Widget build(BuildContext context) {
    final LeaveRequestController leaveRequestController =
        Get.find<LeaveRequestController>();

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: Stack(
        children: [
          const Column(
            children: [
              BackgroundImageWidget(
                mobileHeightFactor: 0.15,
                webHeight: 0.2,
                imagePath: AppImages.backgroundStyleImage,
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(top: 20, left: 20, right: 20),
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
                  id: leaveRequestController.leaveRequestShimmerKey,
                  builder: (controller) {
                    return controller.isLoading
                        ? SizedBox(
                            height: MediaQuery.of(context).size.height * 0.7,
                            child: const LeaveRequestShimmerLoader(),
                          )
                        : Expanded(
                            child: ListView.builder(
                              padding: EdgeInsets.zero,
                              physics: const BouncingScrollPhysics(),
                              itemCount: 10,
                              itemBuilder: (context, index) {
                                return LeaveRequestContainerWidget(
                                  name: "Abhay Roham",
                                  leaveType: "Casual Leave",
                                  fromDate: "12/03/2025",
                                  toDate: "12/05/2025",
                                  reason:
                                      "My bike was punctured so I was late.",
                                  showApprovalButtons: index % 2 == 0,
                                  isApproved: index % 2 != 0,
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
