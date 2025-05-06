// Add these imports if not already present
import 'package:flutter/material.dart';
import 'package:office_book_app/utils/navigation/route_manager.dart';
import 'package:app_links/app_links.dart';
import 'dart:async';

import '../constants/local_storage_key_strings.dart';
import '../networks/toast_services/toast_services.dart';
import 'package:go_router/go_router.dart';

class DeepLinkHandler {
  static final DeepLinkHandler _instance = DeepLinkHandler._internal();

  factory DeepLinkHandler() {
    return _instance;
  }

  DeepLinkHandler._internal();

  static final AppLinks _appLinks = AppLinks();
  
  static Future<void>   initDeepLinks() async {
    // Handle case where app is started by the link
    try {
      final Uri? initialLink = await _appLinks.getInitialLink();
      if (initialLink != null) {
        _handleDeepLink(initialLink);
      }
    } catch (e) {
      debugPrint('Error getting initial link: $e');
    }

    // Handle case where app is resumed with a link
    _appLinks.uriLinkStream.listen((Uri uri) {
      _handleDeepLink(uri);
    });
  }

  static void _handleDeepLink(Uri uri) {
    if (uri.path.contains('payment-return')) {
      final templateId = uri.queryParameters['templateId'];
      final admissionId = uri.queryParameters['admissionId'];
      // Navigate to fees details screen
    // Navigate to fees details screen
    LocalStorageKeyStrings.appNavKey.currentContext?.go(AppRouter.feesDetailsScreen);
      ToastServices.success("Payment", "Payment completed successfully");
    }
  }

  
}
