import '../../../utils/dependency_locator.dart';
import '../../../utils/networks/network_service.dart';

class ProfileRepo {
  static final _instance = ProfileRepo._internal();
  ProfileRepo._internal();
  factory ProfileRepo() {
    return _instance;
  }

  NetworkService _service = getIt<NetworkService>();
}
