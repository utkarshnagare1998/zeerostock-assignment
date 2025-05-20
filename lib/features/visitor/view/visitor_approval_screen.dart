import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:office_book_app/features/visitor/controller/visitor_controller.dart';
import 'package:office_book_app/utils/date_conversion.dart';
import 'package:office_book_app/utils/widgets/data_not_found/data_not_found_button_widget.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/background_profile_widget.dart';
import '../widget/visitor_approval_widget.dart';

class VisitorApprovalScreen extends StatelessWidget {
  VisitorApprovalScreen({super.key, required this.visitorId});
  final String visitorId;
  final VisitorController visitorController = Get.find<VisitorController>();

  @override
  Widget build(BuildContext context) {
    LoggerService.log("visitor id : $visitorId");
    // Call API when the screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      visitorController.getAllVisitorsById(visitorId);
    });

    // ignore: deprecated_member_use
    return WillPopScope(
      onWillPop: () async {
        visitorController.getAllVisitors(); 
        return true; 
      },
      child: Scaffold(
        body: GetBuilder<VisitorController>(
          id: visitorController.visitorUiApproveChangeKey,
          builder: (controller) {
            return BackgroundProfileWidget(
              headerWidget: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        InkWell(
                          onTap: () {
                            visitorController
                                .getAllVisitors(); // refresh previous screen
                            context.pop(); // Go back
                          },
                          child: SvgPicture.asset(
                            AppImages.backArrowIosIcon,
                            height: 20,
                            width: 20,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              backgroundImageUrl: controller.isLoading
                  ? "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSAzBE_P3rPclK8gJnC-y1Mq7kNOvyL8yUHlg&s"
                  : _isValidImageUrl(
                          controller.visitorResponseDataById?.visitor?.profile)
                      ? controller.visitorResponseDataById?.visitor?.profile ??
                          ""
                      : "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSAzBE_P3rPclK8gJnC-y1Mq7kNOvyL8yUHlg&s",
              bodyWidget: controller.isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                      color: AppColors.parentBgColor,
                    ))
                  : controller.visitorResponseDataById?.visitor == null
                      ? const Center(
                          child: DataNotFoundButtonWidget(
                          title: "No visitors found",
                          buttonActive: true,
                        ))
                      : Column(
                          children: [
                            Expanded(
                              child: SingleChildScrollView(
                                physics: const BouncingScrollPhysics(),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Column(
                                      children: [
                                        Text(
                                          controller.visitorResponseDataById
                                                  ?.visitor?.name ??
                                              "N/A",
                                          style: AppTextStyle.veryLargeHeader
                                              .copyWith(
                                            color: AppColors.white,
                                            fontSize: 25,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Text(
                                          controller.visitorResponseDataById
                                                  ?.visitor?.designation ??
                                              "N/A",
                                          style: AppTextStyle.veryLargeHeader
                                              .copyWith(
                                            color: AppColors.white,
                                            fontSize: 16,
                                          ),
                                        ),
                                        const Divider(),
                                      ],
                                    ),
                                    InformationContainerWidget(
                                      phonenumbervalue: controller
                                              .visitorResponseDataById
                                              ?.visitor
                                              ?.phone ??
                                          "N/A",
                                      reasonvalue: controller
                                              .visitorResponseDataById
                                              ?.visitor
                                              ?.reason ??
                                          "N/A",
                                      emailvalue: controller
                                              .visitorResponseDataById
                                              ?.visitor
                                              ?.email ??
                                          "N/A",
                                      withmeetNamevalue: controller
                                              .visitorResponseDataById
                                              ?.visitor
                                              ?.whomToMeet?.first.removeAllWhitespace  ??
                                          "N/A",
                                      requestNamevalue: controller
                                              .visitorResponseDataById
                                              ?.visitor
                                              ?.approverBy ??
                                          "N/A",
                                      arrivalTimevalue:
                                          DateTimeConversion.formatTime(
                                              controller.visitorResponseDataById
                                                  ?.visitor?.createdAt),
                                      arrivalDatevalue:
                                          DateTimeConversion.formatDate(
                                              controller.visitorResponseDataById
                                                  ?.visitor?.createdAt),
                                      successOntap: () => controller
                                          .updateVisitorStatus(visitorId, true),
                                      rejctOntap: () =>
                                          controller.updateVisitorStatus(
                                              visitorId, false),
                                      status: controller.visitorResponseDataById
                                              ?.visitor?.status
                                              .toString() ??
                                          "",
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            Row(
                              children: [
                                Text(
                                  "All rights reserved ©baapcompany",
                                  style: AppTextStyle.veryLargeHeader.copyWith(
                                      color: AppColors.textGreyColor,
                                      fontSize: 15),
                                ),
                              ],
                            ),
                          ],
                        ),
            );
          },
        ),
      ),
    );
  }

  bool _isValidImageUrl(String? url) {
    if (url == null || url.isEmpty) return false;
    // Basic check for URL format
    return url.startsWith('http://') ||
        url.startsWith('https://') ||
        url.startsWith('asset:');
  }
}
