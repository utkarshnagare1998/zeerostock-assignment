import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import 'package:office_book_app/utils/networks/toast_services/toast_services.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';
import '../controller/payment_controller.dart';
import '../model/payment_credential_model.dart';
class PaymentBottomSheet extends StatelessWidget {
  final String clientId;
  final String? templateId;
  final String feesDetailsId;
  final String installmentId;
  final String academicSessionId;
  final double amount;
  final String referenceId;
  final String userId;
  final String receivedBy;
  final String? returnUrl;
  final dynamic installment;
  final dynamic template;
  final String type; // 'academic' or 'hostel'
  final String? requestedBy;
  final String? subtype; // e.g., 'gatepass'
  final String? paymentMode; // e.g., 'upi'
 
  const PaymentBottomSheet({
    Key? key,
    required this.clientId,
    this.templateId,
    required this.feesDetailsId,
    required this.installmentId,
    required this.academicSessionId,
    required this.amount,
    required this.referenceId,
    required this.userId,
    required this.receivedBy,
    this.returnUrl,
    required this.installment,
    required this.template,
    this.type = 'academic',
    this.requestedBy,
    this.subtype,
    this.paymentMode,
  }) : super(key: key);
 
  // Define theme colors to match your app
  static const Color darkBackground = Color(0xFF1A1B23);
  static const Color cardBackground = Color(0xFF252631);
  static const Color textPrimary = Colors.white;
  static const Color textSecondary = Color(0xFFB0B0B0);
  static const Color borderColor = Color(0xFF3A3B47);
 
  @override
  Widget build(BuildContext context) {
    return GetBuilder<PaymentController>(
      init: PaymentController(),
      builder: (controller) {
        // Fetch payment credentials when bottom sheet opens
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (controller.paymentState == PaymentState.initial) {
            controller.fetchPaymentCredentials(
              clientId: clientId,
              templateId: templateId,
              type: type,
            );
          }
        });
 
        return SafeArea(
          top: false,
          child: Container(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 20,
              bottom: 20 + MediaQuery.of(context).viewInsets.bottom,
            ),
            decoration: const BoxDecoration(
              color: darkBackground,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(context, controller),
                  const SizedBox(height: 20),
                  _buildPaymentDetails(),
                  const SizedBox(height: 20),
                  _buildPaymentGatewaySection(controller),
                  const SizedBox(height: 20),
                  _buildActionButtons(context, controller),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
 
  Widget _buildHeader(BuildContext context, PaymentController controller) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Payment Gateway',
                style: AppTextStyle.mediumNormalText.copyWith(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Select your preferred payment method',
                style: AppTextStyle.mediumNormalText.copyWith(
                  fontSize: 14,
                  color: textSecondary,
                ),
              ),
            ],
          ),
        ),
        // Container(
        //   decoration: BoxDecoration(
        //     color: cardBackground,
        //     borderRadius: BorderRadius.circular(8),
        //   ),
        //   child: IconButton(
        //     onPressed: () => LocalStorageKeyStrings.appNavKey.currentContext?.pop(),
        //     icon: const Icon(
        //       Icons.close,
        //       color: textSecondary,
        //     ),
        //   ),
        // ),
      ],
    );
  }
 
  Widget _buildPaymentDetails() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Payment Details',
                style: AppTextStyle.mediumNormalText.copyWith(
                  fontWeight: FontWeight.bold,
                  color: textPrimary,
                  fontSize: 16,
                ),
              ),
              Container(
                padding:  const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.parentBgColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  installment?.status ?? 'PENDING',
                  style: AppTextStyle.mediumNormalText.copyWith(
                    color: darkBackground,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                   
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildDetailRow('Template', template?.templateName ?? '-'),
          _buildDetailRow('Installment', 'Installment ${installment?.installmentNumber ?? '-'}'),
          _buildDetailRow('Amount', '₹${amount.toStringAsFixed(2)}'),
          _buildDetailRow('Due Date', installment?.dueDate ?? '-'),
        ],
      ),
    );
  }
 
  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTextStyle.mediumNormalText.copyWith(
              color: textSecondary,
              fontSize: 14,
            ),
          ),
          Text(
            value,
            style:AppTextStyle.mediumNormalText.copyWith (
              fontWeight: FontWeight.w500,
              fontSize: 14,
              color: textPrimary,
            ),
          ),
        ],
      ),
    );
  }
 
  Widget _buildPaymentGatewaySection(PaymentController controller) {
    return Obx(() {
      if (controller.isLoadingCredentials) {
        return const Center(
          child: Padding(
            padding: EdgeInsets.all(20),
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.parentBgColor),
            ),
          ),
        );
      }
 
      if (controller.hasError) {
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cardBackground,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.red.withValues(alpha:0.5)),
          ),
          child: Column(
            children: [
              const Icon(
                Icons.error_outline,
                color: Colors.redAccent,
                size: 32,
              ),
              const SizedBox(height: 8),
              Text(
                'Error Loading Payment Gateways',
                style: AppTextStyle.mediumNormalText.copyWith(
                  fontWeight: FontWeight.bold,
                  color: textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                controller.errorMessage,
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: textSecondary,
                  fontSize: 12,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: () => controller.fetchPaymentCredentials(
                  clientId: clientId,
                  templateId: templateId,
                  type: type,
                ),
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        );
      }
 
      if (controller.paymentCredentials.isEmpty) {
        return Container(
          padding: const EdgeInsets.all(20),
          child:  Column(
            children: [
              const Icon(
                Icons.payment_outlined,
                size: 48,
                color: textSecondary,
              ),
              const SizedBox(height: 12),
              Text(
                'No Payment Gateways Available',
                style: AppTextStyle.mediumNormalText.copyWith(
                  fontWeight: FontWeight.bold,
                  color: textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Please contact support for assistance',
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: textSecondary,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        );
      }
 
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Select Payment Gateway',
            style: AppTextStyle.mediumNormalText.copyWith(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          ...controller.paymentCredentials.map(
            (credential) => _buildGatewayTile(controller, credential),
          ),
        ],
      );
    });
  }
 
  Widget _buildGatewayTile(PaymentController controller, PaymentCredentialData credential) {
    return Obx(() {
      final isSelected = controller.selectedCredential?.paymentCredential.id ==
                       credential.paymentCredential.id;
     
      return Container(
        margin: const EdgeInsets.only(bottom: 8),
        child: InkWell(
          onTap: () => controller.selectPaymentCredential(credential),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected ? AppColors.parentBgColor : borderColor,
                width: isSelected ? 2 : 1,
              ),
              color: isSelected ? AppColors.parentBgColor.withValues(alpha:0.1) : cardBackground,
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.parentBgColor : borderColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.account_balance,
                    color: isSelected ? darkBackground : textSecondary,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                              credential.paymentCredential.name,
                        style: AppTextStyle.mediumNormalText.copyWith(
                                fontWeight: FontWeight.bold,
                          color: isSelected ? AppColors.parentBgColor : textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        credential.paymentCredential.provider.description,
                        style: AppTextStyle.mediumNormalText.copyWith(
                          fontSize: 12,
                          color: textSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
                if (isSelected)
                  const Icon(
                    Icons.check_circle,
                    color: AppColors.parentBgColor,
                  ),
              ],
            ),
          ),
        ),
      );
    });
  }
 
  Widget _buildActionButtons(BuildContext context, PaymentController controller) {
    return Obx(() {
      return Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: controller.isLoadingPayment ? null : () =>LocalStorageKeyStrings.appNavKey.currentContext?.pop(),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                side: const BorderSide(color: borderColor),
                foregroundColor: textSecondary,
                disabledForegroundColor: textSecondary,
              ),
              child: const Text('Cancel'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: ElevatedButton(
              onPressed: (controller.selectedCredential != null && !controller.isLoadingPayment)
                  ? () => _handlePaymentProcess(controller)
                  : null,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: AppColors.parentBgColor,
                foregroundColor: darkBackground,
                disabledBackgroundColor: borderColor,
              ),
              child: controller.isLoadingPayment
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(darkBackground),
                      ),
                    )
                  :  Text(
                      'Pay Now',
                      style: AppTextStyle.mediumNormalText.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
            ),
          ),
        ],
      );
    });
  }
 
  Future<void> _handlePaymentProcess(PaymentController controller) async {
    await controller.processPayment(
      feesDetailsId: feesDetailsId,
      installmentId: installmentId,
      academicSessionId: academicSessionId,
      clientId: clientId,
      amount: amount,
      referenceId: referenceId,
      userId: userId,
      receivedBy: receivedBy,
      returnUrl: returnUrl,
      type: type,
      requestedBy: requestedBy,
      subtype: subtype,
      paymentMode: paymentMode,
      installment: null,
      template: null,
    );
    // Close bottom sheet after successful payment initiation
    if (controller.paymentState == PaymentState.paymentLinkGenerated) {
      // Show success message
      ToastServices.success(
        'Payment Initiated',
        'Redirecting to payment gateway...',
      );
    } else if (controller.hasError) {
      // Show error message
      // ToastServices.error(
      //   'Payment Error',
      //   controller.errorMessage,
      // );
    }
  }
 
  /// Static method to show the payment bottom sheet
  static Future<void> show({
    required BuildContext context,
    required String clientId,
    String? templateId,
    required String feesDetailsId,
    required String installmentId,
    required String academicSessionId,
    required double amount,
    required String referenceId,
    required String userId,
    required String receivedBy,
    String? returnUrl,
    required dynamic installment,
    required dynamic template,
    String type = 'academic',
    String? requestedBy,
    String? subtype,
    String? paymentMode,
  }) async {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => PaymentBottomSheet(
        clientId: clientId,
        templateId: templateId,
        feesDetailsId: feesDetailsId,
        installmentId: installmentId,
        academicSessionId: academicSessionId,
        amount: amount,
        referenceId: referenceId,
        userId: userId,
        receivedBy: receivedBy,
        returnUrl: returnUrl,
        installment: installment,
        template: template,
        type: type,
        requestedBy: requestedBy,
        subtype: subtype,
        paymentMode: paymentMode,
      ),
    );
  }
}
 