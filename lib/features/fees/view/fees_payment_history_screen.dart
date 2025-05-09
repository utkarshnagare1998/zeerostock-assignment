// fees_payment_history_screen.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/custom_drawer_widget.dart';
import '../../../utils/widgets/data_not_found/data_not_found_button_widget.dart';
import '../../../utils/widgets/footer_widget.dart';
import '../../../utils/widgets/user_header_widget.dart';
import '../controller/fees_payment_history_controller.dart';
import '../model/fees_payment_history_model.dart';
import 'package:go_router/go_router.dart';

class FeesPaymentHistoryScreen extends StatelessWidget {
  const FeesPaymentHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
    final controller = Get.put(FeesPaymentHistoryController());

    return Scaffold(
      key: scaffoldKey,
      extendBody: true,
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
                    Row(
                      children: [
                         IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () {
            if (LocalStorageKeyStrings.appNavKey.currentContext?.canPop() ??
                false) {
              LocalStorageKeyStrings.appNavKey.currentContext?.pop();
            } 
          },
        ),
                        Text(
                          "Payment History",
                          style: AppTextStyle.mediumHeader.copyWith(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.white,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    // _buildFilterSection(controller),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 20, right: 20),
                  child: _buildPaymentList(controller),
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

  // Filter section with dropdowns for status and payment mode
  Widget _buildFilterSection(FeesPaymentHistoryController controller) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackgroundColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Filter Payments",
            style: AppTextStyle.largeNormalText.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.white,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Status",
                      style: AppTextStyle.smallNormalText.copyWith(
                        color: AppColors.white.withOpacity(0.7),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Obx(() => _buildDropdown(
                      items: const ["All", "Paid", "Pending"],
                      value: controller.selectedStatusFilter.value,
                      onChanged: (value) {
                        if (value != null) {
                          controller.selectedStatusFilter.value = value;
                          controller.fetchPaymentHistory();
                        }
                      },
                    )),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Payment Mode",
                      style: AppTextStyle.smallNormalText.copyWith(
                        color: AppColors.white.withOpacity(0.7),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Obx(() => _buildDropdown(
                      items: const ["All", "Cash", "UPI", "Cheque", "Demand Draft", "Online"],
                      value: controller.selectedPaymentModeFilter.value,
                      onChanged: (value) {
                        if (value != null) {
                          controller.selectedPaymentModeFilter.value = value;
                          controller.fetchPaymentHistory();
                        }
                      },
                    )),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: controller.clearFilters,
                child: Text(
                  "Clear Filters",
                  style: AppTextStyle.mediumNormalText.copyWith(
                    color: AppColors.parentBgColor,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Custom dropdown widget
  Widget _buildDropdown({
    required List<String> items,
    required String value,
    required Function(String?) onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.bottomBarBackColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          dropdownColor: AppColors.bottomBarBackColor,
          icon: const Icon(Icons.keyboard_arrow_down, color: AppColors.white),
          style: AppTextStyle.mediumNormalText.copyWith(
            color: AppColors.white,
          ),
          onChanged: onChanged,
          items: items.map<DropdownMenuItem<String>>((String value) {
            return DropdownMenuItem<String>(
              value: value,
              child: Text(value),
            );
          }).toList(),
        ),
      ),
    );
  }

  // Payment list with history items
  Widget _buildPaymentList(FeesPaymentHistoryController controller) {
    return GetBuilder<FeesPaymentHistoryController>(
      id: FeesPaymentHistoryController.paymentHistoryId,
      builder: (_) {
        if (controller.isLoading) {
          return const Center(
            child: CircularProgressIndicator(
              color: AppColors.parentBgColor,
            ),
          );
        }

        if (controller.payments.isEmpty) {
          return Center(
            child: DataNotFoundButtonWidget(
              title: "No payment records found",
              buttonActive: false,
            ),
          );
        }

        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Found ${controller.totalRecords} payment records",
                style: AppTextStyle.smallNormalText.copyWith(
                  color: AppColors.white.withOpacity(0.7),
                ),
              ),
              const SizedBox(height: 12),
              ListView.builder(
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: controller.payments.length,
                itemBuilder: (context, index) {
                  final payment = controller.payments[index];
                  return _buildPaymentItem(controller, payment);
                },
              ),
              const SizedBox(height: 30),
            ],
          ),
        );
      },
    );
  }

  // Individual payment history item
// Modified _buildPaymentItem method for FeesPaymentHistoryScreen
Widget _buildPaymentItem(FeesPaymentHistoryController controller, PaymentHistory payment) {
  final bool isPaid = payment.status?.toLowerCase() == "paid";
  
  return Container(
    margin: const EdgeInsets.only(bottom: 10),
    decoration: BoxDecoration(
      color: AppColors.cardBackgroundColor,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  controller.formatDate(payment.date ?? payment.createdAt),
                  style: AppTextStyle.mediumNormalText.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.white,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: controller.getStatusColor(payment.status).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  payment.status?.toUpperCase() ?? "PENDING",
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: controller.getStatusColor(payment.status),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Amount",
                      style: AppTextStyle.smallNormalText.copyWith(
                        color: AppColors.white.withOpacity(0.7),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      controller.formatCurrency(payment.otherAmount),
                      style: AppTextStyle.mediumNormalText.copyWith(
                        fontWeight: FontWeight.w600,
                        color: isPaid
                            ? AppColors.parentBgColor
                            : AppColors.white,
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
                      "Mode",
                      style: AppTextStyle.smallNormalText.copyWith(
                        color: AppColors.white.withOpacity(0.7),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      controller.getPaymentModeFormatted(payment.modeOfPayment),
                      style: AppTextStyle.mediumNormalText.copyWith(
                        fontWeight: FontWeight.w500,
                        color: AppColors.white,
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
                      "Received By",
                      style: AppTextStyle.smallNormalText.copyWith(
                        color: AppColors.white.withOpacity(0.7),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      payment.received ?? "-",
                      style: AppTextStyle.mediumNormalText.copyWith(
                        fontWeight: FontWeight.w500,
                        color: AppColors.white,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (payment.remarks != null && payment.remarks!.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 12),
                Text(
                  "Remarks",
                  style: AppTextStyle.smallNormalText.copyWith(
                    color: AppColors.white.withOpacity(0.7),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  payment.remarks!,
                  style: AppTextStyle.mediumNormalText.copyWith(
                    fontWeight: FontWeight.w400,
                    color: AppColors.white,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          if (isPaid && payment.id != null)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Obx(() => InkWell(
                onTap: controller.isPaymentDownloading(payment.id!) 
                    ? null
                    : () => controller.downloadReceipt(
                        admissionId: "7c0d43c3-fbda-42b1-8f2f-2821d831929f",
                        clientId: "22434bf4-4e71-4f4d-bdb3-6f0afda10876",
                        paymentId: payment.id!,
                      ),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        controller.isPaymentDownloading(payment.id!) 
                            ? AppColors.parentBgColor.withOpacity(0.7) 
                            : AppColors.parentBgColor,
                        controller.isPaymentDownloading(payment.id!)
                            ? AppColors.parentBgColor.withOpacity(0.7)
                            : AppColors.parentBgColor,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      controller.isPaymentDownloading(payment.id!)
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                color: AppColors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Icon(
                              Icons.download,
                              color: AppColors.white,
                              size: 16,
                            ),
                      const SizedBox(width: 6),
                      Text(
                        controller.isPaymentDownloading(payment.id!)
                            ? "Downloading..."
                            : "Download Receipt",
                        style: AppTextStyle.mediumNormalText.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppColors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              )),
            ),
        ],
      ),
    ),
  );
}
  
}