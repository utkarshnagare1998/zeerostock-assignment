import 'package:app_links/app_links.dart';
import 'package:get_storage/get_storage.dart';

import '../logger_service.dart';
import 'processors/certificate_payment_deeplink_processor.dart';
import 'processors/deep_link_processor.dart';
import 'processors/library_payment_deeplink_processor.dart';
import 'processors/payment_deep_link_processor.dart';
import 'processors/some_other_processor.dart';

class DeepLinkHandler {
  static final DeepLinkHandler _instance = DeepLinkHandler._internal();
  factory DeepLinkHandler() => _instance;
  DeepLinkHandler._internal();

  static final AppLinks _appLinks = AppLinks();
  final GetStorage _storage = GetStorage();

  final List<DeepLinkProcessor> _processors = [
    CertificatePaymentDeepLinkProcessor(),
    LibraryPaymentDeepLinkProcessor(), 
    PaymentDeepLinkProcessor(),
    SomeOtherProcessor(),
  ];

  /// Initializes deep link handling
  Future<void> init({bool simulateTestLink = false}) async {
    try {
      if (simulateTestLink) {
        final testUri = Uri.parse(
          'schoolbook://certificates/certificates/request?certificateId=5b57c4a4-dbdd-42cb-9d38-65d3ca3c7b6a&product_details=&payload=oV05dfntXol__hKHoj_hM122dMmYaRM5ma2vL8RnQFrrC_ZQjCRC3MYwttd8oPQdgZlxj23O--qZbWkmpwIEVfk2gMi4ppPVN2t3fwQ-pXD5VzY5E56JfM5fNUR2D7izp37vkfDoEK7fdnKL7B8q-RUnzx_JxykDCHuM16n6J6rzG-iIjv0ECrT8ZrVIC_CPJQAoLgnK603yITxeT-_3mlJ-NPbe0ZN1CLQGYkUkSPA&merchant_code=PERP00276&scheme_code=PERP00276_S1'
        );

        LoggerService.log("Injecting test deep link: $testUri");
        _dispatch(testUri);
        return;
      }

      final Uri? initialLink = await _appLinks.getInitialLink();
      final String? lastLink = _storage.read('last_handled_link');

      if (initialLink != null && initialLink.toString() != lastLink) {
        LoggerService.log("New initial deep link: $initialLink");
        _storage.write('last_handled_link', initialLink.toString());
        Future.delayed(const Duration(seconds: 1), () => _dispatch(initialLink));
      }
    } catch (e) {
      LoggerService.log("Error reading initial link: $e");
    }

    _appLinks.uriLinkStream.listen(
      (Uri uri) {
       LoggerService.log("Stream deep link received: $uri");
        _dispatch(uri);
      },
      onError: (err) {
        LoggerService.log("Error listening to uriLinkStream: $err");
      },
    );
  }

  /// Dispatches the URI to the first matching processor
  void _dispatch(Uri uri) {
    for (final processor in _processors) {
      if (processor.canHandle(uri)) {
        LoggerService.log("Handled by: ${processor.runtimeType}");
        processor.handle(uri);
        return;
      }
    }
    LoggerService.log("No processor found for: $uri");
  }
}