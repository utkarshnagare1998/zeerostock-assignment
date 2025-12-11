import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/features/trip_details/model/payment_history_model.dart';
import 'package:office_book_app/features/trip_details/model/payment_summary_model.dart';
import 'package:office_book_app/features/trip_details/model/trip_installment_model.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';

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
                  color: AppColors.white.withOpacity(0.1),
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
                            const SizedBox(height: 24),
                            _InstallmentSection(controller: controller),
                            const SizedBox(height: 24),
                            _PaymentHistorySection(controller: controller),
                            const SizedBox(height: 32),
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
            color: AppColors.hintTextColor.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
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
            gradient: LinearGradient(
              colors: [
                AppColors.transparent,
                AppColors.transparent,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: AppColors.transparent,
                blurRadius: 12,
                offset: const Offset(0, 6),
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
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Total Amount',
                          style: AppTextStyle.mediumNormalText.copyWith(
                            color: AppColors.white.withOpacity(0.8),
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 4),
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
              const SizedBox(height: 20),
              Container(
                height: 1,
                color: AppColors.white.withOpacity(0.2),
              ),
              const SizedBox(height: 20),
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
                Icon(
                  Icons.receipt_long,
                  color: AppColors.white,
                  size: 20,
                ),
                const SizedBox(width: 8),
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
        const SizedBox(height: 12),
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
                Icon(
                  Icons.history,
                  color: AppColors.white,
                  size: 20,
                ),
                const SizedBox(width: 8),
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
        const SizedBox(height: 12),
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
    final String dueDate = _formatDate(installment.dueDate);
    final String status = installment.status ?? 'Unknown';
    final bool isPaid = status.toLowerCase() == 'paid';
    final bool isPending = status.toLowerCase() == 'pending';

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
                      _buildInfoRow(Icons.calendar_today, 'Due Date', dueDate),
                      if (!isPaid) ...[
                        const SizedBox(height: 8),
                        _buildInfoRow(Icons.pending_actions, 'Remaining', '₹$remaining'),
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
        content: const Text('Payment flow not configured'),
        backgroundColor: AppColors.orangeColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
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
                            '₹$paidAmount',
                            style: AppTextStyle.largeHeader.copyWith(
                              color: AppColors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 24,
                            ),
                          ),
                          const SizedBox(height: 2),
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
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.backgroundColor.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    children: [
                      _buildInfoRow(Icons.tag, 'Transaction ID', txnId),
                      const SizedBox(height: 8),
                      _buildInfoRow(Icons.payment, 'Payment Mode', payType),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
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

  void _handleDownloadReceipt(BuildContext context) async {
    if (payment.id == null || payment.id!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Payment ID is missing')),
      );
      return;
    }

    if (routeParticipantId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Route participant ID is missing')),
      );
      return;
    }

    final clientId = GetStorage().read(LocalStorageKeyStrings.clientId)?.toString() ?? '';
    
    if (clientId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Client information is missing')),
      );
      return;
    }

    final controller = PaymentHistoryListController(routeParticipantId: routeParticipantId);
    final success = await controller.downloadReceipt(
      paymentId: payment.id!,
      clientId: clientId,
    );

    // if (!success && context.mounted) {
    //   ScaffoldMessenger.of(context).showSnackBar(
    //     const SnackBar(content: Text('Failed to download receipt')),
    //   );
    // }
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
  if (date == null) return '-';
  try {
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${months[date.month - 1]} ${date.day.toString().padLeft(2, '0')}, ${date.year}';
  } catch (_) {
    return '-';
  }
}