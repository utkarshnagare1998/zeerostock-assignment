import 'package:flutter/material.dart';
import 'package:office_book_app/features/trip_details/model/trip_installment_model.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';


class TransportInstallmentsScreen extends StatelessWidget {
  const TransportInstallmentsScreen({
    super.key,
    required this.installments,
  });

  final List<Datum> installments;

  @override
  Widget build(BuildContext context) {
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
          'All Installments',
          style: AppTextStyle.largeHeader.copyWith(color: AppColors.white),
        ),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: installments.length,
        itemBuilder: (context, index) {
          return _InstallmentCard(
            installment: installments[index],
          );
        },
      ),
    );
  }
}

class _InstallmentCard extends StatelessWidget {
  const _InstallmentCard({required this.installment});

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

String _formatDate(DateTime? date) {
  if (date == null) return '-';
  try {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  } catch (_) {
    return '-';
  }
}
