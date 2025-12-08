import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/features/trip_details/model/payment_summary_model.dart';
import 'package:office_book_app/features/trip_details/model/trip_installment_model.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';
import '../controller/payment_history_controller.dart';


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
              : Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _SummaryRow(summary: controller.summary),
                      const SizedBox(height: 16),
                      _InstallmentList(controller: controller),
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
                    ],
                  ),
                ),
        );
      },
    );
  }
}

class _InstallmentList extends StatelessWidget {
  const _InstallmentList({required this.controller});
  final PaymentHistoryController controller;

  @override
  Widget build(BuildContext context) {
    if (controller.installments.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Transport Installments',
          style:
              AppTextStyle.mediumHeader.copyWith(color: AppColors.white),
        ),
        const SizedBox(height: 8),
        ...controller.installments.map(
          (inst) {
            final bool expanded =
                inst.id != null && controller.expandedIds.contains(inst.id);
            return _InstallmentCard(
              installment: inst,
              expanded: expanded,
              onToggle: () => controller.toggleExpand(inst.id),
            );
          },
        ),
      ],
    );
  }
}

class _InstallmentCard extends StatelessWidget {
  const _InstallmentCard({
    required this.installment,
    required this.expanded,
    required this.onToggle,
  });

  final Datum installment;
  final bool expanded;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final String title =
        'Installment ${installment.installmentNumber ?? '-'}';
    final String remaining = installment.remainingAmount ?? '-';
    final String total = installment.totalAmount ?? '-';
    final String dueDate = "";
    final String status = installment.status ?? '-';

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.cardBackgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divideColor),
      ),
      child: Column(
        children: [
          ListTile(
            title: Text(
              title,
              style: AppTextStyle.mediumHeader
                  .copyWith(color: AppColors.white),
            ),
            subtitle: Text(
              'Status: ${status.isEmpty ? '-' : status}',
              style: AppTextStyle.smallNormalText
                  .copyWith(color: AppColors.hintTextColor),
            ),
            trailing: IconButton(
              icon: Icon(
                expanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                color: AppColors.white,
              ),
              onPressed: onToggle,
            ),
          ),
          if (expanded)
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                children: [
                  _row('Remaining Amount', remaining),
                  const SizedBox(height: 6),
                  _row('Total Amount', total),
                  const SizedBox(height: 6),
                  _row('Due Date', dueDate),
                  const SizedBox(height: 10),
                  if ((status.toLowerCase() == 'pending'))
                    SizedBox(
                      width: double.infinity,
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
    // Placeholder: integrate payment flow here when transport payment params are available.
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Payment flow not configured')),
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


