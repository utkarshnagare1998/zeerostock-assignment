import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../utils/logger_service.dart';
import '../model/payment_credential_model.dart';
import '../repo/payment_repo.dart';

enum PaymentState {
  initial,
  loadingCredentials,
  credentialsLoaded,
  loadingPayment,
  paymentLinkGenerated,
  unsupportedProvider,
  error,
}

class PaymentController extends GetxController {
  final PaymentRepo _paymentRepo = PaymentRepo();

  // Observable variables
  final Rx<PaymentState> _paymentState = PaymentState.initial.obs;
  final RxList<PaymentCredentialData> _paymentCredentials = <PaymentCredentialData>[].obs;
  final Rx<PaymentCredentialData?> _selectedCredential = Rx<PaymentCredentialData?>(null);
  final RxString _errorMessage = ''.obs;
  final Rx<PaymentGatewayResponse?> _paymentResponse = Rx<PaymentGatewayResponse?>(null);

  // Supported payment providers (add more as needed)
  static const List<String> supportedProviders = [
    'hdfc_smart_gateway',
    // Add other supported providers here
  ];

  // Getters
  PaymentState get paymentState => _paymentState.value;
  List<PaymentCredentialData> get paymentCredentials => _paymentCredentials;
  PaymentCredentialData? get selectedCredential => _selectedCredential.value;
  String get errorMessage => _errorMessage.value;
  PaymentGatewayResponse? get paymentResponse => _paymentResponse.value;
  bool get isLoadingCredentials => _paymentState.value == PaymentState.loadingCredentials;
  bool get isLoadingPayment => _paymentState.value == PaymentState.loadingPayment;
  bool get hasError => _paymentState.value == PaymentState.error;
  bool get isUnsupportedProvider => _paymentState.value == PaymentState.unsupportedProvider;

  /// Fetch payment credentials for a template
  Future<void> fetchPaymentCredentials({
    required String clientId,
    required String templateId,
  }) async {
    try {
      _paymentState.value = PaymentState.loadingCredentials;
      _errorMessage.value = '';

      LoggerService.log("=== FETCHING PAYMENT CREDENTIALS ===");
      LoggerService.log("Client ID: $clientId, Template ID: $templateId");

      final response = await _paymentRepo.getPaymentCredentials(
        clientId: clientId,
        templateId: templateId,
      );

      if (response != null && response.success) {
        _paymentCredentials.assignAll(response.data);
        _paymentState.value = PaymentState.credentialsLoaded;
        
        // Auto-select first credential if available
        if (_paymentCredentials.isNotEmpty) {
          _selectedCredential.value = _paymentCredentials.first;
        }

        LoggerService.log("Payment credentials loaded successfully: ${_paymentCredentials.length} credentials");
      } else {
        _handleError("Failed to load payment credentials");
      }
    } catch (e) {
      _handleError("Error fetching payment credentials: $e");
    }
  }

  /// Select a payment credential
  void selectPaymentCredential(PaymentCredentialData credential) {
    _selectedCredential.value = credential;
    LoggerService.log("Selected payment credential: ${credential.paymentCredential.name}");
  }

  /// Check if provider is supported
  bool _isProviderSupported(String providerName) {
    return supportedProviders.contains(providerName.toLowerCase());
  }

  /// Generate payment gateway link and launch payment
  Future<void> processPayment({
    required String feesDetailsId,
    required String installmentId,
    required String academicSessionId,
    required String clientId,
    required double amount,
    required String referenceId,
    required String userId,
    required String receivedBy,
    String remarks = '',
    String type = 'academic', // Can be 'academic' or 'hostel'
    String? returnUrl,
  }) async {
    try {
      if (_selectedCredential.value == null) {
        _handleError("Please select a payment gateway");
        return;
      }

      final credential = _selectedCredential.value!;
      final providerName = credential.paymentCredential.provider.providerName.toLowerCase();

      LoggerService.log("=== CHECKING PROVIDER SUPPORT ===");
      LoggerService.log("Provider Name: $providerName");
      LoggerService.log("Is Supported: ${_isProviderSupported(providerName)}");

      // Check if provider is supported
      if (!_isProviderSupported(providerName)) {
        _paymentState.value = PaymentState.unsupportedProvider;
        _showUnsupportedPaymentDialog();
        return;
      }

      _paymentState.value = PaymentState.loadingPayment;
      _errorMessage.value = '';

      // Create payment request
      final paymentRequest = PaymentGatewayRequest(
        feesDetailsId: feesDetailsId,
        installmentId: installmentId,
        academicSessionId: academicSessionId,
        clientId: clientId,
        amount: amount,
        remarks: remarks,
        date: DateTime.now().toIso8601String(),
        returnUrl: returnUrl ?? _getDefaultReturnUrl(clientId, feesDetailsId, referenceId),
        gateway: credential.paymentCredential.name,
        providerId: credential.paymentCredential.provider.id,
        paymentCredentialId: credential.paymentCredential.id,
        paymentCredentialName: credential.paymentCredential.name,
        referenceId: referenceId,
        userId: userId,
        receivedBy: receivedBy,
        type: type,
      );

      LoggerService.log("=== PROCESSING PAYMENT ===");
      LoggerService.log("Amount: ₹$amount");
      LoggerService.log("Gateway: ${credential.paymentCredential.name}");
      LoggerService.log("Provider: ${credential.paymentCredential.provider.providerName}");

      final response = await _paymentRepo.generatePaymentGatewayLink(
        clientId: clientId,
        providerName: credential.paymentCredential.provider.providerName,
        request: paymentRequest,
      );

      if (response != null && response.success) {
        _paymentResponse.value = response;
        _paymentState.value = PaymentState.paymentLinkGenerated;
        
        LoggerService.log("Payment link generated successfully");
        LoggerService.log("Payment ID: ${response.paymentId}");
        LoggerService.log("Payment URL: ${response.paymentUrl}");

        // Launch payment URL based on provider
        await _handleProviderSpecificLaunch(providerName, response.paymentUrl);
      } else {
        _handleError(response?.message ?? "Failed to generate payment link");
      }
    } catch (e) {
      _handleError("Error processing payment: $e");
    }
  }

  /// Handle provider-specific URL launching
  Future<void> _handleProviderSpecificLaunch(String providerName, String paymentUrl) async {
    switch (providerName.toLowerCase()) {
      case 'hdfc_smart_gateway':
        await _launchPaymentUrl(paymentUrl);
        break;
      default:
        _showUnsupportedPaymentDialog();
    }
  }

  /// Launch payment URL using url_launcher
  Future<void> _launchPaymentUrl(String paymentUrl) async {
    try {
      LoggerService.log("=== LAUNCHING PAYMENT URL ===");
      LoggerService.log("URL: $paymentUrl");

      final Uri uri = Uri.parse(paymentUrl);
      
      if (await canLaunchUrl(uri)) {
        await launchUrl(
          uri,
          mode: LaunchMode.externalApplication,
          webViewConfiguration: const WebViewConfiguration(
            enableJavaScript: true,
          ),
        );
        LoggerService.log("Payment URL launched successfully");
      } else {
        throw 'Could not launch payment URL: $paymentUrl';
      }
    } catch (e) {
      LoggerService.log("Error launching payment URL: $e");
      _handleError("Failed to launch payment gateway: $e");
    }
  }

  /// Show unsupported payment provider dialog
  void _showUnsupportedPaymentDialog() {
    Get.dialog(
      AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.warning_amber, color: Colors.orange, size: 28),
            SizedBox(width: 12),
            Text('Payment Not Available'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Unable to process payment with the selected gateway.',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue.withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Alternative Payment Options:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text('• Visit the school office'),
                  const Text('• Call the accounts department'),
                  const Text('• Use online banking transfer'),
                  const SizedBox(height: 8),
                  if (_selectedCredential.value != null)
                    Text(
                      'Selected Gateway: ${_selectedCredential.value!.paymentCredential.name}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Get.back(); // Close dialog
              resetPaymentState();
            },
            child: const Text('Try Different Gateway'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back(); // Close dialog
              Get.back(); // Close bottom sheet
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
            ),
            child: const Text('OK'),
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }

  /// Get default return URL
  String _getDefaultReturnUrl(String clientId, String feesDetailsId, String referenceId) {
    return "https://platform-qa.baap.market/edit-admission/fees-details"
           "?client_id=$clientId"
           "&templateId=$feesDetailsId"
           "&admissionId=$referenceId";
  }

  /// Handle errors
  void _handleError(String message) {
    _errorMessage.value = message;
    _paymentState.value = PaymentState.error;
    LoggerService.log("Payment Error: $message");
  }

  /// Reset payment state
  void resetPaymentState() {
    _paymentState.value = PaymentState.initial;
    _paymentCredentials.clear();
    _selectedCredential.value = null;
    _errorMessage.value = '';
    _paymentResponse.value = null;
  }

  /// Retry payment process
  Future<void> retryPayment() async {
    if (_paymentResponse.value != null) {
      await _launchPaymentUrl(_paymentResponse.value!.paymentUrl);
    }
  }

  @override
  void onClose() {
    resetPaymentState();
    super.onClose();
  }
}