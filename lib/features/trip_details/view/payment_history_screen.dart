import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/features/trip_details/model/payment_summary_model.dart';
import 'package:office_book_app/features/trip_details/model/trip_installment_model.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';
import '../controller/payment_history_controller.dart';
import 'transport_installments_screen.dart';
import 'payment_history_list_screen.dart';
import '../model/payment_history_model.dart';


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
            backgroundColor: AppColors.backgroundColor,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: AppColors.white),
              onPressed: () => Navigator.of(context).pop(),
            ),
            title: Text(
              'Payment History',
              style: AppTextStyle.largeHeader.copyWith(color: AppColors.white),
            ),
          ),
          body: controller.isLoading
              ? const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.parentBgColor,
                  ),
                )
              : SafeArea(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _SummaryRow(summary: controller.summary),
                        const SizedBox(height: 16),
                        _InstallmentSection(controller: controller),
                        const SizedBox(height: 16),
                        _PaymentHistorySection(controller: controller),
                        const SizedBox(height: 12),
                        if (controller.errorMessage != null &&
                            controller.summary == null)
                          Center(
                            child: Text(
                              controller.errorMessage!,
                              style: AppTextStyle.mediumNormalText
                                  .copyWith(color: AppColors.white),
                            ),
                          ),
                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ),
        );
      },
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
            Text(
              'Transport Installments',
              style:
                  AppTextStyle.mediumHeader.copyWith(color: AppColors.white),
            ),
            if (showViewAll)
              TextButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => TransportInstallmentsScreen(
                        installments: controller.installments,
                      ),
                    ),
                  );
                },
                child: const Text('View All'),
              ),
          ],
        ),
        const SizedBox(height: 8),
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
            Text(
              'Payment History',
              style:
                  AppTextStyle.mediumHeader.copyWith(color: AppColors.white),
            ),
            if (showViewAll)
              TextButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => PaymentHistoryListScreen(
                        routeParticipantId: controller.routeParticipantId ?? '',
                      ),
                    ),
                  );
                },
                child: const Text('View All'),
              ),
          ],
        ),
        const SizedBox(height: 8),
        _PaymentHistoryCard(payment: first),
      ],
    );
  }
}

class _PaymentHistoryCard extends StatelessWidget {
  const _PaymentHistoryCard({required this.payment});
  final Payment payment;

  @override
  Widget build(BuildContext context) {
    final String txnId = payment.transactionId ?? '-';
    final String paidAmount = payment.amount?.toString() ?? '-';
    final String paidDate = _formatDate(payment.date);
    final String payType = payment.paymentMode ?? payment.type ?? '-';
    final String status = payment.paymentStatus ?? '-';

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardBackgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divideColor.withOpacity(0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Transaction: $txnId',
                style:
                    AppTextStyle.mediumHeader.copyWith(color: AppColors.white),
              ),
              _StatusChip(label: status),
            ],
          ),
          const SizedBox(height: 10),
          _row('Paid Amount', paidAmount),
          const SizedBox(height: 6),
          _row('Payment Date', paidDate),
          const SizedBox(height: 6),
          _row('Payment Type', payType),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('View Receipt not configured')),
                );
              },
              child: const Text('View Receipt'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTextStyle.smallNormalText
              .copyWith(color: AppColors.hintTextColor),
        ),
        Text(
          value.isEmpty ? '-' : value,
          style: AppTextStyle.mediumHeader.copyWith(
            color: AppColors.white,
          ),
        ),
      ],
    );
  }
}

class _InstallmentCard extends StatelessWidget {
  const _InstallmentCard({
    required this.installment,
  });

  final Datum installment;

  @override
  Widget build(BuildContext context) {
    final String title =
        'Installment ${installment.installmentNumber ?? '-'}';
    final String remaining = installment.remainingAmount ?? '-';
    final String total = installment.totalAmount ?? '-';
    final String dueDate = _formatDate(installment.dueDate);
    final String status = installment.status ?? '-';

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardBackgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divideColor.withOpacity(0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style:
                    AppTextStyle.mediumHeader.copyWith(color: AppColors.white),
              ),
              _StatusChip(label: status),
            ],
          ),
          const SizedBox(height: 10),
          _row('No. of Installment', installment.installmentNumber?.toString() ?? '-'),
          const SizedBox(height: 6),
          _row('Remaining Amount', remaining),
          const SizedBox(height: 6),
          _row('Total Amount', total),
          const SizedBox(height: 6),
          _row('Due Date', dueDate),
          const SizedBox(height: 10),
          if (status.toLowerCase() == 'pending')
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton(
                onPressed: () => _handlePayment(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.parentBgColor,
                  foregroundColor: AppColors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text('Get Payment'),
              ),
            ),
        ],
      ),
    );
  }

  Widget _row(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTextStyle.smallNormalText
              .copyWith(color: AppColors.hintTextColor),
        ),
        Text(
          value.isEmpty ? '-' : value,
          style: AppTextStyle.mediumHeader.copyWith(
            color: AppColors.white,
          ),
        ),
      ],
    );
  }

  void _handlePayment(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Payment flow not configured')),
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
    switch (status) {
      case 'paid':
        color = AppColors.greenColor;
        break;
      case 'pending':
        color = AppColors.orangeColor;
        break;
      default:
        color = AppColors.hintTextColor;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.6)),
      ),
      child: Text(
        label.isEmpty ? '-' : label,
        style: AppTextStyle.smallHeader.copyWith(
          color: color,
          fontSize: 12,
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.summary});

  final Summary? summary;

  @override
  Widget build(BuildContext context) {
    final cards = [
      _SummaryCard(
        title: 'Total Amount',
        value: summary?.totalFees ?? 0,
        valueColor: AppColors.white,
      ),
      _SummaryCard(
        title: 'Fees Paid',
        value: summary?.totalPaid ?? 0,
        valueColor: AppColors.greenColor,
      ),
      _SummaryCard(
        title: 'Fees Pending',
        value: summary?.remainingAmount ?? 0,
        valueColor: AppColors.redColorDark,
      ),
    ];

    return Row(
      children: [
        Expanded(child: cards[0]),
        const SizedBox(width: 12),
        Expanded(child: cards[1]),
        const SizedBox(width: 12),
        Expanded(child: cards[2]),
      ],
    );
  }
}

String _formatDate(DateTime? date) {
  if (date == null) return '-';
  try {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  } catch (_) {
    return '-';
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.title,
    required this.value,
    required this.valueColor,
  });

  final String title;
  final num value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      constraints: const BoxConstraints(minHeight: 110),
      decoration: BoxDecoration(
        color: AppColors.backgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divideColor.withOpacity(0.1)),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 6,
            offset: Offset(0, 2),
          )
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTextStyle.mediumNormalText.copyWith(
              color: AppColors.hintTextColor,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '₹ ${value.toString()}',
            style: AppTextStyle.largeHeader.copyWith(
              color: valueColor,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}


