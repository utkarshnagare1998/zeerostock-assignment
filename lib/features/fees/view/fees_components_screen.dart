import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/widgets/footer_widget.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../controller/fees_details_controller.dart';
import 'package:go_router/go_router.dart';

class FeeComponentsWidget extends StatelessWidget {
  final String templateId;
  final String templateName;

  const FeeComponentsWidget({
    Key? key,
    required this.templateId,
    required this.templateName,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final FeeComponentsController controller = Get.find();

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        title: Text(
          "Fee Components - $templateName",
          style: AppTextStyle.mediumHeader.copyWith(
            fontSize: 18,
            color: AppColors.white,
          ),
        ),
        backgroundColor: AppColors.parentBgColor,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.white),
          onPressed: () =>
              LocalStorageKeyStrings.appNavKey.currentContext?.pop(),
        ),
      ),
      body: Stack(children: [
        const Column(
          children: [
            BackgroundImageWidget(
              mobileHeightFactor: 0.25,
              webHeight: 0.2,
              imagePath: AppImages.dashboardScreenBgImage,
            ),
          ],
        ),
        50.height,
        GetBuilder<FeeComponentsController>(
          init: controller,
          builder: (controller) {
            if (controller.isLoading) {
              return const Center(
                child: CircularProgressIndicator(
                  color: AppColors.parentBgColor,
                ),
              );
            }

            if (controller.feeComponents.isEmpty) {
              return Center(
                child: Text(
                  "No components available for this template",
                  style: AppTextStyle.mediumNormalText.copyWith(
                    color: AppColors.white,
                  ),
                ),
              );
            }

            return _buildComponentsList(controller);
          },
        ),
      ]),
    );
  }

  Widget _buildComponentsList(FeeComponentsController controller) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (controller.academicSession != null ||
                controller.templateType != null)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.cardBackgroundColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    if (controller.academicSession != null)
                      Expanded(
                        child: _buildInfoItem(
                          "Academic Session",
                          controller.academicSession!,
                        ),
                      ),
                    if (controller.templateType != null)
                      Expanded(
                        child: _buildInfoItem(
                          "Template Type",
                          controller.templateType!,
                        ),
                      ),
                  ],
                ),
              ),
            16.height,
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.cardBackgroundColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _buildFeatureItem(
                      "Installments",
                      controller.allowInstallments,
                    ),
                  ),
                  Expanded(
                    child: _buildFeatureItem(
                      "Discounts",
                      controller.allowDiscount,
                    ),
                  ),
                ],
              ),
            ),
            16.height,
            Text(
              "Fee Components",
              style: AppTextStyle.largeHeader.copyWith(
                fontSize: 16,
                color: AppColors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
            8.height,
            Container(
              decoration: BoxDecoration(
                color: AppColors.cardBackgroundColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    decoration: const BoxDecoration(
                      color: AppColors.bottomBarBackColor,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(8),
                        topRight: Radius.circular(8),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: Text(
                            "Name",
                            style: AppTextStyle.smallNormalText.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppColors.white,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Text(
                            "Amount",
                            style: AppTextStyle.smallNormalText.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppColors.white,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        Expanded(
                          flex: 1,
                          child: Text(
                            "Tax",
                            style: AppTextStyle.smallNormalText.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppColors.white,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Text(
                            "Total",
                            style: AppTextStyle.smallNormalText.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppColors.white,
                            ),
                            textAlign: TextAlign.right,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Component Rows
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: controller.feeComponents.length,
                    separatorBuilder: (context, index) => const Divider(
                      color: Colors.white12,
                      height: 1,
                    ),
                    itemBuilder: (context, index) {
                      final component = controller.feeComponents[index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: Text(
                                component.name,
                                style: AppTextStyle.mediumNormalText.copyWith(
                                  color: AppColors.white,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Text(
                                "₹${component.amount}",
                                style: AppTextStyle.mediumNormalText.copyWith(
                                  color: AppColors.white,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                            Expanded(
                              flex: 1,
                              child: Text(
                                component.taxable ? "${component.tax}%" : "-",
                                style: AppTextStyle.mediumNormalText.copyWith(
                                  color: component.taxable
                                      ? AppColors.parentBgColor
                                      : AppColors.white,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Text(
                                "₹${component.totalAmount}",
                                style: AppTextStyle.mediumNormalText.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.parentBgColor,
                                ),
                                textAlign: TextAlign.right,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),

                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    decoration: const BoxDecoration(
                      color: AppColors.bottomBarBackColor,
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(8),
                        bottomRight: Radius.circular(8),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Expanded(
                          flex: 3,
                          child: SizedBox(),
                        ),
                        Expanded(
                          flex: 3,
                          child: Text(
                            "Total Amount:",
                            style: AppTextStyle.mediumNormalText.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppColors.white,
                            ),
                            textAlign: TextAlign.right,
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Text(
                            "₹${controller.calculateTotalAmount()}",
                            style: AppTextStyle.mediumNormalText.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppColors.parentBgColor,
                            ),
                            textAlign: TextAlign.right,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyle.smallNormalText.copyWith(
            fontSize: 13,
            color: AppColors.white.withOpacity(0.7),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: AppTextStyle.mediumNormalText.copyWith(
            fontWeight: FontWeight.w500,
            color: AppColors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildFeatureItem(String label, bool isEnabled) {
    return Row(
      children: [
        Icon(
          isEnabled ? Icons.check_circle : Icons.cancel,
          size: 20,
          color: isEnabled ? AppColors.parentBgColor : AppColors.greyTextColor,
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: AppTextStyle.mediumNormalText.copyWith(
            color: AppColors.white,
          ),
        ),
      ],
    );
  }
}
