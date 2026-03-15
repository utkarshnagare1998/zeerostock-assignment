// ignore_for_file: unrelated_type_equality_checks

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/widgets/hc_normal_appbar_widget.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/data_not_found/data_not_found_button_widget.dart';
import '../controller/fees_details_controller.dart';
import '../model/fees_details_reponse_components_model.dart';

class FeeComponentsScreen extends StatefulWidget {
  final String templateId;
  final String templateName;

  const FeeComponentsScreen({
    super.key,
    required this.templateId,
    required this.templateName,
  });

  @override
  State<FeeComponentsScreen> createState() => _FeeComponentsScreenState();
}

class _FeeComponentsScreenState extends State<FeeComponentsScreen> {
  late FeesDetailsController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.find<FeesDetailsController>();
  }

  @override
  Widget build(BuildContext context) {
    final double headerHeight = MediaQuery.of(context).size.height * 0.25;

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: Column(
        children: [
          SizedBox(
            height: headerHeight,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                const BackgroundImageWidget(
                  mobileHeightFactor: 0.25,
                  webHeight: 0.2,
                  imagePath: AppImages.dashboardScreenBgImage,
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 20, left: 10, right: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      HcNormalAppbarWidget(title: 'Academic and hostel'),
                      15.height,
                      Padding(
                        padding: const EdgeInsets.only(left: 10, bottom: 10),
                        child: GetBuilder<FeesDetailsController>(
                  id: FeesDetailsController.feesDetailsComponentsId,
                  builder: (controller) {
                    final count = controller.feesDetailsModelResponseComponents
                            ?.data?.components?.length ??
                        0;
                    return Text(
                      "Fee Components ($count)",
                      style: AppTextStyle.mediumHeader.copyWith(
                        fontSize: 16,
                        color: AppColors.white,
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
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: GetBuilder<FeesDetailsController>(
                id: FeesDetailsController.feesDetailsComponentsId,
                builder: (controller) {
                  final template =
                      controller.feesDetailsModelResponseComponents?.data;

                  if (controller.isLoading) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.parentBgColor,
                      ),
                    );
                  }

                  if (template == null) {
                    return const Center(
                      child: DataNotFoundButtonWidget(
                        title: "No components available for this template",
                        des: "",
                      ),
                    );
                  }

                  return _buildComponentsList(template);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildComponentsList(Data template) {
    // Calculate total
    int totalAmount = 0;
    if (template.components != null) {
      for (var component in template.components!) {
        if (component.totalAmount != null) {
          totalAmount += component.totalAmount!;
        }
      }
    }

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Template information
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.cardBackgroundColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  if (template.academicSession != null)
                    Expanded(
                      child: _buildInfoItem(
                        "Academic Session",
                        template.academicSession!.session ?? "N/A",
                      ),
                    ),
                  if (template.templateType != null &&
                      template.templateType!.templateType != null)
                    Expanded(
                      child: _buildInfoItem(
                        "Template Type",
                        template.templateType!.templateType!,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Features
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
                      template.allowInstallments == true,
                    ),
                  ),
                  Expanded(
                    child: _buildFeatureItem(
                      "Discounts",
                      template.allowDiscount == true,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Components list
            Text(
              "Fee Components",
              style: AppTextStyle.largeHeader.copyWith(
                fontSize: 16,
                color: AppColors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),

            if (template.components == null || template.components!.isEmpty)
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.cardBackgroundColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text(
                    "No components available for this template",
                    style: AppTextStyle.mediumNormalText.copyWith(
                      color: AppColors.white.withValues(alpha:0.7),
                    ),
                  ),
                ),
              )
            else
              Container(
                decoration: BoxDecoration(
                  color: AppColors.cardBackgroundColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    // Header
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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

                    // Component rows
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: template.components!.length,
                      separatorBuilder: (context, index) => const Divider(
                        color: Colors.white12,
                        height: 1,
                      ),
                      itemBuilder: (context, index) {
                        final component = template.components![index];
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          child: Row(
                            children: [
                              Expanded(
                                flex: 3,
                                child: Text(
                                  component.name ?? "N/A",
                                  style: AppTextStyle.mediumNormalText.copyWith(
                                    color: AppColors.white,
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Text(
                                  "₹${component.amount ?? 0}",
                                  style: AppTextStyle.mediumNormalText.copyWith(
                                    color: AppColors.white,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                              Expanded(
                                flex: 1,
                                child: Text(
                                  component.taxable == 1 ? "${component.tax}%" : "-",
                                  style: AppTextStyle.mediumNormalText.copyWith(
                                    color: component.taxable == 1
                                        ? AppColors.parentBgColor
                                        : AppColors.white,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Text(
                                  "₹${component.totalAmount ?? 0}",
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

                    // Total row
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
                              "₹$totalAmount",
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
            color: AppColors.white.withValues(alpha:0.7),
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
          color: isEnabled ? Colors.green : Colors.red.withValues(alpha:0.7),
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