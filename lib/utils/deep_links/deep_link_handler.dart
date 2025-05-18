import 'dart:developer' as dev;
import 'package:app_links/app_links.dart';
import 'package:get_storage/get_storage.dart'; // Assuming you're using GetStorage for persistence

import 'processors/deep_link_processor.dart';
import 'processors/payment_deep_link_processor.dart';
import 'processors/some_other_processor.dart';

class DeepLinkHandler {
  static final DeepLinkHandler _instance = DeepLinkHandler._internal();
  factory DeepLinkHandler() => _instance;
  DeepLinkHandler._internal();

  static final AppLinks _appLinks = AppLinks();
  final GetStorage _storage = GetStorage(); // ✅ Defined storage instance

  final List<DeepLinkProcessor> _processors = [
    PaymentDeepLinkProcessor(),
    SomeOtherProcessor(),
  ];

  /// Initializes deep link handling
  Future<void> init() async {
    try {
      final Uri? initialLink = await _appLinks.getInitialLink();
      final String? lastLink = _storage.read('last_handled_link');

      if (initialLink != null && initialLink.toString() != lastLink) {
        dev.log("New initial deep link: $initialLink");
        _storage.write('last_handled_link', initialLink.toString());

        // Handle after slight delay
        Future.delayed(const Duration(seconds: 1), () => _dispatch(initialLink));
      }
    } catch (e) {
      dev.log("Error reading initial link: $e");
    }

    // ✅ Listen for real-time link clicks only
    _appLinks.uriLinkStream.listen(
      (Uri uri) {
        dev.log("Stream deep link received: $uri");
        _dispatch(uri);
      },
      onError: (err) {
        dev.log("Error listening to uriLinkStream: $err");
      },
    );
  }

  /// Dispatches the URI to the first matching processor
  void _dispatch(Uri uri) {
    for (final processor in _processors) {
      if (processor.canHandle(uri)) {
        dev.log("Handled by: ${processor.runtimeType}");
        processor.handle(uri);
        return;
      }
    }
    dev.log("No processor found for: $uri");
  }
}
