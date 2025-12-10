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
    // Calculate summary
    final int totalInstallments = installments.length;
    final int paidCount = installments.where((i) => i.status?.toLowerCase() == 'paid').length;
    final int pendingCount = installments.where((i) => i.status?.toLowerCase() == 'pending').length;
    
    double totalAmount = 0;
    double paidAmount = 0;
    double pendingAmount = 0;
    
    for (var installment in installments) {
      final total = double.tryParse(installment.totalAmount ?? '0') ?? 0;
      final remaining = double.tryParse(installment.remainingAmount ?? '0') ?? 0;
      totalAmount += total;
      
      if (installment.status?.toLowerCase() == 'paid') {
        paidAmount += total;
      } else {
        pendingAmount += remaining;
      }
    }

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.arrow_back, color: AppColors.white, size: 20),
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Payment Installments',
          style: AppTextStyle.largeHeader.copyWith(
            color: AppColors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: false,
      ),
      body: Column(
        children: [
          _buildSummaryCard(paidAmount, pendingAmount, paidCount, pendingCount),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: installments.length,
              itemBuilder: (context, index) {
                return _InstallmentCard(
                  installment: installments[index],
                  index: index,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(double paidAmount, double pendingAmount, int paidCount, int pendingCount) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.parentBgColor),
        gradient: LinearGradient(
          colors: [
            AppColors.transparent,
            AppColors.transparent,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.transparent,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildSummaryItem(
              'Paid ($paidCount)',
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
            child: _buildSummaryItem(
              'Pending ($pendingCount)',
              '₹${pendingAmount.toStringAsFixed(2)}',
              Icons.pending,
              AppColors.orangeColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(height: 8),
        Text(
          label,
          style: AppTextStyle.smallNormalText.copyWith(
            color: AppColors.white.withOpacity(0.7),
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: AppTextStyle.mediumHeader.copyWith(
            color: AppColors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ],
    );
  }
}

class _InstallmentCard extends StatelessWidget {
  const _InstallmentCard({
    required this.installment,
    required this.index,
  });

  final Datum installment;
  final int index;

  @override
  Widget build(BuildContext context) {
    final String installmentNum = installment.installmentNumber?.toString() ?? '-';
    final String remaining = installment.remainingAmount ?? '0';
    final String total = installment.totalAmount ?? '0';
    final String dueDate = _formatDate(installment.dueDate);
    final String status = installment.status ?? 'Unknown';
    final bool isPaid = status.toLowerCase() == 'paid';
    final bool isPending = status.toLowerCase() == 'pending';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
            // Navigate to detail view or payment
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
                    const SizedBox(width: 12),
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
                          const SizedBox(height: 2),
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
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.backgroundColor.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    children: [
                      _buildInfoRow(
                        Icons.calendar_today,
                        'Due Date',
                        dueDate,
                      ),
                      if (!isPaid) ...[
                        const SizedBox(height: 8),
                        _buildInfoRow(
                          Icons.pending_actions,
                          'Remaining Amount',
                          '₹$remaining',
                        ),
                      ],
                    ],
                  ),
                ),
                if (isPending) ...[
                  const SizedBox(height: 12),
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
                          const SizedBox(width: 8),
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
                if (isPaid) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                    decoration: BoxDecoration(
                      color: AppColors.greenColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColors.greenColor.withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.check_circle,
                          color: AppColors.greenColor,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Payment Completed',
                          style: AppTextStyle.mediumHeader.copyWith(
                            color: AppColors.greenColor,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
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
        Icon(
          icon,
          size: 16,
          color: AppColors.hintTextColor,
        ),
        const SizedBox(width: 8),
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
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.info_outline, color: Colors.white),
            const SizedBox(width: 12),
            const Expanded(
              child: Text('Payment flow not configured'),
            ),
          ],
        ),
        backgroundColor: AppColors.orangeColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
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
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.5), width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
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
  if (date == null) return 'Not specified';
  try {
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${months[date.month - 1]} ${date.day.toString().padLeft(2, '0')}, ${date.year}';
  } catch (_) {
    return 'Not specified';
  }
}