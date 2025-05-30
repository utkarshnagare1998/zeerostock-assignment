/// Defines a contract that all deep link processors must follow.
abstract class DeepLinkProcessor {
  /// Determines whether this processor can handle the provided URI.
  bool canHandle(Uri uri);
  /// Handles the processing logic for the provided URI.
  Future<void> handle(Uri uri);
}
