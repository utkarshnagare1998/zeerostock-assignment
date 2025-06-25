import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get_storage/get_storage.dart';
import 'package:go_router/go_router.dart';
import 'package:office_book_app/features/hostel/hoste_fees/controller/hostel_payment_histroy_controller.dart';
import 'package:office_book_app/features/hostel/hoste_fees/model/hostel_fee_payment_history.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/constants/app_images.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';
import 'package:office_book_app/utils/widgets/backgourn_image_widget.dart';
import 'package:office_book_app/utils/widgets/custom_drawer_widget.dart';
import 'package:office_book_app/utils/widgets/data_not_found/data_not_found_button_widget.dart';
import 'package:office_book_app/utils/widgets/footer_widget.dart';
import 'package:office_book_app/utils/widgets/user_header_widget.dart';

class HostelFeePaymentScreen extends StatelessWidget {
  const HostelFeePaymentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
    final controller = Get.put(HostelPaymentHistoryController());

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
                    10.height, // _buildFilterSection(controller),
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

  // Payment list with history items
  Widget _buildPaymentList(HostelPaymentHistoryController controller) {
    return GetBuilder<HostelPaymentHistoryController>(
      id: HostelPaymentHistoryController.paymentHistoryId,
      builder: (_) {
        if (controller.isLoading) {
          return const Center(
            child: CircularProgressIndicator(
              color: AppColors.parentBgColor,
            ),
          );
        }

        if (controller.payments.isEmpty) {
          return const Center(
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
              30.height
            ],
          ),
        );
      },
    );
  }

// Modified _buildPaymentItem method for HostelFeePaymentScreen
  Widget _buildPaymentItem(
      HostelPaymentHistoryController controller, PaymentHistory payment) {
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
                    style: AppTextStyle.smallNormalText.copyWith(
                      color: controller.getStatusColor(payment.status),
                      fontWeight: FontWeight.w500,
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
                      4.height,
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
                child: GetBuilder<HostelPaymentHistoryController>(
                  id: payment.id!, // Only this card will rebuild
                  builder: (controller) {
                    final isDownloading =
                        controller.isPaymentDownloading(payment.id!);
                    return InkWell(
                      onTap: isDownloading
                          ? null
                          : () {
                              final admissionId = GetStorage()
                                  .read(LocalStorageKeyStrings.admissionId);
                              controller.downloadReceipt(
                                admissionId: admissionId,
                                clientId: payment.clientId.toString(),
                                paymentId: payment.id!,
                              );
                            },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 8,
                          horizontal: 12,
                        ),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              isDownloading
                                  ? AppColors.parentBgColor.withOpacity(0.7)
                                  : AppColors.parentBgColor,
                              isDownloading
                                  ? AppColors.parentBgColor.withOpacity(0.7)
                                  : AppColors.parentBgColor,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            isDownloading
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
                              isDownloading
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
                    );
                  },
                ),
              )

            //Obx(() => InkWell(
            //       onTap: controller.isPaymentDownloading(payment.id!)
            //           ? null
            //           : () => controller.downloadReceipt(
            //                 admissionId: GetStorage()
            //                     .read(LocalStorageKeyStrings.admissionId),
            //                 clientId: payment.clientId.toString(),
            //                 paymentId: payment.id!,
            //               ),
            //       child: Container(
            //         padding: const EdgeInsets.symmetric(
            //             vertical: 8, horizontal: 12),
            //         decoration: BoxDecoration(
            //           gradient: LinearGradient(
            //             colors: [
            //               controller.isPaymentDownloading(payment.id!)
            //                   ? AppColors.parentBgColor.withOpacity(0.7)
            //                   : AppColors.parentBgColor,
            //               controller.isPaymentDownloading(payment.id!)
            //                   ? AppColors.parentBgColor.withOpacity(0.7)
            //                   : AppColors.parentBgColor,
            //             ],
            //           ),
            //           borderRadius: BorderRadius.circular(6),
            //         ),
            //         child: Row(
            //           mainAxisSize: MainAxisSize.min,
            //           children: [
            //             controller.isPaymentDownloading(payment.id!)
            //                 ? const SizedBox(
            //                     width: 16,
            //                     height: 16,
            //                     child: CircularProgressIndicator(
            //                       color: AppColors.white,
            //                       strokeWidth: 2,
            //                     ),
            //                   )
            //                 : const Icon(
            //                     Icons.download,
            //                     color: AppColors.white,
            //                     size: 16,
            //                   ),
            //             6.width,
            //             Text(
            //               controller.isPaymentDownloading(payment.id!)
            //                   ? "Downloading..."
            //                   : "Download Receipt",
            //               style: AppTextStyle.mediumNormalText.copyWith(
            //                 fontSize: 14,
            //                 fontWeight: FontWeight.w500,
            //                 color: AppColors.white,
            //               ),
            //             ),
            //           ],
            //         ),
            //       ),
            //     )),
          ],
        ),
      ),
    );
  }
}
