import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../logger_service.dart';

enum PaymentType { certificate, fees, library }

class PaymentWebView extends StatefulWidget {
  final String paymentUrl;
  final PaymentType paymentType;
  final Function(bool success, Map<String, String>? params) onPaymentComplete;
  final String? customReturnUrlPattern; // Optional custom pattern

  const PaymentWebView({
    super.key,
    required this.paymentUrl,
    required this.paymentType,
    required this.onPaymentComplete,
    this.customReturnUrlPattern,
  });

  @override
  State<PaymentWebView> createState() => _PaymentWebViewState();
}

class _PaymentWebViewState extends State<PaymentWebView> {
  late final WebViewController controller;
  bool isLoading = true;
  bool _paymentCompleted = false; // Prevent multiple callback calls

  @override
  void initState() {
    super.initState();
    _initializeWebView();
  }

  void _initializeWebView() {
    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (String url) {
            LoggerService.log('Page started loading: $url');
            _checkPaymentReturn(url);
          },
          onPageFinished: (String url) {
            setState(() {
              isLoading = false;
            });
            LoggerService.log('Page finished loading: $url');
            _checkPaymentReturn(url);
          },
          onNavigationRequest: (NavigationRequest request) {
            LoggerService.log('Navigation request: ${request.url}');
            _checkPaymentReturn(request.url);
            return NavigationDecision.navigate;
          },
          onWebResourceError: (WebResourceError error) {
            LoggerService.log('WebView error: ${error.description}');
            setState(() {
              isLoading = false;
            });
            // If there's a critical error and payment hasn't completed, notify failure
            if (mounted && !_paymentCompleted && error.errorType == WebResourceErrorType.timeout) {
              _paymentCompleted = true;
              widget.onPaymentComplete(false, {'error': 'Connection timeout'});
            }
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.paymentUrl));
  }

  void _checkPaymentReturn(String url) {
    // Prevent multiple callback executions
    if (_paymentCompleted) return;
    
    bool isReturnUrl = false;
    
    // Check if URL matches return pattern based on payment type or custom pattern
    if (widget.customReturnUrlPattern != null) {
      isReturnUrl = url.contains(widget.customReturnUrlPattern!);
    } else {
      // Default patterns based on payment type
      switch (widget.paymentType) {
        case PaymentType.certificate:
          isReturnUrl = url.contains('baapcompany.com/payment-return') && 
                       (url.contains('type=certificate') || url.contains('certificateId='));
          break;
        case PaymentType.fees:
          isReturnUrl = url.contains('baapcompany.com/payment-return') && 
                       (url.contains('templateId=') || url.contains('admissionId='));
          break;
        case PaymentType.library:
          isReturnUrl = url.contains('baapcompany.com/payment-return/library') ||
                       (url.contains('baapcompany.com/payment-return') && url.contains('allotmentId='));
          break;
      }
    }

    if (isReturnUrl) {
      // Mark payment as completed to prevent multiple calls
      _paymentCompleted = true;
      
      LoggerService.log('Payment return URL detected: $url');
      
      // Parse the URL parameters
      final uri = Uri.parse(url);
      final params = <String, String>{};
      
      // Add query parameters
      params.addAll(uri.queryParameters);
      
      // Add fragment parameters if any (some payment gateways use fragments)
      if (uri.fragment.isNotEmpty) {
        final fragmentParams = Uri.splitQueryString(uri.fragment);
        params.addAll(fragmentParams);
      }
      
      LoggerService.log('Payment return parameters: $params');
      
      // Determine success based on payment type and available parameters
      bool success = _determinePaymentSuccess(params);
      
      // Check if widget is still mounted before calling completion callback
      if (mounted) {
        // Call the completion callback
        widget.onPaymentComplete(success, params);
      }
    }
  }

  bool _determinePaymentSuccess(Map<String, String> params) {
    // Common success indicators
    if (params.containsKey('payload') && params['payload']!.isNotEmpty) {
      return true;
    }
    
    if (params.containsKey('status') && 
        (params['status']?.toLowerCase() == 'success' || 
         params['status']?.toLowerCase() == 'completed')) {
      return true;
    }
    
    if (params.containsKey('payment_status') && 
        params['payment_status']?.toLowerCase() == 'success') {
      return true;
    }

    // Payment type specific success checks
    switch (widget.paymentType) {
      case PaymentType.certificate:
        return params.containsKey('certificateId') && 
               (params.containsKey('payment_id') || params.containsKey('transaction_id'));
      
      case PaymentType.fees:
        return (params.containsKey('feesPaymentId') || 
                params.containsKey('templateId')) && 
               params.containsKey('payload');
      
      case PaymentType.library:
        return params.containsKey('allotmentId') && 
               (params.containsKey('transaction_id') || params.containsKey('payment_id'));
    }
    
    // // If no clear success indicators, assume failure for safety
    // return false;
  }

  String get _paymentTypeTitle {
    switch (widget.paymentType) {
      case PaymentType.certificate:
        return 'Certificate Payment';
      case PaymentType.fees:
        return 'Fees Payment';
      case PaymentType.library:
        return 'Library Fine Payment';
    }
  }

  @override
  void dispose() {
    // Mark as completed to prevent any late callbacks
    _paymentCompleted = true;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_paymentTypeTitle),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () {
            widget.onPaymentComplete(false, null);
            Navigator.of(context).pop();
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              controller.reload();
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: controller),
          if (isLoading)
            const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Loading payment gateway...'),
                ],
              ),
            ),
        ],
      ),
    );
  }
}