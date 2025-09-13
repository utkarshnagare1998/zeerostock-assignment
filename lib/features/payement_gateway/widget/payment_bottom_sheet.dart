import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controller/payment_controller.dart';
import '../model/payment_credential_model.dart';

class PaymentBottomSheet extends StatelessWidget {
  final String clientId;
  final String templateId;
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

  const PaymentBottomSheet({
    Key? key,
    required this.clientId,
    required this.templateId,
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
  }) : super(key: key);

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
            );
          }
        });

        return Container(
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              _buildHeader(context, controller),
              const SizedBox(height: 20),
              
              // Payment Details
              _buildPaymentDetails(),
              const SizedBox(height: 20),
              
              // Payment Gateway Selection
              _buildPaymentGatewaySection(controller),
              const SizedBox(height: 20),
              
              // Action Buttons
              _buildActionButtons(context, controller),
              const SizedBox(height: 20),
            ],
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
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Select your preferred payment method',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: () => Get.back(),
          icon: const Icon(Icons.close),
        ),
      ],
    );
  }

  Widget _buildPaymentDetails() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Payment Details',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.blue[800],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.green,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  installment?.status ?? 'PENDING',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildDetailRow('Template', template?.templateName ?? 'N/A'),
          _buildDetailRow('Installment', 'Installment ${installment?.installmentNumber ?? 'N/A'}'),
          _buildDetailRow('Amount', '₹${amount.toStringAsFixed(2)}'),
          _buildDetailRow('Due Date', installment?.dueDate ?? 'N/A'),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 14,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 14,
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
            child: CircularProgressIndicator(),
          ),
        );
      }

      if (controller.hasError) {
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.red.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.red.withOpacity(0.3)),
          ),
          child: Column(
            children: [
              Icon(
                Icons.error_outline,
                color: Colors.red[700],
                size: 32,
              ),
              const SizedBox(height: 8),
              Text(
                'Error Loading Payment Gateways',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.red[800],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                controller.errorMessage,
                style: TextStyle(
                  color: Colors.red[600],
                  fontSize: 12,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: () => controller.fetchPaymentCredentials(
                  clientId: clientId,
                  templateId: templateId,
                ),
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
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
          child: Column(
            children: [
              Icon(
                Icons.payment_outlined,
                size: 48,
                color: Colors.grey[400],
              ),
              const SizedBox(height: 12),
              Text(
                'No Payment Gateways Available',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Please contact support for assistance',
                style: TextStyle(
                  color: Colors.grey[500],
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
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: Colors.grey[800],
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
      
      // Check if this provider is supported
      final providerName = credential.paymentCredential.provider.providerName.toLowerCase();
      final isSupported = PaymentController.supportedProviders.contains(providerName);
      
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
                color: isSelected ? Colors.blue : Colors.grey[300]!,
                width: isSelected ? 2 : 1,
              ),
              color: isSelected ? Colors.blue.withOpacity(0.1) : Colors.white,
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isSelected ? Colors.blue : Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.account_balance,
                    color: isSelected ? Colors.white : Colors.grey[600],
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              credential.paymentCredential.name,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: isSelected ? Colors.blue[800] : Colors.grey[800],
                              ),
                            ),
                          ),
                          if (!isSupported)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.orange.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'Limited',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.orange[800],
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        credential.paymentCredential.provider.description,
                        style: TextStyle(
                          fontSize: 12,
                          color: isSelected ? Colors.blue[600] : Colors.grey[600],
                        ),
                      ),
                      if (!isSupported)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            'Alternative payment methods available',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.orange[700],
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                if (isSelected)
                  Icon(
                    Icons.check_circle,
                    color: Colors.blue[600],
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
              onPressed: controller.isLoadingPayment ? null : () => Get.back(),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                side: BorderSide(color: Colors.grey[400]!),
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
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
              ),
              child: controller.isLoadingPayment
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Text(
                      'Pay Now',
                      style: TextStyle(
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
    );

    // Handle different payment states
    if (controller.paymentState == PaymentState.paymentLinkGenerated) {
      Get.back();
      
      // Show success message
      Get.snackbar(
        'Payment Initiated',
        'Redirecting to payment gateway...',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 3),
      );
    } else if (controller.paymentState == PaymentState.unsupportedProvider) {
      // The dialog is already shown by the controller, just keep the bottom sheet open
    } else if (controller.hasError) {
      // Show error message
      Get.snackbar(
        'Payment Error',
        controller.errorMessage,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 5),
      );
    }
  }

  /// Static method to show the payment bottom sheet
  static Future<void> show({
    required BuildContext context,
    required String clientId,
    required String templateId,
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
      ),
    );
  }
}