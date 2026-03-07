import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/features/trip_details/model/payment_history_model.dart';
import 'package:office_book_app/features/trip_details/model/payment_summary_model.dart';
import 'package:office_book_app/features/trip_details/model/trip_installment_model.dart';
import 'package:office_book_app/features/payement_gateway/widget/payment_bottom_sheet.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import 'package:office_book_app/utils/date_conversion.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/networks/toast_services/toast_services.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';
import '../controller/payment_history_controller.dart';
import '../controller/payment_history_list_controller.dart';
import 'transport_installments_screen.dart';
import 'payment_history_list_screen.dart';

class PaymentHistoryScreen extends StatelessWidget {
  const PaymentHistoryScreen({super.key, required this.routeId});

  final String routeId;

  @override
  Widget build(BuildContext context) {
    return GetBuilder<PaymentHistoryController>(
      init: PaymentHistoryController(routeId: routeId),
      builder: (controller) {
        return Scaffold(
          backgroundColor: AppColors.backgroundColor,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.white.withValues(alpha:0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.arrow_back, color: AppColors.white, size: 20),
              ),
              onPressed: () => Navigator.of(context).pop(),
            ),
            title: Text(
              'Payment Overview',
              style: AppTextStyle.largeHeader.copyWith(
                color: AppColors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            centerTitle: false,
          ),
          body: controller.isLoading
              ? const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.parentBgColor,
                  ),
                )
              : controller.summary == null && controller.errorMessage != null
                  ? _buildErrorState(controller.errorMessage!)
                  : SafeArea(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _SummaryCards(summary: controller.summary),
                            24.height,
                            _InstallmentSection(controller: controller),
                            24.height,
                            _PaymentHistorySection(controller: controller),
                             32.height,
                          ],
                        ),
                      ),
                    ),
        );
      },
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 80,
            color: AppColors.hintTextColor.withValues(alpha:0.5),
          ),
           16.height,
          Text(
            message,
            style: AppTextStyle.mediumNormalText.copyWith(
              color: AppColors.hintTextColor,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _SummaryCards extends StatelessWidget {
  const _SummaryCards({required this.summary});

  final Summary? summary;

  @override
  Widget build(BuildContext context) {
    final totalAmount = summary?.totalFees ?? 0;
    final paidAmount = summary?.totalPaid ?? 0;
    final pendingAmount = summary?.remainingAmount ?? 0;

    return Column(
      children: [
        // Large Total Card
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
                      color: AppColors.white.withValues(alpha:0.15),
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
                          'Total Amount',
                          style: AppTextStyle.mediumNormalText.copyWith(
                            color: AppColors.white.withValues(alpha:0.8),
                            fontSize: 14,
                          ),
                        ),
                        4.height,                        Text(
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
                color: AppColors.white.withValues(alpha:0.2),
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
                    color: AppColors.white.withValues(alpha:0.2),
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
            color: AppColors.white.withValues(alpha:0.7),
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

class _InstallmentSection extends StatelessWidget {
  const _InstallmentSection({required this.controller});
  final PaymentHistoryController controller;

  @override
  Widget build(BuildContext context) {
    if (controller.installments.isEmpty) return const SizedBox.shrink();

    final Datum first = controller.installments.first;
    final bool showViewAll = controller.installments.length > 1;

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
                  'Transport Installments',
                  style: AppTextStyle.mediumHeader.copyWith(
                    color: AppColors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ],
            ),
            if (showViewAll)
              TextButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => TransportInstallmentsScreen(
                        installments: controller.installments,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.arrow_forward, size: 16),
                label: const Text('View All'),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.parentBgColor,
                ),
              ),
          ],
        ),
        12.height,
        _InstallmentCard(installment: first),
      ],
    );
  }
}

class _PaymentHistorySection extends StatelessWidget {
  const _PaymentHistorySection({required this.controller});
  final PaymentHistoryController controller;

  @override
  Widget build(BuildContext context) {
    if (controller.payments.isEmpty || (controller.routeParticipantId ?? '').isEmpty) {
      return const SizedBox.shrink();
    }

    final Payment first = controller.payments.first;
    final bool showViewAll = controller.payments.length > 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.history,
                  color: AppColors.white,
                  size: 20,
                ),
                8.width,
                Text(
                  'Payment History',
                  style: AppTextStyle.mediumHeader.copyWith(
                    color: AppColors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ],
            ),
            if (showViewAll)
              TextButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => PaymentHistoryListScreen(
                        routeParticipantId: controller.routeParticipantId ?? '',
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.arrow_forward, size: 16),
                label: const Text('View All'),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.parentBgColor,
                ),
              ),
          ],
        ),
        12.height,
        _PaymentHistoryCard(
          payment: first,
          routeParticipantId: controller.routeParticipantId ?? '',
        ),
      ],
    );
  }
}

class _InstallmentCard extends StatelessWidget {
  const _InstallmentCard({required this.installment});

  final Datum installment;

  @override
  Widget build(BuildContext context) {
    final String installmentNum = installment.installmentNumber?.toString() ?? '-';
    final String remaining = installment.remainingAmount ?? '0';
    final String total = installment.totalAmount ?? '0';
    // final String dueDate = _formatDate(installment.dueDate);
    final String status = installment.status ?? 'Unknown';
    final bool isPaid = status.toLowerCase() == 'paid';
    final bool isPending = status.toLowerCase() == 'pending';

    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBackgroundColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isPaid
              ? AppColors.greenColor.withValues(alpha:0.3)
              : AppColors.divideColor.withValues(alpha:0.3),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha:0.1),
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
                            ? AppColors.greenColor.withValues(alpha:0.15)
                            : AppColors.orangeColor.withValues(alpha:0.15),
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
                            '₹$total',
                            style: AppTextStyle.largeHeader.copyWith(
                              color: AppColors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 24,
                            ),
                          ),
                          2.height,
                          Text(
                            'Installment #$installmentNum',
                            style: AppTextStyle.smallNormalText.copyWith(
                              color: AppColors.hintTextColor,
                              fontSize: 12,
                            ),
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
                    color: AppColors.backgroundColor.withValues(alpha:0.5),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    children: [
                      _buildInfoRow(Icons.calendar_today, 'Due Date', DateTimeConversion.formatBackendDateWithIST(installment.dueDate.toString())),
                      if (!isPaid) ...[
                        8.height,
                        _buildInfoRow(Icons.pending_actions, 'Remaining', '₹$remaining'),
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
                            'Make Payment',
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
    if ((installment.routeParticipantId ?? '').isEmpty) {
      ToastServices.error('Error', 'Route participant information is missing.');
      return;
    }

    final String? userId = GetStorage().read(LocalStorageKeyStrings.loggedInUserId)?.toString();
    if (userId == null || userId.isEmpty) {
      ToastServices.error('Error', 'User information is missing. Please login again.');
      return;
    }

    final String? clientId = GetStorage().read(LocalStorageKeyStrings.clientId)?.toString();
    if (clientId == null || clientId.isEmpty) {
      ToastServices.error('Error', 'Client information is missing. Please login again.');
      return;
    }

    final double amount = double.tryParse(installment.remainingAmount ?? '0') ?? 0.0;
    if (amount <= 0) {
      ToastServices.error('Error', 'Invalid payment amount.');
      return;
    }

    PaymentBottomSheet.show(
      context: context,
      clientId: clientId,
      feesDetailsId: '',
      installmentId: installment.id ?? '',
      academicSessionId: '',
      amount: amount,
      referenceId: installment.routeParticipantId!,
      userId: userId,
      receivedBy: userId,
      type: 'transport',
      requestedBy: userId,
      installment: null,
      template: null,
      templateId: null,
      returnUrl: null,
      subtype: null,
      paymentMode: null,
    );
  }
}

class _PaymentHistoryCard extends StatelessWidget {
  const _PaymentHistoryCard({
    required this.payment,
    required this.routeParticipantId,
  });
  final Payment payment;
  final String routeParticipantId;

  @override
  Widget build(BuildContext context) {
    final String txnId = payment.transactionId ?? '-';
    final String paidAmount = payment.amount?.toString() ?? '0';
    final String paidDate = _formatDate(payment.date);
    final String payType = payment.paymentMode ?? payment.type ?? '-';
    final String status = payment.paymentStatus ?? '-';
    final bool isPaid = status.toLowerCase() == 'paid';

    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBackgroundColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isPaid 
              ? AppColors.greenColor.withValues(alpha:0.3)
              : AppColors.divideColor.withValues(alpha:0.3),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha:0.1),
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
                            ? AppColors.greenColor.withValues(alpha:0.15)
                            : AppColors.orangeColor.withValues(alpha:0.15),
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
                            '₹$paidAmount',
                            style: AppTextStyle.largeHeader.copyWith(
                              color: AppColors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 24,
                            ),
                          ),
                          2.height,
                          Text(
                            paidDate,
                            style: AppTextStyle.smallNormalText.copyWith(
                              color: AppColors.hintTextColor,
                              fontSize: 12,
                            ),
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
                    color: AppColors.backgroundColor.withValues(alpha:0.5),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    children: [
                      _buildInfoRow(Icons.tag, 'Transaction ID', txnId),
                      8.height,
                      _buildInfoRow(Icons.payment, 'Payment Mode', payType),
                    ],
                  ),
                ),
                12.height,
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton.icon(
                      onPressed: () => _handleDownloadReceipt(context),
                      icon: const Icon(Icons.receipt, size: 18),
                      label: const Text('Download Receipt'),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.parentBgColor,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      ),
                    ),
                  ],
                ),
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

  void _handleDownloadReceipt(BuildContext context) async {
    if (payment.id == null || payment.id!.isEmpty) {
      ToastServices.error('Download Failed', 'Payment ID is missing');
      return;
    }

    if (routeParticipantId.isEmpty) {
      ToastServices.error('Download Failed', 'Route participant ID is missing');
      return;
    }

    final clientId = GetStorage().read(LocalStorageKeyStrings.clientId)?.toString() ?? '';
    
    if (clientId.isEmpty) {
      ToastServices.error('Download Failed', 'Client information is missing');
      return;
    }

    final controller = PaymentHistoryListController(routeParticipantId: routeParticipantId);
    await controller.downloadReceipt(
      paymentId: payment.id!,
      clientId: clientId,
    );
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
      default:
        color = AppColors.hintTextColor;
        icon = Icons.info;
    }
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha:0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha:0.5), width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          4.width,
          Text(
            label.isEmpty ? '-' : label.toUpperCase(),
            style: AppTextStyle.smallHeader.copyWith(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}

String _formatDate(DateTime? date) {
  if (date == null) return '-';
  try {
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${months[date.month - 1]} ${date.day.toString().padLeft(2, '0')}, ${date.year}';
  } catch (_) {
    return '-';
  }
}