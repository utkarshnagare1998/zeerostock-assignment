import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/constants/app_strings.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/custom_drawer_widget.dart';
import '../../../utils/widgets/footer_widget.dart';
import '../../../utils/widgets/user_header_widget.dart';
import '../controller/fees_details_controller.dart';

class FeesDetailsScreen extends StatelessWidget {
  const FeesDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

    final FeesDetailsController controller = Get.put(FeesDetailsController());

    return Scaffold(
      key: scaffoldKey,
      drawer: const CustomDrawer(),
      backgroundColor: AppColors.backgroundColor,
      body: Stack(
        children: [
          Column(
            children: [
              const BackgroundImageWidget(
                mobileHeightFactor: 0.25,
                webHeight: 0.2,
                imagePath: AppImages.dashboardScreenBgImage,
              ),
              Padding(
                padding: const EdgeInsets.only(left: 20, right: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Total Fees",
                      style: AppTextStyle.mediumHeader.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.white,
                      ),
                    ),
                    _buildSummaryCard(controller),
                    Text(
                      AppStrings.allFeesText,
                      style: AppTextStyle.largeHeader.copyWith(
                        fontSize: 16,
                        color: AppColors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    10.height,
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 20, right: 20),
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: GetBuilder<FeesDetailsController>(
                        id: FeesDetailsController.feeDetailsId,
                        builder: (controller) {
                          if (controller.isLoading) {
                            return const Center(
                                child: CircularProgressIndicator(
                              color: AppColors.parentBgColor,
                            ));
                          }

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              GetBuilder<FeesDetailsController>(
                                id: FeesDetailsController.feeDetailsId,
                                builder: (_) {
                                  return ListView.builder(
                                    shrinkWrap: true,
                                    scrollDirection: Axis.vertical,
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    padding:
                                        const EdgeInsets.symmetric(vertical: 8),
                                    itemCount: controller.feesList.length,
                                    itemBuilder: (context, index) {
                                      return _buildFeeCard(
                                          context, controller, index);
                                    },
                                  );
                                },
                              ),
                              const SizedBox(height: 32),
                            ],
                          );
                        }),
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(left: 20.0, bottom: 20),
                child: FooterWidget(
                  getStart: false,
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(20),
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
    );
  }
}

Widget _buildSummaryCard(FeesDetailsController controller) {
  return Container(
    padding: const EdgeInsets.all(16),
    margin: const EdgeInsets.symmetric(vertical: 10),
    decoration: BoxDecoration(
      color: AppColors.cardBackgroundColor,
      borderRadius: BorderRadius.circular(8),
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
                color: AppColors.white,
              ),
            ),
            Text(
              _formatCurrency(controller.pendingAmount),
              style: AppTextStyle.largeNormalText.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.parentBgColor,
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
              AppColors.white,
              flex: 1,
            ),
            Container(
              height: 40,
              width: 1,
              color: AppColors.white,
              margin: const EdgeInsets.symmetric(horizontal: 16),
            ),
            _buildSummaryItem(
              AppStrings.paidText,
              controller.paidAmount,
              AppColors.parentBgColor,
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
            color: AppColors.white,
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
      statusColor = AppColors.parentBgColor;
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
      color: AppColors.cardBackgroundColor,
      borderRadius: BorderRadius.circular(8),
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
                        color: AppColors.white,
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
                            color: AppColors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _formatCurrency(fee.amount),
                          style: AppTextStyle.mediumNormalText.copyWith(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppColors.parentBgColor,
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
                            color: AppColors.white,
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
                                : AppColors.white,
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
                          color: AppColors.white,
                        ),
                      ),
                      Text(
                        fee.paymentDate,
                        style: AppTextStyle.largeNormalText.copyWith(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: AppColors.white,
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
            decoration: const BoxDecoration(),
            child: InkWell(
              onTap: () => controller.payFee(index),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                width: double.infinity,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.parentBgColor, AppColors.parentBgColor],
                  ),
                  borderRadius: BorderRadius.only(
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
