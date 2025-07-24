import '../../../utils/networks/network_service.dart';
import '../../../utils/dependency_locator.dart';
import '../../../utils/networks/end_point.dart';
import '../model/configuration_model.dart';

class ConfigurationRepo {
  static final _instance = ConfigurationRepo._internal();
  ConfigurationRepo._internal();
  factory ConfigurationRepo() {
    return _instance;
  }

  final NetworkService _service = getIt<NetworkService>();

  
  Future<ConfigurationsModel?> getAllConfigurations({required String clientId}) async {
    try {
      ConfigurationsModel? configurationsModel;
      final response = await _service.getRequest(
        "${EndPoint.getConfigurationUrl}$clientId",
      );
      configurationsModel = ConfigurationsModel.fromJson(response);
      return configurationsModel;
    } catch (e) {
      return null;
    }
  }
}
