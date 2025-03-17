import '../../../utils/dependency_locator.dart';
import '../../../utils/networks/network_service.dart';

class RegulationRepo {
  static final _instance = RegulationRepo._internal();
  RegulationRepo._internal();
  factory RegulationRepo() {
    return _instance;
  }
  NetworkService _service = getIt<NetworkService>();
}
