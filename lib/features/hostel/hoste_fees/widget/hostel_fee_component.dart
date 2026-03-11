// ignore_for_file: unrelated_type_equality_checks

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/features/hostel/hoste_fees/controller/hostel_fee_controller.dart';
import 'package:office_book_app/features/hostel/hoste_fees/model/hostel_fee_response.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/constants/app_images.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';
import 'package:office_book_app/utils/widgets/backgourn_image_widget.dart';

class HostelFeeComponentScreen extends StatefulWidget {
  final String templateId;
  final String templateName;

  const HostelFeeComponentScreen({
    super.key,
    required this.templateId,
    required this.templateName,
  });

  @override
  State<HostelFeeComponentScreen> createState() =>
      _HostelFeeComponentScreenState();
}

class _HostelFeeComponentScreenState extends State<HostelFeeComponentScreen> {
  late HostelFeeController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.find<HostelFeeController>();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        title: Text(
          widget.templateName,
          style: AppTextStyle.mediumHeader.copyWith(
            fontSize: 18,
            color: AppColors.white,
          ),
        ),
        backgroundColor: AppColors.parentBgColor,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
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
          GetBuilder<HostelFeeController>(
            builder: (controller) {
              // Find the template by ID
              final template =
                  controller.feesDetailsModelResponseComponents?.data;

              if (template == null) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.info,
                        color: Colors.blue,
                        size: 48,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        "No components available for this template",
                        style: AppTextStyle.mediumNormalText.copyWith(
                          color: AppColors.white,
                        ),
                      ),
                    ],
                  ),
                );
              }

              return _buildComponentsList(template);
            },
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
            16.height,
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
                      template.allowInstallments == 1,
                    ),
                  ),
                  Expanded(
                    child: _buildFeatureItem(
                      "Discounts",
                      template.allowDiscount == 1,
                    ),
                  ),
                ],
              ),
            ),
            16.height,
            // Components list
            Text(
              "Fee Components",
              style: AppTextStyle.largeHeader.copyWith(
                fontSize: 16,
                color: AppColors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
            8.height,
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
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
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
                                  component.taxable == 1
                                      ? "${component.tax}%"
                                      : "-",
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
        4.height,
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
        8.width,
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
