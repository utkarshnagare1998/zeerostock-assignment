  import 'dart:developer' as dev;
import 'deep_link_processor.dart';

class SomeOtherProcessor implements DeepLinkProcessor {
  @override
  bool canHandle(Uri uri) {
    return uri.path == '/some/other/path';
  }

  @override
  Future<void> handle(Uri uri) async {
    dev.log("Handling other link: $uri");
    // Add navigation or logic
  }
}
