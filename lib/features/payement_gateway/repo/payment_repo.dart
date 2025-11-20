import '../../../utils/dependency_locator.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/networks/network_service.dart';
import '../model/payment_credential_model.dart';

/// Abstract interface for payment repository operations
abstract class IPaymentRepo {
  /// Get payment credentials for a specific client and template
  Future<PaymentCredentialResponse?> getPaymentCredentials({
    required String clientId,
    String? templateId,
    String? type,
  });

  /// Generate payment gateway link for processing payments
  Future<PaymentGatewayResponse?> generatePaymentGatewayLink({
    required String clientId,
    required String providerName,
    required PaymentGatewayRequest request,
  });
}

/// Implementation of payment repository with network service integration
class PaymentRepo implements IPaymentRepo {
  // Singleton pattern implementation
  static final PaymentRepo _instance = PaymentRepo._internal();
  PaymentRepo._internal();
  factory PaymentRepo() => _instance;

  // Network service dependency
  final NetworkService _networkService = getIt<NetworkService>();

  /// API endpoints
  static const String _paymentCredentialsEndpoint = "auth/api/client-payment-credentials";
  static const String _paymentGatewayEndpoint = "auth/api/payment-gateway";

  @override
  Future<PaymentCredentialResponse?> getPaymentCredentials({
    required String clientId,
    String? templateId,
    String? type,
  }) async {
    try {
      // Input validation
      if (clientId.isEmpty) {
        throw ArgumentError('Client ID cannot be empty');
      }
      // Template ID can be optional for non-fee payments (e.g., gatepass)

      LoggerService.log("=== FETCHING PAYMENT CREDENTIALS ===");
      LoggerService.log("Client ID: $clientId");
      LoggerService.log("Template ID: $templateId");
      LoggerService.log("Type: $type");

      // Construct API endpoint
      final endpoint = "$_paymentCredentialsEndpoint/client/$clientId/filter";
      
      // Build query parameters
      Map<String, dynamic>? queryParams;
      if ((templateId != null && templateId.isNotEmpty) || (type != null && type.isNotEmpty)) {
        queryParams = {};
        if (templateId != null && templateId.isNotEmpty) {
          queryParams['template_id'] = templateId;
        }
        if (type != null && type.isNotEmpty) {
          queryParams['type'] = type;
        }
      }
      
      // Make GET request with query parameters
      final response = await _networkService.getRequest(
        endpoint,
        queryParameters: queryParams,
      );

      LoggerService.log("Raw API Response: $response");

      // Validate response
      if (response == null) {
        LoggerService.log("ERROR: Null response received from API");
        return null;
      }

      // Parse response
      final paymentCredentialResponse = PaymentCredentialResponse.fromJson(response);
      
      LoggerService.log("=== PAYMENT CREDENTIALS PARSING SUCCESS ===");
      LoggerService.log("Success: ${paymentCredentialResponse.success}");
      LoggerService.log("Number of credentials: ${paymentCredentialResponse.data.length}");

      // Log each credential for debugging
      for (int i = 0; i < paymentCredentialResponse.data.length; i++) {
        final credential = paymentCredentialResponse.data[i];
        LoggerService.log("Credential $i: ${credential.paymentCredential.name} (${credential.paymentCredential.provider.providerName})");
      }
      
      return paymentCredentialResponse;

    } catch (e, stackTrace) {
      LoggerService.log("=== ERROR IN getPaymentCredentials ===");
      LoggerService.log("Error: $e");
      LoggerService.log("Stack trace: $stackTrace");
      return null;
    }
  }

  @override
  Future<PaymentGatewayResponse?> generatePaymentGatewayLink({
    required String clientId,
    required String providerName,
    required PaymentGatewayRequest request,
  }) async {
    try {
      // Input validation
      if (clientId.isEmpty) {
        throw ArgumentError('Client ID cannot be empty');
      }
      if (providerName.isEmpty) {
        throw ArgumentError('Provider name cannot be empty');
      }

      LoggerService.log("=== GENERATING PAYMENT GATEWAY LINK ===");
      LoggerService.log("Client ID: $clientId");
      LoggerService.log("Provider Name: $providerName");
      LoggerService.log("Amount: ₹${request.amount}");
      LoggerService.log("Fees Details ID: ${request.feesDetailsId}");
      LoggerService.log("Installment ID: ${request.installmentId}");

      // Special logging for HDFC Smart Gateway
      if (providerName.toLowerCase() == 'hdfc_smart_gateway') {
        LoggerService.log("=== HDFC SMART GATEWAY DETECTED ===");
        LoggerService.log("This provider will launch URL directly");
      }

      // Special logging for Easebuzz
      if (providerName.toLowerCase() == 'easebuzz') {
        LoggerService.log("=== EASEBUZZ PAYMENT GATEWAY DETECTED ===");
        LoggerService.log("This provider will launch URL directly");
      }

      // Construct API endpoint
      final endpoint = "$_paymentGatewayEndpoint/client/$clientId/generate/link/$providerName";
      
      // Prepare request body
      final requestBody = request.toJson();
      LoggerService.log("Request Body: $requestBody");

      // Make POST request
      final response = await _networkService.postRequest(
        endpoint,
        body: requestBody,
      );

      LoggerService.log("Raw Payment Gateway Response: $response");

      // Validate response
      if (response == null) {
        LoggerService.log("ERROR: Null response received from payment gateway API");
        throw Exception("No response received from payment gateway");
      }

      // Parse response
      final paymentGatewayResponse = PaymentGatewayResponse.fromJson(response);
      
      LoggerService.log("=== PAYMENT GATEWAY LINK GENERATION SUCCESS ===");
      LoggerService.log("Success: ${paymentGatewayResponse.success}");
      LoggerService.log("Message: ${paymentGatewayResponse.message}");
      LoggerService.log("Payment ID: ${paymentGatewayResponse.paymentId}");
      LoggerService.log("Payment URL: ${paymentGatewayResponse.paymentUrl}");

      // Validate critical response fields
      if (paymentGatewayResponse.paymentUrl.isEmpty) {
        LoggerService.log("ERROR: Payment URL is empty");
        throw Exception("Payment URL not provided by gateway");
      }

      LoggerService.log("=== PAYMENT LINK READY FOR LAUNCH ===");
      
      return paymentGatewayResponse;

    } catch (e, stackTrace) {
      LoggerService.log("=== ERROR IN generatePaymentGatewayLink ===");
      LoggerService.log("Error: $e");
      LoggerService.log("Stack trace: $stackTrace");
      
      // Re-throw to allow controller to handle the error
      rethrow;
    }
  }

  /// Utility method to validate payment gateway response
  bool _isValidPaymentResponse(Map<String, dynamic>? response) {
    if (response == null) return false;
    
    // Check for required fields
    return response.containsKey('success') &&
           response.containsKey('payment_url') &&
           response['payment_url'] != null &&
           response['payment_url'].toString().isNotEmpty;
  }

  /// Get supported payment providers
  static List<String> getSupportedProviders() {
    return [
      'hdfc_smart_gateway',
      'easebuzz',
      // Add more supported providers as they become available
    ];
  }

  /// Check if a provider is supported
  static bool isProviderSupported(String providerName) {
    return getSupportedProviders().contains(providerName.toLowerCase());
  }

  /// Clear any cached data (if implementing caching in future)
  void clearCache() {
    LoggerService.log("Payment repo cache cleared");
  }
}