
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:go_router/go_router.dart';
import 'package:office_book_app/features/fees/controller/fees_details_controller.dart';
import 'package:office_book_app/features/fees/controller/fees_payment_history_controller.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/constants/app_images.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import 'package:office_book_app/utils/date_conversion.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/networks/toast_services/toast_services.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';
import 'package:office_book_app/utils/widgets/backgourn_image_widget.dart';
import 'package:office_book_app/utils/widgets/footer_widget.dart';
import 'package:office_book_app/utils/widgets/user_header_widget.dart';
import 'package:office_book_app/features/payement_gateway/widget/payment_bottom_sheet.dart';
import 'package:office_book_app/utils/logger_service.dart';

class PendingPaymentHistoryScreen extends StatelessWidget {
  const PendingPaymentHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
    final FeesDetailsController feesDetailsController = Get.find<FeesDetailsController>();
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
       if (!feesDetailsController.hasLoadedData) {
         feesDetailsController.fetchFeesTotalDetails();
         feesDetailsController.fetchFeesDetails();
       }
    });

    return Scaffold(
      key: scaffoldKey,
      extendBody: true,
      backgroundColor: AppColors.backgroundColor,
      body: Stack(
        children: [
          const BackgroundImageWidget(
             mobileHeightFactor: 0.25,
            webHeight: 0.2,
            imagePath: AppImages.dashboardScreenBgImage,
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  child: Column(
                    children: [
                      UserHeaderWidget(
                        scaffoldKey: scaffoldKey,
                      ),
                      20.height,
                       Row(
                        children: [
                          IconButton(
                            icon: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppColors.white.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(Icons.arrow_back, color: AppColors.white, size: 20),
                            ),
                            onPressed: () => LocalStorageKeyStrings.appNavKey.currentContext!.pop(),
                          ),
                          10.width,
                          Text(
                            'Pending Payment History',
                            style: AppTextStyle.largeHeader.copyWith(
                              color: AppColors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                        ],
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

                      return RefreshIndicator.adaptive(
                        onRefresh: () async {
                           controller.refreshData();
                           controller.fetchPendingFees();
                        },
                         color: AppColors.parentBgColor,
                        backgroundColor: AppColors.cardBackgroundColor,
                        child: SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _SummaryCards(controller: controller),
                              24.height,
                              _PendingInstallmentSection(controller: controller),
                              24.height,
                              // _PaymentHistorySection(), // Optional: if we want to show history here too, but focus is pending
                              32.height,
                              const FooterWidget(getStart: false),
                            ],
                          ),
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
    );
  }
}

class _SummaryCards extends StatelessWidget {
  const _SummaryCards({required this.controller});

  final FeesDetailsController controller;

  @override
  Widget build(BuildContext context) {
    final summary = controller.feesDetailsTotalResponceModel?.summary;
    final totalAmount = double.tryParse(summary?.totalComponentAmount?.toString() ?? "0") ?? 0.0;
    final paidAmount = double.tryParse(summary?.totalPaidAmount?.toString() ?? "0") ?? 0.0;
    final pendingAmount = double.tryParse(summary?.totalRemainingAmount?.toString() ?? "0") ?? 0.0;

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.parentBgColor),
            gradient: const LinearGradient(
              colors: [
                AppColors.transparent,
                AppColors.transparent,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(
                color: AppColors.transparent,
                blurRadius: 12,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.account_balance_wallet,
                      color: AppColors.white,
                      size: 28,
                    ),
                  ),
                  16.width,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Total Fees',
                          style: AppTextStyle.mediumNormalText.copyWith(
                            color: AppColors.white.withOpacity(0.8),
                            fontSize: 14,
                          ),
                        ),
                        4.height,
                        Text(
                          '₹${totalAmount.toStringAsFixed(2)}',
                          style: AppTextStyle.largeHeader.copyWith(
                            color: AppColors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              20.height,
              Container(
                height: 1,
                color: AppColors.white.withOpacity(0.2),
              ),
              20.height,
              Row(
                children: [
                  Expanded(
                    child: _buildMiniStat(
                      'Paid',
                      '₹${paidAmount.toStringAsFixed(2)}',
                      Icons.check_circle,
                      AppColors.parentBgColor,
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 40,
                    color: AppColors.white.withOpacity(0.2),
                  ),
                  Expanded(
                    child: _buildMiniStat(
                      'Pending',
                      '₹${pendingAmount.toStringAsFixed(2)}',
                      Icons.pending,
                      AppColors.orangeColor,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMiniStat(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        8.height,
        Text(
          label,
          style: AppTextStyle.smallNormalText.copyWith(
            color: AppColors.white.withOpacity(0.7),
            fontSize: 12,
          ),
        ),
        4.height,
        Text(
          value,
          style: AppTextStyle.mediumHeader.copyWith(
            color: AppColors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

class _PendingInstallmentSection extends StatelessWidget {
  const _PendingInstallmentSection({required this.controller});
  final FeesDetailsController controller;

  @override
  Widget build(BuildContext context) {
    List<Map<String, dynamic>> allPendingInstallments = [];
    
    for (var template in controller.feesTemplates) {
      for (var installment in template.installments) {
        if (installment.status.toLowerCase() != 'paid') {
          allPendingInstallments.add({
             'installment': installment,
             'template': template
          });
        }
      }
    }

    if (allPendingInstallments.isEmpty) {
        return Center(
            child: Text(
                "No pending installments found",
                style: AppTextStyle.mediumNormalText.copyWith(color: AppColors.white),
            )
        );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.receipt_long,
                  color: AppColors.white,
                  size: 20,
                ),
                8.width,
                Text(
                  'Pending Installments',
                  style: AppTextStyle.mediumHeader.copyWith(
                    color: AppColors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ],
            ),
          ],
        ),
        12.height,
        ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: allPendingInstallments.length,
            itemBuilder: (context, index) {
                final item = allPendingInstallments[index];
                return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _InstallmentCard(
                        installment: item['installment'] as InstallmentModel,
                        template: item['template'] as FeeTemplateModel,
                        controller: controller
                    ),
                );
            }
        ),
      ],
    );
  }
}

class _InstallmentCard extends StatelessWidget {
  const _InstallmentCard({required this.installment, required this.template, required this.controller});

  final InstallmentModel installment;
  final FeeTemplateModel template;
  final FeesDetailsController controller;

  @override
  Widget build(BuildContext context) {
    final String installmentNum = installment.installmentNumber.toString();
    final String remaining = installment.amount; 

    final String total = installment.totalAmount; 
    final String status = installment.status;
    final bool isPaid = status.toLowerCase() == 'paid';
    final bool isPending = !isPaid;
    
    final String displayAmount = isPaid ? total : remaining;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBackgroundColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isPaid
              ? AppColors.greenColor.withOpacity(0.3)
              : AppColors.divideColor.withOpacity(0.3),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            if (isPending) {
              _handlePayment(context);
            }
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isPaid
                            ? AppColors.greenColor.withOpacity(0.15)
                            : AppColors.orangeColor.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        isPaid ? Icons.check_circle : Icons.schedule,
                        color: isPaid ? AppColors.greenColor : AppColors.orangeColor,
                        size: 24,
                      ),
                    ),
                    12.width,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '₹$displayAmount',
                            style: AppTextStyle.largeHeader.copyWith(
                              color: AppColors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 24,
                            ),
                          ),
                          2.height,
                          Text(
                            'Installment #$installmentNum - ${template.templateName}',
                            style: AppTextStyle.smallNormalText.copyWith(
                              color: AppColors.hintTextColor,
                              fontSize: 12,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    _StatusChip(label: status),
                  ],
                ),
                16.height,
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.backgroundColor.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    children: [
                      _buildInfoRow(Icons.calendar_today, 'Due Date', DateTimeConversion.formatBackendDateWithIST(installment.dueDate)),
                      if (!isPaid) ...[
                        8.height,
                        _buildInfoRow(Icons.pending_actions, 'Remaining', '₹${installment.amount}'),
                      ],
                    ],
                  ),
                ),
                if (isPending) ...[
                  12.height,
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: ElevatedButton(
                      onPressed: () => _handlePayment(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.parentBgColor,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.payment, size: 18),
                          8.width,
                          Text(
                            'Pay Now',
                            style: AppTextStyle.mediumHeader.copyWith(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.hintTextColor),
        8.width,
        Text(
          '$label: ',
          style: AppTextStyle.smallNormalText.copyWith(
            color: AppColors.hintTextColor,
            fontSize: 12,
          ),
        ),
        Expanded(
          child: Text(
            value.isEmpty ? '-' : value,
            style: AppTextStyle.mediumNormalText.copyWith(
              color: AppColors.white,
              fontSize: 13,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  void _handlePayment(BuildContext context) {
    LoggerService.log("=== PAY NOW BUTTON CLICKED (PendingPaymentHistoryScreen) ===");
    
    PaymentBottomSheet.show(
      context: context,
      clientId: GetStorage().read(LocalStorageKeyStrings.clientId),
      templateId: template.templeteId,
      feesDetailsId: installment.feesDetailsId,
      installmentId: installment.id,
      academicSessionId: controller.selectedAcademicSession!.id.toString(),
      amount: double.tryParse(installment.amount) ?? 0.0,
      referenceId: GetStorage().read(LocalStorageKeyStrings.admissionId),
      userId: GetStorage().read(LocalStorageKeyStrings.loggedInUserId),
      receivedBy: GetStorage().read(LocalStorageKeyStrings.loggedInUserId),
      returnUrl: "",
      installment: installment,
      template: template,
      type: 'academic',
    ).then((_) {
      controller.refreshData();
    });
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    final String status = label.toLowerCase();
    Color color;
    IconData icon;
    
    switch (status) {
      case 'paid':
        color = AppColors.greenColor;
        icon = Icons.check_circle;
        break;
      case 'pending':
        color = AppColors.orangeColor;
        icon = Icons.pending;
        break;
      case 'overdue':
        color = AppColors.redColor;
        icon = Icons.error;
        break;
      case 'partially paid': 
      case 'partially_paid':
        color = AppColors.orangeColor;
        icon = Icons.pie_chart;
        break;
      default:
        color = AppColors.hintTextColor;
        icon = Icons.info;
    }
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          4.width,
          Text(
            label.toUpperCase().replaceAll('_', ' '),
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
