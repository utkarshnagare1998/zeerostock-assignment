import '../../../utils/dependency_locator.dart';
import '../../../utils/networks/network_service.dart';

class ScannerRepo {
  static final _instance = ScannerRepo._internal();
  ScannerRepo._internal();
  factory ScannerRepo() {
    return _instance;
  }

 final NetworkService _service = getIt<NetworkService>();
}
