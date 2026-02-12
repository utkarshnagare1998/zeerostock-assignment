import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:go_router/go_router.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/constants/app_images.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import 'package:office_book_app/utils/date_conversion.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/networks/toast_services/toast_services.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';
import 'package:office_book_app/utils/widgets/backgourn_image_widget.dart';
import 'package:office_book_app/utils/widgets/data_not_found/data_not_found_button_widget.dart';
import 'package:office_book_app/utils/widgets/hc_normal_appbar_widget.dart';
import 'package:office_book_app/features/payement_gateway/widget/payment_bottom_sheet.dart';
import 'package:office_book_app/utils/logger_service.dart';
import 'package:office_book_app/utils/navigation/app_routes.dart';
import '../controller/fees_details_controller.dart';

class PendingFeesScreen extends StatefulWidget {
  final String? sessionId;
  final String? sessionName;
  const PendingFeesScreen({super.key, this.sessionId, this.sessionName});

  @override
  State<PendingFeesScreen> createState() => _PendingFeesScreenState();
}

class _PendingFeesScreenState extends State<PendingFeesScreen> {
  final FeesDetailsController controller = Get.find<FeesDetailsController>();

  @override
  void initState() {
    super.initState();
    _activateSession();
    controller.fetchPendingFeesSummary();
    controller.fetchFeesPaymentHistoryWithUserId();
  }

  void _activateSession() {
    if (widget.sessionId != null) {
      final session = controller.academicSessions
          .firstWhereOrNull((s) => s.id == widget.sessionId);
      if (session != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          controller.changeAcademicSession(session, onlyAdmissionId: true);
        });
      }
    }
  }

  Future<void> _onRefresh() async {
    controller.resetExpansionState();
    final session = controller.academicSessions
        .firstWhereOrNull((s) => s.id == widget.sessionId);
    if (session != null) {
      controller.changeAcademicSession(session, onlyAdmissionId: true);
    }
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
                    children: [
                      HcNormalAppbarWidget(
                        title: "Fees Details",
                        textColor: AppColors.white,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: GetBuilder<FeesDetailsController>(
              id: FeesDetailsController.feeDetailsId,
              builder: (controller) {
                if (controller.isLoading) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.parentBgColor,
                    ),
                  );
                }

                if (controller.feesTemplates.isEmpty) {
                  return RefreshIndicator.adaptive(
                    onRefresh: _onRefresh,
                    color: AppColors.parentBgColor,
                    backgroundColor: AppColors.cardBackgroundColor,
                    child: const SingleChildScrollView(
                      child: Center(
                        child: DataNotFoundButtonWidget(
                          title: 'No fees details available',
                          buttonActive: false,
                        ),
                      ),
                    ),
                  );
                }

                return RefreshIndicator.adaptive(
                  onRefresh: _onRefresh,
                  color: AppColors.parentBgColor,
                  backgroundColor: AppColors.cardBackgroundColor,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            InkWell(
                              onTap: () {
                                controller.fetchFeesPaymentHistoryWithUserId();
                                LocalStorageKeyStrings.appNavKey.currentContext
                                    ?.push(
                                  '${AppRoutes.feesPaymentScreen}?type=receipt',
                                );
                              },
                              child:  Row(
                                children: [
                                 const Icon(
                                    Icons.history,
                                    color: AppColors.parentBgColor,
                                    size: 16,
                                  ),
                                  4.width,
                                 const Text(
                                    "Payment History",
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
                        15.height,
                        _buildTopSummary(controller),
                        24.height,
                        Text(
                          "All Fees",
                          style: AppTextStyle.largeHeader.copyWith(
                            fontSize: 16,
                            color: AppColors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        12.height,
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: controller.feesTemplates.length,
                          itemBuilder: (context, index) {
                            return _buildExpandableFeeTemplateCard(index);
                          },
                        ),
                        40.height,
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopSummary(FeesDetailsController controller) {
    final summary = controller.feesDetailsTotalResponceModel?.summary;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Academic Session:",
                style: AppTextStyle.mediumNormalText.copyWith(
                  fontSize: 14,
                  color: AppColors.white.withOpacity(0.7),
                ),
              ),
              Text(
                controller.selectedAcademicSession?.session ?? "N/A",
                style: AppTextStyle.mediumHeader.copyWith(
                  fontSize: 14,
                  color: AppColors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const Divider(color: Colors.white12, height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Total Due",
                style: AppTextStyle.largeNormalText.copyWith(
                  fontSize: 14,
                  color: AppColors.white,
                ),
              ),
              Text(
                "₹${summary?.totalRemainingAmount ?? 0}",
                style: AppTextStyle.largeNormalText.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.redColorDark,
                ),
              ),
            ],
          ),
         20.height,
          Row(
            children: [
              _buildSummaryItem(
                "Total",
                "₹${summary?.totalComponentAmount ?? 0}",
                AppColors.white,
              ),
              Container(
                height: 40,
                width: 1,
                color: Colors.white24,
                margin: const EdgeInsets.symmetric(horizontal: 16),
              ),
              _buildSummaryItem(
                "Paid",
                "₹${summary?.totalPaidAmount ?? 0}",
                AppColors.parentBgColor,
                align: CrossAxisAlignment.end,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(String label, String amount, Color color,
      {CrossAxisAlignment align = CrossAxisAlignment.start}) {
    return Expanded(
      child: Column(
        crossAxisAlignment: align,
        children: [
          Text(
            label,
            style: AppTextStyle.smallNormalText.copyWith(
              fontSize: 13,
              color: AppColors.white.withOpacity(0.7),
            ),
          ),
          4.height,
          Text(
            amount,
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

  Widget _buildExpandableFeeTemplateCard(int index) {
    final template = controller.feesTemplates[index];
    final String builderId =
        "${FeesDetailsController.templateExpansionId}_$index";

    return GetBuilder<FeesDetailsController>(
      id: builderId,
      builder: (_) {
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: AppColors.cardBackgroundColor,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            children: [
              InkWell(
                onTap: () => controller.toggleTemplateExpansion(index),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              template.templateName,
                              style: AppTextStyle.largeNormalText.copyWith(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: AppColors.white,
                              ),
                            ),
                          ),
                          Icon(
                            controller.expandedTemplates[index]
                                ? Icons.keyboard_arrow_up
                                : Icons.keyboard_arrow_down,
                            color: AppColors.white,
                          ),
                        ],
                      ),
                      16.height,
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _buildTemplateDetailItem(
                              "Total Amount",
                              "₹${template.totalAmount}",
                              AppColors.white,
                            ),
                          ),
                          Expanded(
                            child: _buildTemplateDetailItem(
                              "Paid Amount",
                              "₹${template.paidAmount}",
                              AppColors.parentBgColor,
                            ),
                          ),
                          Expanded(
                            child: _buildTemplateDetailItem(
                              "Remaining",
                              "₹${template.remainingAmount}",
                              template.remainingAmount == "0"
                                  ? AppColors.parentBgColor
                                  : AppColors.orangeColor,
                            ),
                          ),
                        ],
                      ),
                      16.height,
                      InkWell(
                        onTap: () {
                          context.push(
                            AppRoutes.feesDetailsComponentsScreen,
                            extra: {
                              'templateId': template.templeteId,
                              'templateName': template.templateName,
                            },
                          );
                        },
                        child: Container(
                          width: double.infinity,
                          alignment: Alignment.center,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: AppColors.bottomBarBackColor,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              const Icon(
                                Icons.list_alt,
                                color: AppColors.parentBgColor,
                                size: 16,
                              ),
                              8.width,
                              Text(
                                "View Fees Details",
                                style: AppTextStyle.mediumNormalText.copyWith(
                                  fontSize: 14,
                                  color: AppColors.parentBgColor,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (controller.expandedTemplates[index])
                Column(
                  children: [
                    const Divider(color: Colors.white10, height: 1),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      child: Row(
                        children: [
                          Text(
                            "Installments",
                            style: AppTextStyle.smallNormalText.copyWith(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                    ListView.builder(
                      padding: EdgeInsets.zero,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: template.installments.length,
                      itemBuilder: (context, installmentIndex) {
                        return _buildInstallmentItem(
                            template,
                            template.installments[installmentIndex],
                            installmentIndex ==
                                template.installments.length - 1);
                      },
                    ),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildInstallmentItem(
      FeeTemplateModel template, InstallmentModel installment, bool isLast) {
    Color statusColor;
    String statusLabel;
    final status = installment.status.toLowerCase();

    switch (status) {
      case "paid":
        statusColor = AppColors.parentBgColor;
        statusLabel = "Paid";
        break;
      case "pending":
        statusColor = AppColors.orangeColor;
        statusLabel = "Pending";
        break;
      case "overdue":
        statusColor = AppColors.redColor;
        statusLabel = "Overdue";
        break;
      case "partially_paid":
        statusColor = AppColors.orangeColor;
        statusLabel = "Partially Paid";
        break;
      default:
        statusColor = AppColors.orangeColor;
        statusLabel = installment.status;
    }

    return Container(
      decoration: BoxDecoration(
        color: AppColors.bottomBarBackColor.withOpacity(0.3),
        border: Border(
          bottom: BorderSide(
            color: isLast ? Colors.transparent : Colors.white12,
            width: 1,
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Installment ${installment.installmentNumber}",
                  style: AppTextStyle.mediumNormalText.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.white,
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
                    statusLabel,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: statusColor,
                    ),
                  ),
                ),
              ],
            ),
            12.height,
            Row(
              children: [
                Expanded(
                  child: _buildTemplateDetailItem(
                    "Total Amount",
                    "₹${installment.totalAmount}",
                    AppColors.white,
                  ),
                ),
                Expanded(
                  child: _buildTemplateDetailItem(
                    "Remaining",
                    "₹${installment.amount}",
                    (status == "paid" || status == "partially_paid")
                        ? AppColors.parentBgColor
                        : AppColors.orangeColor,
                  ),
                ),
                Expanded(
                  child: _buildTemplateDetailItem(
                    "Due Date",
                    DateTimeConversion.formatBackendDateWithIST(
                        installment.dueDate),
                    status == "overdue" ? AppColors.redColor : AppColors.white,
                  ),
                ),
              ],
            ),
            if (status == "paid" && installment.paymentDate.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Row(
                  children: [
                    Text(
                      "Payment Date: ",
                      style: AppTextStyle.smallNormalText.copyWith(
                        color: AppColors.white.withOpacity(0.7),
                      ),
                    ),
                    Text(
                      DateTimeConversion.formatDateStringsWithIST(
                          installment.paymentDate),
                      style: AppTextStyle.smallNormalText.copyWith(
                        color: AppColors.white,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            if (status != "paid")
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: InkWell(
                  onTap: () => _handlePayNowClick(installment, template),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    width: double.infinity,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.parentBgColor,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      "Pay Now",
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
      ),
    );
  }

  Widget _buildTemplateDetailItem(
      String label, String amount, Color valueColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyle.smallNormalText.copyWith(
            fontSize: 12,
            color: AppColors.white.withOpacity(0.6),
          ),
        ),
        4.height,
        Text(
          amount,
          style: AppTextStyle.smallNormalText.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: valueColor,
          ),
        ),
      ],
    );
  }

  void _handlePayNowClick(dynamic installment, dynamic template) {
    LoggerService.log("=== PAY NOW BUTTON CLICKED (PendingFeesScreen) ===");

    PaymentBottomSheet.show(
      context: context,
      clientId: GetStorage().read(LocalStorageKeyStrings.clientId),
      templateId: template.templeteId,
      feesDetailsId: installment.feesDetailsId ?? "",
      installmentId: installment.id,
      academicSessionId: controller.selectedAcademicSession!.id.toString(),
      amount: double.tryParse(installment.amount.toString()) ?? 0.0,
      referenceId: GetStorage().read(LocalStorageKeyStrings.admissionId),
      userId: GetStorage().read(LocalStorageKeyStrings.loggedInUserId),
      receivedBy: GetStorage().read(LocalStorageKeyStrings.loggedInUserId),
      returnUrl: "",
      installment: installment,
      template: template,
      type: 'academic',
    ).then((_) {
      _onRefresh();
    });
  }
}
