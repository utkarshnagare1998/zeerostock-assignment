import '../../../utils/dependency_locator.dart';
import '../../../utils/networks/network_service.dart';

class TaskRepo {
  static final _instance = TaskRepo._internal();
  TaskRepo._internal();
  factory TaskRepo() {
    return _instance;
  }

  NetworkService _service = getIt<NetworkService>();
}
