import '../../../utils/dependency_locator.dart';
import '../../../utils/networks/network_service.dart';

class GroupRepo {
  static final _instance = GroupRepo._internal();
  GroupRepo._internal();
  factory GroupRepo() {
    return _instance;
  }

  final NetworkService _service = getIt<NetworkService>();
}
