import '../../../utils/dependency_locator.dart';
import '../../../utils/networks/network_service.dart';

class LeaveRequestRepo {
  static final _instance = LeaveRequestRepo._internal();
  LeaveRequestRepo._internal();
  factory LeaveRequestRepo() {
    return _instance;
  }

  NetworkService _service = getIt<NetworkService>();
}
