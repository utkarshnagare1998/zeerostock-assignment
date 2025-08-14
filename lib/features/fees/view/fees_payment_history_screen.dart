// fees_payment_history_screen.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/utils/date_conversion.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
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
  String templeteType;
  FeesPaymentHistoryScreen({super.key, required this.templeteType});

  @override
  Widget build(BuildContext context) {
    final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
    final controller = Get.put(FeesPaymentHistoryController());

    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.fetchPaymentHistory(templeteType);
    });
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
                          icon: const Icon(Icons.arrow_back_ios,
                              color: Colors.white),
                          onPressed: () {
                            if (LocalStorageKeyStrings.appNavKey.currentContext
                                    ?.canPop() ??
                                false) {
                              LocalStorageKeyStrings.appNavKey.currentContext
                                  ?.pop();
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
                    10.height,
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

  // Payment list with history items and RefreshIndicator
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
          return RefreshIndicator.adaptive(
            onRefresh: () async {
              controller.fetchPaymentHistory(templeteType);
            },
            color: AppColors.parentBgColor,
            backgroundColor: AppColors.cardBackgroundColor,
            child: const Center(
              child: SingleChildScrollView(
                physics: AlwaysScrollableScrollPhysics(),
                child: DataNotFoundButtonWidget(
                  title: "No payment records found",
                  buttonActive: false,
                ),
              ),
            ),
          );
        }

        return RefreshIndicator.adaptive(
          onRefresh: () async {
            controller.fetchPaymentHistory(templeteType);
          },
          color: AppColors.parentBgColor,
          backgroundColor: AppColors.cardBackgroundColor,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Found ${controller.totalRecords} payment records",
                  style: AppTextStyle.smallNormalText.copyWith(
                    color: AppColors.white.withOpacity(0.7),
                  ),
                ),
                12.height,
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
                30.height,
              ],
            ),
          ),
        );
      },
    );
  }

// Modified _buildPaymentItem method for FeesPaymentHistoryScreen
  // Updated _buildPaymentItem method for FeesPaymentHistoryScreen
  Widget _buildPaymentItem(
      FeesPaymentHistoryController controller, Payment payment) {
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
                    DateTimeConversion.formatDateTime(
                        payment.date ?? payment.createdAt),
                    style: AppTextStyle.mediumNormalText.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.white,
                    ),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: controller
                        .getStatusColor(payment.status)
                        .withOpacity(0.1),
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
            12.height,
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
                      4.height,
                      Text(
                        controller.formatCurrency(payment.paidAmount),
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
                      4.height,
                      Text(
                        controller
                            .getPaymentModeFormatted(payment.modeOfPayment),
                        style: AppTextStyle.mediumNormalText.copyWith(
                          fontWeight: FontWeight.w500,
                          color: AppColors.white,
                        ),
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
                  12.height,
                  Text(
                    "Remarks",
                    style: AppTextStyle.smallNormalText.copyWith(
                      color: AppColors.white.withOpacity(0.7),
                    ),
                  ),
                  4.height,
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
                      onTap: controller
                              .isPaymentDownloading(payment.id.toString())
                          ? null
                          : () {
                              // Call downloadReceipt method with proper error handling

                              controller.downloadReceipt(
                                admissionId: templeteType == "academic"
                                    ? GetStorage().read(
                                        LocalStorageKeyStrings.admissionId)
                                    : GetStorage().read(LocalStorageKeyStrings
                                        .hostelAddmissionId),
                                clientId: payment.clientId?.toString() ?? "",
                                paymentId: payment.id.toString(),
                              );
                              print(
                                  "Payment Id ------------------------------------------------------------- `: ${payment.id}");
                              print(
                                  "admissionId Id ------------------------------------------------------------- `: ${GetStorage().read(LocalStorageKeyStrings.admissionId)}");
                              print(
                                  "clientId Id ------------------------------------------------------------- `: ${payment.clientId}");
                            },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            vertical: 8, horizontal: 12),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              controller.isPaymentDownloading(
                                      payment.id.toString())
                                  ? AppColors.parentBgColor.withOpacity(0.7)
                                  : AppColors.parentBgColor,
                              controller.isPaymentDownloading(
                                      payment.id.toString())
                                  ? AppColors.parentBgColor.withOpacity(0.7)
                                  : AppColors.parentBgColor,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            controller
                                    .isPaymentDownloading(payment.id.toString())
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
                              controller.isPaymentDownloading(
                                      payment.id.toString())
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
