import '../../../utils/dependency_locator.dart';
import '../../../utils/networks/network_service.dart';

class LeaveRepo {
  static final _instance = LeaveRepo._internal();
  LeaveRepo._internal();
  factory LeaveRepo() {
    return _instance;
  }
  final NetworkService _service = getIt<NetworkService>();
}
