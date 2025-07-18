import 'package:go_router/go_router.dart';
import 'package:get_storage/get_storage.dart';
import '../../logger_service.dart';
import '../../navigation/app_routes.dart';
import '../../networks/end_point.dart';
import '../../networks/network_service.dart';
import '../../networks/toast_services/toast_services.dart';
import '../../constants/local_storage_key_strings.dart';
import 'deep_link_processor.dart';

class CertificatePaymentDeepLinkProcessor implements DeepLinkProcessor {
  
  static final _storage = GetStorage();
  static const _processedCertPaymentKey = 'processed_certificate_payment_ids';

  /// Check if this URI is a certificate payment return deep link
  @override
  bool canHandle(Uri uri) {
    // Check if the URI contains certificate-related parameters
    return uri.toString().contains('certificates/cert-request') || 
           uri.toString().contains('certificates/certificates/request');
  }

  /// Handles the   pcertificate payment deep link logic
  @override
  Future<void> handle(Uri uri) async {
    final certificateId = uri.queryParameters['certificateId'] ?? 
                          uri.queryParameters['certificate_id'];
    final clientId = uri.queryParameters['client_id'];
    final payload = uri.queryParameters['payload'];
    final paymentId = uri.queryParameters['payment_id'];

    // Log for debugging
   LoggerService.log("Processing certificate payment return: certificateId=$certificateId, clientId=$clientId");

    if (certificateId != null && _hasPaymentBeenProcessed(certificateId)) {
      LoggerService.log("Certificate payment for $certificateId already processed.");
      _navigateToCertificateScreen();
      return;
    }

    // Navigate first for better UX
    _navigateToCertificateScreen();

    // Process certificate payment
    if (certificateId != null) {
      bool success = false;
      
      // Construct the API payload
      final Map<String, dynamic> processData = {
        "certificate_id": certificateId,
      };
      
      // Add additional parameters if available
      if (clientId != null) processData["client_id"] = clientId;
      if (paymentId != null) processData["payment_id"] = paymentId;
      if (payload != null) processData["payload"] = payload;
      
      // Add user_id from storage
      final userId = _storage.read<String>(LocalStorageKeyStrings.loggedInUserId.toString());
      if (userId != null) processData["user_id"] = userId;
      
      success = await _processCertificatePayment(processData);
      
      if (success) {
        ToastServices.success("Certificate Payment", "Payment processed successfully");
        _markPaymentAsProcessed(certificateId);
      } else {
        ToastServices.error("Certificate Payment", "Failed to process payment");
      }
    } else {
      ToastServices.warning("Certificate Payment", "Incomplete payment information");
    }
  }

  bool _hasPaymentBeenProcessed(String certificateId) {
    final processedPayments = _storage.read<List<dynamic>>(_processedCertPaymentKey) ?? [];
    return processedPayments.contains(certificateId);
  }

  void _markPaymentAsProcessed(String certificateId) {
    final processedPayments = _storage.read<List<dynamic>>(_processedCertPaymentKey) ?? [];
    if (!processedPayments.contains(certificateId)) {
      processedPayments.add(certificateId);
      _storage.write(_processedCertPaymentKey, processedPayments);
      LoggerService.log("Marked certificate payment ID $certificateId as processed");
    }
  }

  void _navigateToCertificateScreen() {
    // Try navigation at different intervals to ensure it happens
    for (final delay in [0, 500, 1000, 2000]) {
      Future.delayed(Duration(milliseconds: delay), () {
        final context = LocalStorageKeyStrings.appNavKey.currentContext;
        if (context != null) {
          LoggerService.log("Navigating to certificates screen");
          // ignore: use_build_context_synchronously
          context.go(AppRoutes.certificateScreen);
        }
      });
    }
  }

  Future<bool> _processCertificatePayment(Map<String, dynamic> data) async {
    try {      
      // Make API call to process certificate payment
      final response = await NetworkService().postRequest(
        EndPoint.paymentProcessCertificateUrl,
        body: data,
      );
      LoggerService.log("Certificate payment process response: $response");
      return response is Map<String, dynamic> && 
             (response['success'] == true || response['status'] == 'success');
    } catch (e) {
      LoggerService.log("Certificate payment processing failed: $e");
      return false;
    }
  }
}