import '../../../utils/dependency_locator.dart';
import '../../../utils/networks/network_service.dart';

class DashboardRepo {
  static final _instance = DashboardRepo._internal();
  DashboardRepo._internal();
  factory DashboardRepo() {
    return _instance;
  }
  NetworkService _service = getIt<NetworkService>();
}
