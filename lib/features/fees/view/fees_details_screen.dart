import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/constants/app_strings.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';

import '../controller/fees_details_controller.dart';

// Import the controller we created
// import 'fees_details_controller.dart';

class FeesDetailsScreen extends StatelessWidget {
  const FeesDetailsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Initialize the controller
    final FeesDetailsController controller = Get.put(FeesDetailsController());

    return Scaffold(
      backgroundColor: AppColors.bgColor,
      appBar: AppBar(
        backgroundColor: AppColors.whiteColor,
        elevation: 0,
        centerTitle: false,
        title: Text(
          AppStrings.feesDetailsTitle,
          style: AppTextStyle.mediumHeader.copyWith(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.textHeadingColor),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textHeadingColor),
          onPressed: () => Get.back(),
        ),
      ),
      body: GetBuilder<FeesDetailsController>(
          id: FeesDetailsController.feeDetailsId,
          builder: (controller) {
            if (controller.isLoading) {
              return const Center(
                  child: CircularProgressIndicator(
                color: AppColors.blue,
              ));
            }

            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Summary card
                  _buildSummaryCard(controller),

                  // Fees list header
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
                    child: Text(
                      AppStrings.allFeesText,
                      style: AppTextStyle.largeHeader.copyWith(
                        fontSize: 16,
                        color: AppColors.greyTextColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),

                  // Fees list
                  GetBuilder<FeesDetailsController>(
                    id: FeesDetailsController.feeDetailsId,
                    builder: (_) {
                      return ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        itemCount: controller.feesList.length,
                        itemBuilder: (context, index) {
                          return _buildFeeCard(context, controller, index);
                        },
                      );
                    },
                  ),

                  const SizedBox(height: 32),
                ],
              ),
            );
          }),
    );
  }
}

// Summary card showing total, paid and pending amounts
Widget _buildSummaryCard(FeesDetailsController controller) {
  return Container(
    margin: const EdgeInsets.all(16),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(8),
      boxShadow: [
        BoxShadow(
          color: AppColors.greyTextColor.withOpacity(0.1),
          spreadRadius: 1,
          blurRadius: 4,
          offset: const Offset(0, 2),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              AppStrings.totalDueText,
              style: AppTextStyle.largeNormalText.copyWith(
                fontSize: 14,
                color: AppColors.greyTextColor,
              ),
            ),
            Text(
              _formatCurrency(controller.pendingAmount),
              style: AppTextStyle.largeNormalText.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.blue,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            _buildSummaryItem(
              AppStrings.totalText,
              controller.totalAmount,
              AppColors.greyTextColor,
              flex: 1,
            ),
            Container(
              height: 40,
              width: 1,
              color: AppColors.greyTextColor.withOpacity(0.2),
              margin: const EdgeInsets.symmetric(horizontal: 16),
            ),
            _buildSummaryItem(
              AppStrings.paidText,
              controller.paidAmount,
              AppColors.greenColor,
              flex: 1,
            ),
          ],
        ),
      ],
    ),
  );
}

// Helper method to build summary items
Widget _buildSummaryItem(String label, double amount, Color color,
    {int flex = 1}) {
  return Expanded(
    flex: flex,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyle.smallNormalText.copyWith(
            fontSize: 13,
            color: AppColors.greyTextColor,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          _formatCurrency(amount),
          style: AppTextStyle.smallNormalText.copyWith(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    ),
  );
}

// Helper method to format currency
String _formatCurrency(double amount) {
  final currencyFormat = NumberFormat.currency(
    symbol: '₹',
    decimalDigits: 0,
  );
  return currencyFormat.format(amount);
}

// Individual fee card
Widget _buildFeeCard(
    BuildContext context, FeesDetailsController controller, int index) {
  final fee = controller.feesList[index];

  // Set color based on status
  Color statusColor;
  String statusText = fee.status;

  switch (fee.status) {
    case AppStrings.paidText:
      statusColor = AppColors.greenColor;
      break;
    case AppStrings.pendingText:
      statusColor = AppColors.orangeColor;
      break;
    case AppStrings.overdueText:
      statusColor = AppColors.redColor;
      statusText = AppStrings.overdueText;
      break;
    default:
      statusColor = AppColors.greyTextColor;
  }

  return Container(
    margin: const EdgeInsets.only(bottom: 12),
    decoration: BoxDecoration(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(8),
      boxShadow: [
        BoxShadow(
          color: AppColors.greyTextColor.withOpacity(0.1),
          spreadRadius: 1,
          blurRadius: 4,
          offset: const Offset(0, 2),
        ),
      ],
    ),
    child: Column(
      children: [
        // Fee details
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      fee.feeType,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.greyTextColor,
                      ),
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      statusText,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: statusColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppStrings.amountText,
                          style: AppTextStyle.largeNormalText.copyWith(
                            fontSize: 14,
                            color: AppColors.greyTextColor,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _formatCurrency(fee.amount),
                          style: AppTextStyle.mediumNormalText.copyWith(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppColors.blue,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppStrings.totalDueText,
                          style: AppTextStyle.largeNormalText.copyWith(
                            fontSize: 14,
                            color: AppColors.greyTextColor,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          fee.dueDate,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: fee.status == AppStrings.overdueText
                                ? AppColors.redColor
                                : AppColors.greyTextColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (fee.status == AppStrings.paidText)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Row(
                    children: [
                      Text(
                        AppStrings.paymentDate,
                        style: AppTextStyle.largeNormalText.copyWith(
                          fontSize: 15,
                          color: AppColors.greyTextColor,
                        ),
                      ),
                      Text(
                        fee.paymentDate,
                        style: AppTextStyle.largeNormalText.copyWith(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: AppColors.greyTextColor,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),

        // Pay button for pending or overdue fees
        if (fee.status != AppStrings.paidText)
          Container(
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: AppColors.lightGrey),
              ),
            ),
            child: InkWell(
              onTap: () => controller.payFee(index),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                width: double.infinity,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.blue,
                      AppColors.blue.withOpacity(0.8),
                    ],
                  ),
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(8),
                    bottomRight: Radius.circular(8),
                  ),
                ),
                child: Text(
                  AppStrings.payNowText,
                  style: AppTextStyle.largeNormalText.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.white,
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}
