import 'package:http/http.dart';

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
      
      // Validate clientId
      if (clientId.isEmpty) {
        print('❌ Client ID is empty');
        return null;
      }

      final response = await _service.getRequest(
        "${EndPoint.getConfigurationUrl}${clientId.toString()}",
      );
      
      if (response == null) {
        print('❌ API response is null');
        return null;
      }

      // Debug: Print the response structure (remove in production)
      print('🔍 Response keys: ${response.keys.toList()}');
      
      ConfigurationsModel configurationsModel = ConfigurationsModel.fromJson(response);
      
      print('✅ Successfully parsed ${configurationsModel.data?.length ?? 0} configurations');
      
      return configurationsModel;
      
    } catch (e, stackTrace) {
      print('❌ Error in getAllConfigurations: $e');
      print('📍 Stack trace: $stackTrace');
      return null;
    }
  }

  // Optional: Add method to get specific configuration type
  Future<String?> getConfigurationValue({
    required String clientId, 
    required String configurationType
  }) async {
    try {
      final configs = await getAllConfigurations(clientId: clientId);
      
      if (configs?.data != null) {
        final config = configs!.data!.firstWhere(
          (item) => item.type?.toUpperCase() == configurationType.toUpperCase(),
          orElse: () => ConfigurationData(),
        );
        return config.value;
      }
      return null;
    } catch (e) {
      print('❌ Error getting configuration value: $e');
      return null;
    }
  }

  // Optional: Get date format specifically
  Future<String?> getDateFormat({required String clientId}) async {
    return await getConfigurationValue(
      clientId: clientId, 
      configurationType: 'DATEFORMAT'
    );
  }

  // Optional: Get currency format specifically  
  Future<String?> getCurrency({required String clientId}) async {
    return await getConfigurationValue(
      clientId: clientId, 
      configurationType: 'CURRENCY'
    );
  }
}