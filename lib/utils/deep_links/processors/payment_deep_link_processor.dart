import 'dart:developer' as dev;
import 'package:go_router/go_router.dart';
import 'package:get_storage/get_storage.dart';
import '../../networks/end_point.dart';
import '../../networks/network_service.dart';
import '../../networks/toast_services/toast_services.dart';
import '../../constants/local_storage_key_strings.dart';
import '../../navigation/route_manager.dart';
import 'deep_link_processor.dart';

class PaymentDeepLinkProcessor implements DeepLinkProcessor {
  
  static final _storage = GetStorage();
  static const _processedPaymentKey = 'processed_payment_ids';

  /// Check if this URI is a payment return deep link
  @override
  bool canHandle(Uri uri) {
    return uri.authority == 'payment-return' || uri.toString().contains('payment-return');
  }

  /// Handles the payment deep link logic
  @override
  Future<void> handle(Uri uri) async {
    final templateId = uri.queryParameters['templateId'];
    final admissionId = uri.queryParameters['admissionId'];
    final paymentId = uri.queryParameters['feesPaymentId'];
    final payload = uri.queryParameters['payload'];

    if (paymentId != null && _hasPaymentBeenProcessed(paymentId)) {
      dev.log("Payment ID $paymentId already processed.");
      _navigateToFeesDetails();
      return;
    }

    _navigateToFeesDetails();

    if (paymentId != null && payload != null) {
      final success = await _processPayment(paymentId, payload);
      if (success) {
        ToastServices.success("Payment", "Payment processed successfully");
        _markPaymentAsProcessed(paymentId);
      } else {
        ToastServices.error("Payment", "Failed to process payment");
      }
    } else {
      ToastServices.success("Payment", "Returned from payment gateway");
    }
  }

  bool _hasPaymentBeenProcessed(String paymentId) {
    final processedPayments = _storage.read<List<dynamic>>(_processedPaymentKey) ?? [];
    return processedPayments.contains(paymentId);
  }

  void _markPaymentAsProcessed(String paymentId) {
    final processedPayments = _storage.read<List<dynamic>>(_processedPaymentKey) ?? [];
    if (!processedPayments.contains(paymentId)) {
      processedPayments.add(paymentId);
      _storage.write(_processedPaymentKey, processedPayments);
      dev.log("Marked payment ID $paymentId as processed");
    }
  }

  void _navigateToFeesDetails() {
    for (final delay in [0, 500, 1000, 2000]) {
      Future.delayed(Duration(milliseconds: delay), () {
        final context = LocalStorageKeyStrings.appNavKey.currentContext;
        if (context != null) {
          dev.log("Navigating to fees details screen");
          context.go(AppRouter.feesDetailsScreen);
        }
      });
    }
  }

  Future<bool> _processPayment(String paymentId, String payload) async {
    try {
      final response = await NetworkService().postRequest(
        EndPoint.paymentProcessUrl,
        body: {"payment_id": paymentId, "payload": payload},
      );

      dev.log("Payment process response: $response");

      return response is Map<String, dynamic> && response['success'] == true;
    } catch (e) {
      dev.log("Payment processing failed: $e");
      return false;
    }
  }
}
