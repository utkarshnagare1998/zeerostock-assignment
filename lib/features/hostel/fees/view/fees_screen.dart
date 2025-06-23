import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/utils/constants/app_strings.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/constants/app_images.dart';
import '../../../../utils/themes/app_text_style.dart';
import '../../../../utils/widgets/backgourn_image_widget.dart';
import '../../../../utils/widgets/custom_drawer_widget.dart';
import '../../../../utils/widgets/footer_widget.dart';
import '../../../../utils/widgets/user_header_widget.dart';
import '../../../bottom_nav_bar/bottom_navigation_handler.dart';
import '../controller/fees_controller.dart' show HostelFeesController;
import '../model/fee_model.dart';
import '../widgets/allFees_template.dart';

class HostelFeesScreen extends StatelessWidget with BackNavigationHandler {
  const HostelFeesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
    final controller = Get.find<HostelFeesController>();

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
                    child: Column(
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
                                child:  Row(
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
                        _totalFees(),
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
                              feeList: [
                                FeeModel(
                                    title: "BCA",
                                    total: "20000",
                                    paid: "15000",
                                    remaining: "5000"),
                                FeeModel(
                                    title: "MCA",
                                    total: "30000",
                                    paid: "18000",
                                    remaining: "12000"),
                              ],
                            ),
                          ),
                        ),
                        40.height,
                      ],
                    ),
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
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  _totalFees() {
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
                "₹5000",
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
                      "₹2000000",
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
                        "₹5000",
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
