import 'package:go_router/go_router.dart';
import 'package:get_storage/get_storage.dart';
import '../../logger_service.dart';
import '../../navigation/app_routes.dart';
import '../../networks/end_point.dart';
import '../../networks/network_service.dart';
import '../../networks/toast_services/toast_services.dart';
import '../../constants/local_storage_key_strings.dart';
import 'deep_link_processor.dart';

class LibraryPaymentDeepLinkProcessor implements DeepLinkProcessor {
  
  static final _storage = GetStorage();
  static const _processedLibraryPaymentKey = 'processed_library_payment_ids';
  static const _processedLibraryPayloadKey = 'processed_library_payloads';
  static const _lastProcessedUrlKey = 'last_processed_library_url';
  static const _lastProcessedTimeKey = 'last_processed_analyzeUrlForCompletion_library_time';

  /// Check if this URI is a library payment return deep link
  @override
  bool canHandle(Uri uri) {
    return (uri.authority == 'payment-return' || uri.toString().contains('payment-return')) &&
           (uri.path.contains('library') || uri.queryParameters.containsKey('allotmentId'));
  }

  /// Handles the library payment deep link logic
  @override
  Future<void> handle(Uri uri) async {
    final allotmentId = uri.queryParameters['allotmentId'];
    final clientId = uri.queryParameters['clientId'];
    final payload = uri.queryParameters['payload'];
    final urlString = uri.toString();
    
    LoggerService.log("Library payment return - AllotmentId: $allotmentId, ClientId: $clientId");

    // Check if this exact URL was already processed recently (within last 5 minutes)
    if (_wasUrlRecentlyProcessed(urlString)) {
      LoggerService.log("Library payment URL already processed recently: $urlString");
      _navigateToLibraryScreen();
      return;
    }

    // Check if this payment has already been processed by allotment ID
    if (allotmentId != null && _hasLibraryPaymentBeenProcessed(allotmentId)) {
      LoggerService.log("Library payment for allotment ID $allotmentId already processed.");
      _navigateToLibraryScreen();
      return;
    }

    // Check if this payload has already been processed
    if (payload != null && _hasPayloadBeenProcessed(payload)) {
      LoggerService.log("Library payment payload already processed.");
      _navigateToLibraryScreen();
      return;
    }

    // Mark this URL as processed to prevent duplicates
    _markUrlAsProcessed(urlString);

    // Navigate to library screen first
    _navigateToLibraryScreen();

    // Process the payment if we have the required parameters
    if (allotmentId != null && payload != null) {
      final success = await _processLibraryPayment(allotmentId, payload);
      if (success) {
        ToastServices.success("Payment", "Library fine payment processed successfully");
        _markLibraryPaymentAsProcessed(allotmentId);
        _markPayloadAsProcessed(payload);
      } else {
        ToastServices.error("Payment", "Failed to process library payment");
      }
    } else if (allotmentId != null) {
      // Even without payload, mark as processed to avoid duplicate handling
      _markLibraryPaymentAsProcessed(allotmentId);
      ToastServices.success("Payment", "Returned from library payment gateway");
    } else {
      ToastServices.warning("Payment", "Library payment return processed");
    }
  }

  /// Check if library payment has been processed
  bool _hasLibraryPaymentBeenProcessed(String allotmentId) {
    final processedPayments = _storage.read<List<dynamic>>(_processedLibraryPaymentKey) ?? [];
    return processedPayments.contains(allotmentId);
  }

  /// Check if payload has been processed
  bool _hasPayloadBeenProcessed(String payload) {
    final processedPayloads = _storage.read<List<dynamic>>(_processedLibraryPayloadKey) ?? [];
    return processedPayloads.contains(payload);
  }

  /// Check if URL was processed recently (within 5 minutes)
  bool _wasUrlRecentlyProcessed(String url) {
    final lastUrl = _storage.read<String>(_lastProcessedUrlKey);
    final lastTime = _storage.read<int>(_lastProcessedTimeKey);
    
    if (lastUrl == url && lastTime != null) {
      final currentTime = DateTime.now().millisecondsSinceEpoch;
      final timeDifference = currentTime - lastTime;
      // If processed within last 5 minutes (300000 ms), consider it recent
      return timeDifference < 300000;
    }
    return false;
  }

  /// Mark library payment as processed
  void _markLibraryPaymentAsProcessed(String allotmentId) {
    final processedPayments = _storage.read<List<dynamic>>(_processedLibraryPaymentKey) ?? [];
    if (!processedPayments.contains(allotmentId)) {
      processedPayments.add(allotmentId);
      _storage.write(_processedLibraryPaymentKey, processedPayments);
      LoggerService.log("Marked library payment allotment ID $allotmentId as processed");
    }
  }

  /// Mark payload as processed
  void _markPayloadAsProcessed(String payload) {
    final processedPayloads = _storage.read<List<dynamic>>(_processedLibraryPayloadKey) ?? [];
    if (!processedPayloads.contains(payload)) {
      processedPayloads.add(payload);
      _storage.write(_processedLibraryPayloadKey, processedPayloads);
      LoggerService.log("Marked library payment payload as processed");
    }
  }

  /// Mark URL as processed with timestamp
  void _markUrlAsProcessed(String url) {
    _storage.write(_lastProcessedUrlKey, url);
    _storage.write(_lastProcessedTimeKey, DateTime.now().millisecondsSinceEpoch);
    LoggerService.log("Marked URL as processed: $url");
  }

  /// Navigate to library screen with retry mechanism
  void _navigateToLibraryScreen() {
    for (final delay in [0, 500, 1000, 2000]) {
      Future.delayed(Duration(milliseconds: delay), () {
        final context = LocalStorageKeyStrings.appNavKey.currentContext;
        if (context != null) {
         LoggerService.log("Navigating to library screen");
          // Replace with your actual library screen route
          // ignore: use_build_context_synchronously
          context.go(AppRoutes.libraryScreen); // Update this with your actual route
        }
      });
    }
  }

  /// Process library payment using the API
  Future<bool> _processLibraryPayment(String allotmentId, String payload) async {
    try {
      
      final response = await NetworkService().postRequest(
        EndPoint.libraryPaymentProcessUrl, // You need to add this endpoint
        body: {
          "allotment_id": allotmentId,
          "payload": payload,
        },
      );

      LoggerService.log("Library payment process response: $response");

      return response is Map<String, dynamic> && 
             (response['success'] == true || response['status'] == 'success');
             
    } catch (e) {
      LoggerService.log("Library payment processing failed: $e");
      return false;
    }
  }

  /// Clear all processed payment data (call this when user logs out or when needed)
  static void clearProcessedData() {
    final storage = GetStorage();
    storage.remove(_processedLibraryPaymentKey);
    storage.remove(_processedLibraryPayloadKey);
    storage.remove(_lastProcessedUrlKey);
    storage.remove(_lastProcessedTimeKey);
    LoggerService.log("Cleared all processed library payment data");
  }

  /// Clear old processed data (call periodically to prevent storage bloat)
  static void clearOldProcessedData() {
    final storage = GetStorage();
    
    // Keep only last 50 processed payments
    final processedPayments = storage.read<List<dynamic>>(_processedLibraryPaymentKey) ?? [];
    if (processedPayments.length > 50) {
      final recentPayments = processedPayments.skip(processedPayments.length - 50).toList();
      storage.write(_processedLibraryPaymentKey, recentPayments);
    }
    
    // Keep only last 50 processed payloads
    final processedPayloads = storage.read<List<dynamic>>(_processedLibraryPayloadKey) ?? [];
    if (processedPayloads.length > 50) {
      final recentPayloads = processedPayloads.skip(processedPayloads.length - 50).toList();
      storage.write(_processedLibraryPayloadKey, recentPayloads);
    }
    
    LoggerService.log("Cleared old processed library payment data");
  }
}