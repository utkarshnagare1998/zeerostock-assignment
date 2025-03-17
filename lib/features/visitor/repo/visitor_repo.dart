import '../../../utils/dependency_locator.dart';
import '../../../utils/networks/network_service.dart';

class VisitorRepo {
  static final _instance = VisitorRepo._internal();
  VisitorRepo._internal();
  factory VisitorRepo() {
    return _instance;
  }

  NetworkService _service = getIt<NetworkService>();
}
