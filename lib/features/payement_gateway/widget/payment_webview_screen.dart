import 'dart:async' show Timer;

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import 'package:office_book_app/utils/networks/toast_services/toast_services.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../../../utils/logger_service.dart';
import 'package:go_router/go_router.dart';

class PaymentWebViewScreen extends StatefulWidget {
  final String paymentUrl;
  final String paymentId;
  final double amount;
  final String installmentNumber;
  final String templateName;

  const PaymentWebViewScreen({
    Key? key,
    required this.paymentUrl,
    required this.paymentId,
    required this.amount,
    required this.installmentNumber,
    required this.templateName,
  }) : super(key: key);

  @override
  State<PaymentWebViewScreen> createState() => _PaymentWebViewScreenState();
}

class _PaymentWebViewScreenState extends State<PaymentWebViewScreen> {
  late final WebViewController controller;
  bool isLoading = true;
  bool paymentCompleted = false;
  String currentUrl = '';
  int loadingProgress = 0;

  @override
  void initState() {
    super.initState();
    _initializeWebView();
  }

  void _initializeWebView() {
    LoggerService.log("=== INITIALIZING PAYMENT WEBVIEW ===");
    LoggerService.log("Payment URL: ${widget.paymentUrl}");
    LoggerService.log("Payment ID: ${widget.paymentId}");
    LoggerService.log("Amount: ₹${widget.amount}");

    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0x00000000))
      ..setUserAgent('Mozilla/5.0 (Linux; Android 10; Mobile) AppleWebKit/537.36')
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progress) {
            setState(() {
              loadingProgress = progress;
            });
            if (progress == 100) {
              setState(() {
                isLoading = false;
              });
            }
          },
          onPageStarted: (String url) {
            LoggerService.log("=== PAGE STARTED ===");
            LoggerService.log("URL: $url");
            setState(() {
              currentUrl = url;
              isLoading = true;
            });
          },
          onPageFinished: (String url) {
            LoggerService.log("=== PAGE FINISHED ===");
            LoggerService.log("URL: $url");
            setState(() {
              currentUrl = url;
              isLoading = false;
            });
            
            // Check for payment completion
            _analyzeUrlForCompletion(url);
          },
          onNavigationRequest: (NavigationRequest request) {
            LoggerService.log("=== NAVIGATION REQUEST ===");
            LoggerService.log("URL: ${request.url}");
            
            try {
              final uri = Uri.parse(request.url);
              final scheme = uri.scheme.toLowerCase();
              
              // Log deep link attempts (UPI, payment apps, etc.)
              if (scheme == 'upi' || scheme == 'paytm' || scheme == 'tez' || 
                  scheme == 'phonepe' || scheme == 'gpay' || scheme == 'bhim') {
                LoggerService.log("=== UPI/PAYMENT APP DEEP LINK DETECTED ===");
                LoggerService.log("Scheme: $scheme");
                LoggerService.log("Allowing navigation to open payment app...");
                // Allow deep links to proceed - they will open the UPI/payment app
                return NavigationDecision.navigate;
              }
              
              // Check if this is a completion URL (only for HTTP/HTTPS)
              if (_isCompletionUrl(request.url)) {
                LoggerService.log("Completion URL detected, preventing navigation");
                _handlePaymentCompletion(request.url);
                return NavigationDecision.prevent;
              }
              
              LoggerService.log("Allowing navigation to: ${request.url}");
              return NavigationDecision.navigate;
            } catch (e) {
              LoggerService.log("Error processing navigation request: $e");
              // On error, allow navigation to proceed
              return NavigationDecision.navigate;
            }
          },
          onWebResourceError: (WebResourceError error) {
            LoggerService.log("=== WEBVIEW ERROR ===");
            LoggerService.log("Error: ${error.description}");
            LoggerService.log("Error Code: ${error.errorCode}");
            
            if (!paymentCompleted) {
              _showErrorDialog("Payment page failed to load", error.description);
            }
          },
          onUrlChange: (UrlChange change) {
            LoggerService.log("=== URL CHANGED ===");
            LoggerService.log("New URL: ${change.url}");
            if (change.url != null) {
              _analyzeUrlForCompletion(change.url!);
            }
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.paymentUrl));
  }

  bool _isCompletionUrl(String url) {
    try {
      final uri = Uri.parse(url);
      final lowerUrl = url.toLowerCase();
      
      // CRITICAL: Exclude deep links (UPI, payment apps, etc.) - these should be allowed to navigate
      // Deep link schemes that should NOT be treated as completion URLs
      final deepLinkSchemes = [
        'upi',
        'paytm',
        'tez',
        'phonepe',
        'gpay',
        'bhim',
        'whatsapp',
        'intent',
        'market',
        'playstore',
      ];
      
      final scheme = uri.scheme.toLowerCase();
      if (deepLinkSchemes.contains(scheme)) {
        LoggerService.log("Deep link detected (scheme: $scheme), allowing navigation");
        return false; // Allow deep links to proceed
      }
      
      // Only check HTTP/HTTPS URLs for completion patterns
      if (scheme != 'http' && scheme != 'https') {
        LoggerService.log("Non-HTTP scheme detected ($scheme), not a completion URL");
        return false;
      }
      
      // Check URL path for completion indicators (not query parameters)
      final path = uri.path.toLowerCase();
      final completionPathPatterns = [
        '/success',
        '/failure', 
        '/failed',
        '/error',
        '/cancel',
        '/cancelled',
        '/complete',
        '/return',
        '/response',
        '/result',
        '/callback',
        '/redirect',
        '/payment-return',
        '/payment-success',
        '/payment-failure',
      ];
      
      for (String pattern in completionPathPatterns) {
        if (path.contains(pattern)) {
          LoggerService.log("Completion path pattern '$pattern' found in URL path");
          return true;
        }
      }
      
      // Check for status parameters in query string (but not in transaction notes)
      final params = uri.queryParameters;
      
      // Check for actual status parameters (not transaction notes)
      if (params.containsKey('status') || 
          params.containsKey('payment_status') ||
          params.containsKey('transaction_status') ||
          params.containsKey('response') ||
          params.containsKey('result')) {
        // Additional validation: ensure it's not a UPI deep link parameter
        // UPI links have 'tn' (transaction note) which might contain "complete"
        // but actual completion URLs have status parameters with values
        final statusValue = params['status']?.toLowerCase() ?? 
                           params['payment_status']?.toLowerCase() ?? 
                           params['transaction_status']?.toLowerCase() ?? '';
        
        if (statusValue.isNotEmpty && 
            (statusValue == 'success' || 
             statusValue == 'failed' || 
             statusValue == 'failure' || 
             statusValue == 'cancelled' ||
             statusValue == 'completed')) {
          LoggerService.log("Status parameter found with valid value: $statusValue");
          return true;
        }
      }
      
      // Check for specific completion URL patterns in the host/path
      // HDFC SmartGateway completion URLs typically have specific patterns
      if (uri.host.contains('smartgateway') || uri.host.contains('hdfc')) {
        // For HDFC, only treat specific completion pages as completion URLs
        if (path.contains('/confirmation/') || 
            path.contains('/success') || 
            path.contains('/failure') ||
            params.containsKey('payment_status') ||
            params.containsKey('order_status')) {
          LoggerService.log("HDFC completion page detected");
          return true;
        }
      }
      
    } catch (e) {
      LoggerService.log("Error parsing URL for completion check: $e");
    }
    
    return false;
  }
void _analyzeUrlForCompletion(String url) {
  LoggerService.log("=== ANALYZING URL FOR COMPLETION ===");
  LoggerService.log("URL: $url");

  try {
    final uri = Uri.parse(url);

    // Case 1: Check for retry count parameter - Close WebView immediately
    if (uri.queryParameters.containsKey('retry_count')) {
      final retryCount = uri.queryParameters['retry_count'];
      LoggerService.log("=== RETRY COUNT DETECTED: $retryCount ===");
      LoggerService.log("=== CLOSING WEBVIEW DUE TO RETRY ===");
      
      _handlePaymentFailure(url, reason: "Payment failed after $retryCount retries");
      return;
    }

    // Case 2: Deep link handled by processors
    if (uri.toString().contains("payment-return")) {
      _handlePaymentCompletion(uri.toString());
      return;
    }

    // Case 3: HDFC PostTxnWaitScn - This is a waiting screen, NOT completion
    // Wait for actual completion URL, don't treat this as completion
    if (uri.queryParameters.containsKey('page') && 
        uri.queryParameters['page'] == 'PostTxnWaitScn') {
      LoggerService.log("=== POST TRANSACTION WAIT SCREEN DETECTED ===");
      LoggerService.log("Waiting for payment completion...");
      // This is just a waiting screen, don't handle as completion yet
      // The payment gateway will redirect to actual completion URL after UPI payment
      return;
    }

    // Case 4: Bank confirmation page (HDFC SmartGateway etc.)
    if (uri.path.contains("/confirmation/") || 
        (uri.host.contains("smartgateway") && 
         (uri.queryParameters.containsKey('payment_status') ||
          uri.queryParameters.containsKey('order_status') ||
          uri.path.contains('/success') ||
          uri.path.contains('/failure')))) {
      LoggerService.log("=== CONFIRMATION PAGE DETECTED ===");
      // This is the actual completion page, handle it
      _handlePaymentCompletion(uri.toString());
      return;
    }
  } catch (e) {
    LoggerService.log("Error analyzing URL for completion: $e");
  }
}

void _handlePaymentCompletion(String url, {bool isTimeout = false}) {
  if (paymentCompleted) return;

  LoggerService.log("=== HANDLING PAYMENT COMPLETION ===");
  LoggerService.log("Completion URL: $url");

  // Check if this is a confirmation page
  final isConfirmationPage = url.contains("confirmation") || url.contains("smartgateway");
  
  if (isConfirmationPage) {
    LoggerService.log("=== CONFIRMATION PAGE - SHOWING FOR 5 SECONDS ===");
    paymentCompleted = true;
    
    // Show confirmation page for 5 seconds, then close
    Timer(const Duration(seconds: 5), () {
      if (mounted) {
        LoggerService.log("=== AUTO-CLOSING WEBVIEW AFTER 5 SECONDS ===");
        Navigator.of(context).pop(); // Close the WebView screen
        ToastServices.success("Payment", "Payment processed successfully");
      }
    });
    return;
  }

  // For other completion types, close immediately
  paymentCompleted = true;
  if (mounted) {
    LocalStorageKeyStrings.appNavKey.currentContext?.pop();
  }

  // Show appropriate toast message
  if (isTimeout) {
    ToastServices.error("Payment", "Payment timed out");
  } else {
    ToastServices.error("Payment", "Payment failed or cancelled");
  }
}

// New method to handle payment failure specifically for retry scenarios
void _handlePaymentFailure(String url, {required String reason}) {
  if (paymentCompleted) return;
  
  LoggerService.log("=== HANDLING PAYMENT FAILURE ===");
  LoggerService.log("Failure reason: $reason");
  
  paymentCompleted = true;
  
  if (mounted) {
    Navigator.of(context).pop(); // Close the WebView screen
  }
}



  Map<String, String?> _extractPaymentResult(String url, bool isTimeout) {
    String status = 'unknown';
    String? transactionId;
    String? message;

    try {
      final uri = Uri.parse(url);
      final params = uri.queryParameters;
      final path = uri.path.toLowerCase();

      LoggerService.log("=== EXTRACTING PAYMENT RESULT ===");
      LoggerService.log("Query Parameters: $params");
      LoggerService.log("Path: $path");

      // Extract status from parameters
      if (params.containsKey('status')) {
        status = params['status']!.toLowerCase();
      } else if (params.containsKey('payment_status')) {
        status = params['payment_status']!.toLowerCase();
      } else if (params.containsKey('transaction_status')) {
        status = params['transaction_status']!.toLowerCase();
      } else if (params.containsKey('response')) {
        status = params['response']!.toLowerCase();
      } else if (params.containsKey('result')) {
        status = params['result']!.toLowerCase();
      }

      // Extract status from URL path if not found in parameters
      if (status == 'unknown') {
        if (path.contains('success')) {
          status = 'success';
        } else if (path.contains('failure') || path.contains('failed') || path.contains('error')) {
          status = 'failed';
        } else if (path.contains('cancel')) {
          status = 'cancelled';
        }
      }

      // Normalize status values
      if (status.contains('success') || status.contains('completed') || status.contains('paid') || status == 'y') {
        status = 'success';
      } else if (status.contains('fail') || status.contains('error') || status.contains('declined') || status == 'n') {
        status = 'failed';
      } else if (status.contains('cancel') || status.contains('abort')) {
        status = 'cancelled';
      } else if (isTimeout && status == 'unknown') {
        status = 'timeout';
      }

      // Extract transaction ID
      transactionId = params['transaction_id'] ?? 
                     params['txn_id'] ?? 
                     params['order_id'] ??
                     params['payment_id'] ??
                     params['reference_id'] ??
                     params['ref_id'];

      // Extract message
      message = params['message'] ?? 
                params['error_message'] ?? 
                params['failure_reason'] ??
                params['response_message'];

      // If no transaction ID found, use our payment ID
      transactionId ??= widget.paymentId;

    } catch (e) {
      LoggerService.log("Error extracting payment result: $e");
      status = 'error';
      message = "Error processing payment result: $e";
    }

    return {
      'status': status,
      'transactionId': transactionId,
      'message': message,
    };
  }

  void _showPaymentResultDialog(String status, String? transactionId, String? message) {
    switch (status) {
      case 'success':
        _showSuccessDialog(transactionId);
        break;
      case 'failed':
        _showFailureDialog(message ?? 'Payment failed');
        break;
      case 'cancelled':
        _showCancelledDialog();
        break;
      case 'timeout':
        _showTimeoutDialog();
        break;
      default:
        _showUnknownDialog(message);
    }
  }

  void _showSuccessDialog(String? transactionId) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Column(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: const BoxDecoration(
                color: Colors.green,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check,
                color: Colors.white,
                size: 30,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Payment Successful!',
              style: TextStyle(
                color: Colors.green,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.green.withValues(alpha:0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.green.withValues(alpha:0.3)),
              ),
              child: Column(
                children: [
                  _buildResultRow('Template', widget.templateName),
                  _buildResultRow('Installment', widget.installmentNumber),
                  _buildResultRow('Amount', '₹${widget.amount.toStringAsFixed(2)}'),
                  if (transactionId != null) _buildResultRow('Transaction ID', transactionId),
                  _buildResultRow('Date', _formatDate(DateTime.now())),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Your payment has been processed successfully. The fees will be updated shortly.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                LocalStorageKeyStrings.appNavKey.currentContext?.pop(); // Close dialog
                LocalStorageKeyStrings.appNavKey.currentContext?.pop(); // Close dialog
                // Trigger refresh of fees data
                ToastServices.success(
                  'Success',
                  'Payment completed successfully!',
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text('Done', style: TextStyle(fontSize: 16)),
            ),
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }

  void _showFailureDialog(String message) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Column(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: const BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.close,
                color: Colors.white,
                size: 30,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Payment Failed',
              style: TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha:0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red.withValues(alpha:0.3)),
              ),
              child: Column(
                children: [
                  _buildResultRow('Template', widget.templateName),
                  _buildResultRow('Installment', widget.installmentNumber),
                  _buildResultRow('Amount', '₹${widget.amount.toStringAsFixed(2)}'),
                  _buildResultRow('Status', 'Failed'),
                  if (message.isNotEmpty) _buildResultRow('Reason', message),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Your payment could not be processed. Please try again or use a different payment method.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
        actions: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    LocalStorageKeyStrings.appNavKey.currentContext?.pop();
                    LocalStorageKeyStrings.appNavKey.currentContext?.pop();
                  },
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.grey),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text('Cancel'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    LocalStorageKeyStrings.appNavKey.currentContext?.pop();
                    LocalStorageKeyStrings.appNavKey.currentContext?.pop();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text('Try Again'),
                ),
              ),
            ],
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }

  void _showCancelledDialog() {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Column(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: const BoxDecoration(
                color: Colors.orange,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.cancel_outlined,
                color: Colors.white,
                size: 30,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Payment Cancelled',
              style: TextStyle(
                color: Colors.orange,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: const Text(
          'You have cancelled the payment process. No amount has been charged.',
          textAlign: TextAlign.center,
        ),
        actions: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    LocalStorageKeyStrings.appNavKey.currentContext?.pop();
                    LocalStorageKeyStrings.appNavKey.currentContext?.pop();
                  },
                  child: const Text('Go Back'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    LocalStorageKeyStrings.appNavKey.currentContext?.pop();
                    LocalStorageKeyStrings.appNavKey.currentContext?.pop();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Try Again'),
                ),
              ),
            ],
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }

  void _showTimeoutDialog() {
    Get.dialog(
      AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.access_time, color: Colors.blue),
            SizedBox(width: 8),
            Text('Payment Status Unknown'),
          ],
        ),
        content: const Text(
          'The payment process took longer than expected. Please check your bank statement or transaction history.',
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
                    LocalStorageKeyStrings.appNavKey.currentContext?.pop();
                    LocalStorageKeyStrings.appNavKey.currentContext?.pop();
            },
            child: const Text('OK'),
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }

  void _showUnknownDialog(String? message) {
    Get.dialog(
      AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.help_outline, color: Colors.blue),
            SizedBox(width: 8),
            Text('Payment Status Unknown'),
          ],
        ),
        content: Text(
          message ?? 'We could not determine the payment status. Please check your transaction history or contact support.',
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
                    LocalStorageKeyStrings.appNavKey.currentContext?.pop();
                    LocalStorageKeyStrings.appNavKey.currentContext?.pop();
            },
            child: const Text('OK'),
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }

  void _showErrorDialog(String title, String message) {
    if (!mounted) return;
    
    Get.dialog(
      AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          ElevatedButton(
            onPressed: () {
                    LocalStorageKeyStrings.appNavKey.currentContext?.pop();
                    LocalStorageKeyStrings.appNavKey.currentContext?.pop();
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Widget _buildResultRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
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
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

// void _showExitConfirmationDialog() {
//   showDialog(
//     context: LocalStorageKeyStrings.appNavKey.currentContext!,
//     builder: (context) {
//       return AlertDialog(
//         title: const Text('Cancel Payment?'),
//         content: const Text('Are you sure you want to cancel the payment process?'),
//         actions: [
//           TextButton(
//             onPressed: () {
//               // Close only the dialog
//               Navigator.of(context).pop();
//             },
//             child: const Text('Continue Payment'),
//           ),
//           ElevatedButton(
//             onPressed: () {
//               // Close dialog first
//               Navigator.of(context).pop();
//               // Then close the Payment WebView screen
//               LocalStorageKeyStrings.appNavKey.currentState?.pop("Payment Cancelled");
//             },
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Colors.red,
//               foregroundColor: Colors.white,
//             ),
//             child: const Text('Cancel Payment'),
//           ),
//         ],
//       );
//     },
//   );
// }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
              Navigator.of(context).pop();
              // Then close the Payment WebView screen
              LocalStorageKeyStrings.appNavKey.currentState?.pop("Payment Cancelled");

        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Payment Gateway'),
          backgroundColor: AppColors.parentBgColor,
          foregroundColor: AppColors.white,
          leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: (){
                            Navigator.of(context).pop();
              // Then close the Payment WebView screen
              LocalStorageKeyStrings.appNavKey.currentState?.pop("Payment Cancelled");

            },
          ),
          bottom: isLoading
              ? PreferredSize(
                  preferredSize: const Size.fromHeight(4),
                  child: LinearProgressIndicator(
                    value: loadingProgress / 100,
                    backgroundColor: Colors.blue.withValues(alpha:0.3),
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              : null,
        ),
        body: Stack(
          children: [
            WebViewWidget(controller: controller),
            if (isLoading && loadingProgress < 50)
              Container(
                color: Colors.white,
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Loading Payment Gateway...',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Please wait while we connect to the secure payment gateway',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}