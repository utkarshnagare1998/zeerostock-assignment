import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/hc_normal_appbar_widget.dart';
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
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 15.0),
                                  child: RegulationWidget(
                                    employeeName: "Abhay Roham",
                                    status:
                                        index % 2 == 0 ? "Pending" : "Approve",
                                    date: "12/03/2025",
                                    inTime: "10:10",
                                    outTime: "10:30",
                                    reason:
                                        "My bike was punctured so I was late.",
                                    isApproved: index % 2 != 0,
                                    onApprove: () {},
                                    onReject: () {},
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
