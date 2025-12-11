import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/features/trip_details/model/payment_history_model.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import 'package:office_book_app/utils/date_conversion.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';
import '../controller/payment_history_list_controller.dart';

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
              'Payment History',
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
              : controller.payments.isEmpty
                  ? _buildEmptyState(controller.errorMessage)
                  : Column(
                      children: [
                        _buildSummaryCard(controller),
                        Expanded(
                          child: ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: controller.payments.length,
                            itemBuilder: (context, index) {
                              return _PaymentHistoryCard(
                                payment: controller.payments[index],
                                index: index,
                                routeParticipantId: routeParticipantId,
                              );
                            },
                          ),
                        ),
                      ],
                    ),
        );
      },
    );
  }

  Widget _buildSummaryCard(PaymentHistoryListController controller) {
    final totalPaid = controller.payments
        .where((p) => p.paymentStatus?.toLowerCase() == 'paid')
        .fold<double>(0, (sum, p) => sum + (p.amount ?? 0));
    
    final pendingAmount = controller.payments
        .where((p) => p.paymentStatus?.toLowerCase() == 'pending')
        .fold<double>(0, (sum, p) => sum + (p.amount ?? 0));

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
              'Total Paid',
              '₹${totalPaid.toStringAsFixed(2)}',
              Icons.check_circle,
              AppColors.parentBgColor,
            ),
          ),
          // Container(
          //   width: 1,
          //   height: 40,
          //   color: AppColors.white.withOpacity(0.2),
          // ),
          // Expanded(
          //   child: _buildSummaryItem(
          //     'Pending',
          //     '₹${pendingAmount.toStringAsFixed(2)}',
          //     Icons.pending,
          //     AppColors.orangeColor,
          //   ),
          // ),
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

  Widget _buildEmptyState(String? errorMessage) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.receipt_long_outlined,
            size: 80,
            color: AppColors.hintTextColor.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            errorMessage ?? 'No payment history found',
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

class _PaymentHistoryCard extends StatelessWidget {
  const _PaymentHistoryCard({
    required this.payment,
    required this.index,
    required this.routeParticipantId,
  });
  
  final Payment payment;
  final int index;
  final String routeParticipantId;

  @override
  Widget build(BuildContext context) {
    final String txnId = payment.transactionId ?? '-';
    final String paidAmount = payment.amount?.toString() ?? '0';
    final String payType = payment.paymentMode ?? payment.type ?? '-';
    final String status = payment.paymentStatus ?? '-';
    final bool isPaid = status.toLowerCase() == 'paid';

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
                            DateTimeConversion.formatDateString(
                              payment.date.toString(),
                            ),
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
                        Icons.tag,
                        'Transaction ID',
                        txnId,
                      ),
                      const SizedBox(height: 8),
                      _buildInfoRow(
                        Icons.payment,
                        'Payment Mode',
                        payType,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton.icon(
                      onPressed: () => _handleDownloadReceipt(context),
                      icon: const Icon(
                        Icons.receipt,
                        size: 18,
                      ),
                      label: const Text('Download Receipt'),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.parentBgColor,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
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

  void _handleDownloadReceipt(BuildContext context) async {
    if (payment.id == null || payment.id!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Payment ID is missing')),
      );
      return;
    }

    final controller = Get.find<PaymentHistoryListController>();
    final clientId = GetStorage().read(LocalStorageKeyStrings.clientId)?.toString() ?? '';
    
    if (clientId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Client information is missing')),
      );
      return;
    }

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