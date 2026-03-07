import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import '../../../utils/logger_service.dart';
import '../model/payment_credential_model.dart';
import '../repo/payment_repo.dart';
import '../widget/payment_webview_screen.dart';
import 'package:go_router/go_router.dart';

enum PaymentState {
  initial,
  loadingCredentials,
  credentialsLoaded,
  loadingPayment,
  paymentLinkGenerated,
  paymentCompleted,
  paymentFailed,
  paymentCancelled,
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
  final RxString _currentPaymentId = ''.obs;

  // Supported payment providers
  static const List<String> supportedProviders = [
    'hdfc_smart_gateway',
    'easebuzz',
    'payu',
    'razorpay',
    'ccavenue',
    'instamojo',
    'atom',
    // Add more supported providers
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
  String get currentPaymentId => _currentPaymentId.value;

  /// Fetch payment credentials for a template
  Future<void> fetchPaymentCredentials({
    required String clientId,
    String? templateId,
    String? type,
  }) async {
    try {
      _paymentState.value = PaymentState.loadingCredentials;
      _errorMessage.value = '';

      LoggerService.log("=== FETCHING PAYMENT CREDENTIALS ===");
      LoggerService.log("Client ID: $clientId, Template ID: $templateId, Type: $type");

      final response = await _paymentRepo.getPaymentCredentials(
        clientId: clientId,
        templateId: templateId,
        type: type,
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

  /// Generate payment gateway link and launch WebView
  Future<void> processPayment({
    required String feesDetailsId,
    required String installmentId,
    required String academicSessionId,
    required String clientId,
    required double amount,
    required String referenceId,
    required String userId,
    required String receivedBy,
    required dynamic installment,
    required dynamic template,
    String remarks = '',
    String type = 'academic', // Can be 'academic' or 'hostel'
    String? subtype, // e.g., 'gatepass'
    String? paymentMode, // e.g., 'upi'
    String? returnUrl,
    String? requestedBy,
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

      // Generate unique payment ID for tracking
      final paymentId = 'pay_${DateTime.now().millisecondsSinceEpoch}_${referenceId}';
      _currentPaymentId.value = paymentId;

      // Create payment request with proper return URL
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
        subtype: subtype,
        paymentMode: paymentMode,
        requestedBy: requestedBy,
      );

      LoggerService.log("=== PROCESSING PAYMENT ===");
      LoggerService.log("Amount: ₹$amount");
      LoggerService.log("Gateway: ${credential.paymentCredential.name}");
      LoggerService.log("Provider: ${credential.paymentCredential.provider.providerName}");
      LoggerService.log("Payment ID: $paymentId");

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

        // Launch payment WebView
        await _launchPaymentWebView(
          paymentUrl: response.paymentUrl,
          installment: installment,
          template: template,
        );
      } else {
        _handleError(response?.message ?? "Failed to generate payment link");
      }
    } catch (e) {
      _handleError("Error processing payment: $e");
    }
  }

  /// Launch payment WebView
  Future<void> _launchPaymentWebView({
    required String paymentUrl,
    required dynamic installment,
    required dynamic template,
  }) async {
    try {
      LoggerService.log("=== LAUNCHING PAYMENT WEBVIEW ===");
      LoggerService.log("URL: $paymentUrl");

      // Navigate to WebView screen
      final result = await LocalStorageKeyStrings.appNavKey.currentState?.push(
        MaterialPageRoute(
          builder: (_) => PaymentWebViewScreen(
            paymentUrl: paymentUrl,
            paymentId: _currentPaymentId.value,
            amount: _paymentResponse.value?.fineAmount ?? 0.0,
            installmentNumber: 'Installment ${installment?.installmentNumber ?? 'N/A'}',
            templateName: template?.templateName ?? 'N/A',
          ),
        ),
      );


      LoggerService.log("WebView closed, result: $result");

      // Handle the result when WebView is closed
      _handleWebViewClosed(result);

    } catch (e) {
      LoggerService.log("Error launching payment WebView: $e");
      _handleError("Failed to launch payment gateway: $e");
    }
  }

  /// Handle WebView closed event
  void _handleWebViewClosed(dynamic result) {
    LoggerService.log("=== WEBVIEW CLOSED ===");
    LoggerService.log("Result: $result");
    LocalStorageKeyStrings.appNavKey.currentContext?.pop();

    // Reset payment state if no specific result
    if (result == null) {
      _paymentState.value = PaymentState.initial;
    }
  }

  /// Show unsupported payment provider dialog
  void _showUnsupportedPaymentDialog() {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
              'Unable to process payment with the selected gateway at this time.',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.withValues(alpha:0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue.withValues(alpha:0.3)),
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
                  const Text('• Visit the school office for cash payment'),
                  const Text('• Call the accounts department'),
                  const Text('• Use direct bank transfer'),
                  const Text('• Try a different payment gateway'),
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
          OutlinedButton(
            onPressed: () {
              Get.back(); // Close dialog
              resetPaymentState();
            },
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Colors.grey),
            ),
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

  /// Get default return URL for payment gateway
  String _getDefaultReturnUrl(String clientId, String feesDetailsId, String referenceId) {
    // This should be a URL that your backend can handle
    return "https://platform-qa.baap.market/payment-return"
           "?client_id=$clientId"
           "&fees_details_id=$feesDetailsId"
           "&reference_id=$referenceId"
           "&payment_id=${_currentPaymentId.value}";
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
    _currentPaymentId.value = '';
    LoggerService.log("Payment state reset");
  }

  /// Refresh fees data after successful payment
  void refreshFeesData() {
    try {
      // Emit an event or call a refresh method on your fees controller
      LoggerService.log("Triggering fees data refresh");
      
      // Example: If you have a FeesController, refresh it
      // Get.find<FeesController>().refreshData();
      
      // Or you can use GetX's update method to trigger UI updates
      update();
      
    } catch (e) {
      LoggerService.log("Error refreshing fees data: $e");
    }
  }

  /// Check payment status (optional - for polling)
  Future<void> checkPaymentStatus(String paymentId) async {
    try {
      LoggerService.log("=== CHECKING PAYMENT STATUS ===");
      LoggerService.log("Payment ID: $paymentId");

      // If you have an API endpoint to check payment status
      // final status = await _paymentRepo.checkPaymentStatus(paymentId);
      // Handle status accordingly

    } catch (e) {
      LoggerService.log("Error checking payment status: $e");
    }
  }

  /// Retry payment with same credentials
  Future<void> retryPayment({
    required String feesDetailsId,
    required String installmentId,
    required String academicSessionId,
    required String clientId,
    required double amount,
    required String referenceId,
    required String userId,
    required String receivedBy,
    required dynamic installment,
    required dynamic template,
  }) async {
    LoggerService.log("=== RETRYING PAYMENT ===");
    
    // Reset error state
    _errorMessage.value = '';
    
    // Process payment again
    await processPayment(
      feesDetailsId: feesDetailsId,
      installmentId: installmentId,
      academicSessionId: academicSessionId,
      clientId: clientId,
      amount: amount,
      referenceId: referenceId,
      userId: userId,
      receivedBy: receivedBy,
      installment: installment,
      template: template,
    );
  }

  /// Get payment gateway fee (if any)
  double getPaymentGatewayFee(double amount) {
    if (_selectedCredential.value == null) return 0.0;
    
    final credential = _selectedCredential.value!;
    final provider = credential.paymentCredential.provider.providerName.toLowerCase();
    
    // Calculate fees based on provider (example calculation)
    switch (provider) {
      case 'hdfc_smart_gateway':
        return amount * 0.02; // 2% fee
      case 'easebuzz':
        return amount * 0.02; // 2% fee
      case 'payu':
        return amount * 0.018; // 1.8% fee
      case 'razorpay':
        return amount * 0.02; // 2% fee
      default:
        return 0.0;
    }
  }

  /// Get total amount including gateway fees
  double getTotalAmountWithFees(double baseAmount) {
    return baseAmount + getPaymentGatewayFee(baseAmount);
  }

  /// Check if payment gateway charges extra fees
  bool hasPaymentGatewayFees() {
    return getPaymentGatewayFee(100) > 0; // Check with sample amount
  }

  @override
  void onClose() {
    resetPaymentState();
    super.onClose();
  }
}