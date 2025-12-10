import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/features/trip_details/model/payment_history_model.dart';
import 'package:office_book_app/utils/date_conversion.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';
import '../controller/payment_history_list_controller.dart';
import 'payment_history_screen.dart';

class PaymentHistoryListScreen extends StatelessWidget {
  const PaymentHistoryListScreen({super.key, required this.routeParticipantId});

  final String routeParticipantId;

  @override
  Widget build(BuildContext context) {
    return GetBuilder<PaymentHistoryListController>(
      init: PaymentHistoryListController(routeParticipantId: routeParticipantId),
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
                  child: controller.payments.isEmpty
                      ? Center(
                          child: Text(
                            controller.errorMessage ?? 'No payment history found.',
                            style: AppTextStyle.mediumNormalText
                                .copyWith(color: AppColors.white),
                          ),
                        )
                      : ListView.builder(
                          itemCount: controller.payments.length,
                          itemBuilder: (context, index) {
                            return _PaymentHistoryCard(
                              payment: controller.payments[index],
                            );
                          },
                        ),
                ),
        );
      },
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
    // final String paidDate = _formatDate(payment.date);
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
          _row('Payment Date', DateTimeConversion.formatDateString(payment.date.toString())),
          const SizedBox(height: 6),
          _row('Payment Type', payType),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () {
                // TODO: integrate receipt view using existing implementation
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

