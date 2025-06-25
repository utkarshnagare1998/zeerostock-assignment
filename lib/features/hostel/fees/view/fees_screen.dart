import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/features/fees/controller/fees_details_controller.dart';
import 'package:office_book_app/features/fees/model/admission_seation_model.dart';
import 'package:office_book_app/features/hostel/fees/controller/fees_controller.dart';
import 'package:office_book_app/features/hostel/fees/model/fee_model.dart';
import 'package:office_book_app/utils/constants/app_strings.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/widgets/data_not_found/data_not_found_button_widget.dart';

import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/constants/app_images.dart';
import '../../../../utils/themes/app_text_style.dart';
import '../../../../utils/widgets/backgourn_image_widget.dart';
import '../../../../utils/widgets/custom_drawer_widget.dart';
import '../../../../utils/widgets/footer_widget.dart';
import '../../../../utils/widgets/user_header_widget.dart';
import '../../../bottom_nav_bar/bottom_navigation_handler.dart';

import '../widgets/allFees_template.dart';

class HostelFeesScreen extends StatelessWidget with BackNavigationHandler {
  const HostelFeesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
    final controller = Get.find<HostelFeesController>();
    final FeesDetailsController controller1 = Get.put(FeesDetailsController());

    Future<void> _fetchApisSequentially() async {
      await controller1.fetchAcademicSessions(); // First API
      controller.fetchHostelFees(); // Second API after first
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchApisSequentially();
    });

    return PopScope(
      canPop: false,
      onPopInvoked: (bool didPop) async {
        if (didPop) return;

        bool shouldExit = await handleBackPress(context);
        if (shouldExit && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        key: scaffoldKey,
        backgroundColor: AppColors.backgroundColor,
        drawer: const CustomDrawer(),
        body: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const BackgroundImageWidget(
                  mobileHeightFactor: 0.25,
                  webHeight: 0.2,
                  imagePath: AppImages.dashboardScreenBgImage,
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 20, right: 20),
                    child: Obx(() {
                      final data = controller.hostelFeeData.value;

                      final isLoading = controller.isLoading.value;

                      if (isLoading) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      if (data == null) {
                        return const Center(
                            child: DataNotFoundButtonWidget(
                          title: "No fees information available",
                          buttonActive: false,
                        ));
                      }

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppStrings.hostelFees,
                            style: AppTextStyle.largeHeader.copyWith(
                              fontSize: 16,
                              color: AppColors.white,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 8),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                InkWell(
                                  onTap: () {},
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.history,
                                        color: AppColors.parentBgColor,
                                        size: 16,
                                      ),
                                      8.width,
                                      const Text(
                                        AppStrings.paymentHistoryText,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                          color: AppColors.parentBgColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          10.height,
                          _totalFees(
                            total: data.totalTemplateAmount.toString(),
                            paid: data.totalPaidAmount.toString(),
                            due: data.totalRemainingAmount.toString(),
                          ),
                          10.height,
                          Text(
                            AppStrings.allFeesText,
                            style: AppTextStyle.largeHeader.copyWith(
                              fontSize: 16,
                              color: AppColors.white,
                            ),
                          ),
                          Expanded(
                            child: SingleChildScrollView(
                              physics: const BouncingScrollPhysics(),
                              child: FeeCardListWidget(
                                feeList: data.feesDetails
                                        ?.map((feeDetail) => FeeModel(
                                              title: feeDetail.templateName ??
                                                  "N/A",
                                              total: feeDetail.templateTotal
                                                      ?.toString() ??
                                                  "0",
                                              paid: feeDetail.totalPaid
                                                      ?.toString() ??
                                                  "0",
                                              remaining: feeDetail
                                                      .remainingAmount
                                                      ?.toString() ??
                                                  "0",
                                              installments:
                                                  feeDetail.installments ?? [],
                                            ))
                                        .toList() ??
                                    [],
                              ),
                            ),
                          ),
                          40.height,
                        ],
                      );
                    }),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.only(left: 20, bottom: 20),
                  child: FooterWidget(
                    getStart: false,
                    isLast: true,
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  UserHeaderWidget(
                    scaffoldKey: scaffoldKey,
                  ),

                  //                   Text("Hiiiiiiiiii", style: AppTextStyle.largeHeader.copyWith(
                  //   fontSize: 24,
                  //   color: AppColors.white,
                  // )),

                  30.height,
                  GetBuilder<FeesDetailsController>(
                    id: FeesDetailsController.academicSessionId,
                    builder: (controller1) {
                      if (controller1.isLoadingAcademicSessions) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 8.0),
                          child: Center(
                            child: SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.parentBgColor,
                              ),
                            ),
                          ),
                        );
                      }

                      if (controller1.academicSessions.isEmpty) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8.0),
                          child: Text(
                            "No academic sessions available",
                            style: AppTextStyle.smallNormalText.copyWith(
                              color: AppColors.white,
                            ),
                          ),
                        );
                      }

                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "Academic Session:",
                              style: AppTextStyle.mediumNormalText.copyWith(
                                fontSize: 16,
                                color: AppColors.white,
                              ),
                            ),
                            Container(
                              decoration: BoxDecoration(
                                color: AppColors.bottomBarBackColor,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 12),
                              child: DropdownButton<SessionData>(
                                value: controller1.selectedAcademicSession,
                                dropdownColor: AppColors.bottomBarBackColor,
                                underline: Container(),
                                icon: const Icon(
                                  Icons.keyboard_arrow_down,
                                  color: AppColors.white,
                                ),
                                style: AppTextStyle.mediumNormalText.copyWith(
                                  color: AppColors.white,
                                ),
                                borderRadius: BorderRadius.circular(12),
                                onChanged: (SessionData? newValue) {
                                  controller1.changeAcademicSession(newValue);
                                },
                                items: controller1.academicSessions
                                    .map<DropdownMenuItem<SessionData>>(
                                        (SessionData session) {
                                  return DropdownMenuItem<SessionData>(
                                    value: session,
                                    child: Row(
                                      children: [
                                        session.isCurrent == true
                                            ? Container(
                                                width: 8,
                                                height: 8,
                                                margin: const EdgeInsets.only(
                                                    right: 6),
                                                decoration: const BoxDecoration(
                                                  color:
                                                      AppColors.parentBgColor,
                                                  shape: BoxShape.circle,
                                                ),
                                              )
                                            : const SizedBox(width: 14),
                                        Text(
                                          session.session ?? "Unknown Session",
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: AppColors.white,
                                            fontWeight: session.id ==
                                                    controller1
                                                        .selectedAcademicSession
                                                        ?.id
                                                ? FontWeight.bold
                                                : FontWeight.normal,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _totalFees(
      {required String total, required String paid, required String due}) {
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.cardBackgroundColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppStrings.totalDueText,
                style: AppTextStyle.mediumNormalText.copyWith(
                  fontSize: 16,
                  color: AppColors.bgColor,
                ),
              ),
              Text(
                "₹$due",
                style: AppTextStyle.mediumHeader.copyWith(
                  fontSize: 16,
                  color: AppColors.parentBgColor,
                ),
              ),
            ],
          ),
          20.height,
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.totalText,
                      style: AppTextStyle.largeNormalText.copyWith(
                        fontSize: 14,
                        color: AppColors.white,
                      ),
                    ),
                    10.height,
                    Text(
                      "₹$total",
                      style: AppTextStyle.largeHeader.copyWith(
                        fontSize: 14,
                        color: AppColors.white,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                height: 40,
                width: 1,
                color: AppColors.white,
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.paidText,
                        style: AppTextStyle.largeNormalText.copyWith(
                          fontSize: 14,
                          color: AppColors.white,
                        ),
                      ),
                      10.height,
                      Text(
                        "₹$paid",
                        style: AppTextStyle.largeHeader.copyWith(
                          fontSize: 14,
                          color: AppColors.parentBgColor,
                        ),
                      ),
                    ],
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
