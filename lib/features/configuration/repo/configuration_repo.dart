
import '../../../utils/networks/network_service.dart';
import '../../../utils/dependency_locator.dart';
import '../../../utils/networks/end_point.dart';
import '../model/configuration_model.dart';

abstract class IConfigurationRepo {
  Future<ConfigurationsModel?> getAllConfigurations({
    required String clientId,
    int page = 1,
    int limit = 10,
  });
  Future<String?> getConfigurationValue({required String clientId, required String configurationType});
  Future<String?> getDateFormat({required String clientId});
  Future<String?> getCurrency({required String clientId});
}

class ConfigurationRepo implements IConfigurationRepo {
  static final _instance = ConfigurationRepo._internal();
  ConfigurationRepo._internal();
  factory ConfigurationRepo() {
    return _instance;
  }

  final NetworkService _service = getIt<NetworkService>();

  @override
  Future<ConfigurationsModel?> getAllConfigurations({
    required String clientId,
    int page = 1,
    int limit = 10,
  }) async {
    try {
      
      // Validate clientId
      if (clientId.isEmpty) {
        return null;
      }

      final response = await _service.getRequest(
        "${EndPoint.getConfigurationUrl}${clientId.toString()}",
        queryParameters: {
          "page": page.toString(),
          "limit": limit.toString(),
        }
      );
      
      if (response == null) {
        return null;
      }      
      ConfigurationsModel configurationsModel = ConfigurationsModel.fromJson(response);      
      return configurationsModel;
    } catch (e, stackTrace) {
      return null;
    }
  }

  // Optional: Add method to get specific configuration type
  @override
  Future<String?> getConfigurationValue({
    required String clientId, 
    required String configurationType
  }) async {
    try {
      final configs = await getAllConfigurations(
        clientId: clientId,
        page: 1,
        limit: 100, // Use a higher limit to get all configurations for searching
      );
      
      if (configs?.data != null) {
        final config = configs!.data!.firstWhere(
          (item) => item.type?.toUpperCase() == configurationType.toUpperCase(),
          orElse: () => ConfigurationData(),
        );
        return config.value;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Optional: Get date format specifically
  @override
  Future<String?> getDateFormat({required String clientId}) async {
    return await getConfigurationValue(
      clientId: clientId, 
      configurationType: 'DATEFORMAT'
    );
  }

  // Optional: Get currency format specifically  
  @override
  Future<String?> getCurrency({required String clientId}) async {
    return await getConfigurationValue(
      clientId: clientId, 
      configurationType: 'CURRENCY'
    );
  }
}