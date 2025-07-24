

import 'package:get/get.dart';
import 'package:office_book_app/utils/date_conversion.dart';
import 'package:office_book_app/utils/logger_service.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import 'package:get_storage/get_storage.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../repo/configuration_repo.dart';
import '../model/configuration_model.dart';

class ConfigurationController extends GetxController {
  final String configurationListKey = 'configurationListKey';

  bool isLoading = true;
  ConfigurationsModel? _configurationsModel;
  ConfigurationsModel? get configurationsModel => _configurationsModel;


  String _currentDateFormat = 'yyyy-MM-dd';
  String get currentDateFormat => _currentDateFormat;

  final ConfigurationRepo configurationRepo = ConfigurationRepo();

  @override
  void onInit() {
    super.onInit();
    initializeConfiguration();
    LoggerService.log('ConfigurationController initialized');
  }

 
  Future<void> initializeConfiguration() async {
    await getAllConfigurations();
  }

  Future<void> refreshData() async {
    await getAllConfigurations();
  }

  Future<void> getAllConfigurations() async {
    try {
      isLoading = true;
      update([configurationListKey]);

      String? clientId = GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      
      

       LoggerService.log('🔄 Fetching configurations for client: $clientId');
      _configurationsModel = await configurationRepo.getAllConfigurations(clientId: clientId.toString());

      if (_configurationsModel?.data != null) {
        // Find date format configuration
        final dateFormatConfig = _configurationsModel!.data!.firstWhere(
          (item) => item.type?.toUpperCase() == 'DATEFORMAT',
          orElse: () => ConfigurationData(),
        );

        final apiFormat = dateFormatConfig.value;
         LoggerService.log('🔍 Found date format in API: $apiFormat');

        if (apiFormat != null && apiFormat.isNotEmpty) {
          final dartFormat = _convertApiFormatToDart(apiFormat);
           LoggerService.log('🔄 Converting to Dart format: $dartFormat');
          
          // Update both the static class and local variable
          DateTimeConversion.dateFormat = dartFormat;
          _currentDateFormat = dartFormat;
          
           LoggerService.log('✅ Date format successfully updated to: $dartFormat');
        } else {
           LoggerService.log('⚠️ No date format found in API response, using default');
          DateTimeConversion.resetToDefault();
          _currentDateFormat = 'yyyy-MM-dd';
        }
      } else {
         LoggerService.log('❌ No configuration data received from API');
        _handleError("No configuration data received");
        return;
      }

      isLoading = false;
      update([configurationListKey]);
      
       LoggerService.log('🎉 Configuration loaded successfully');
      
    } catch (e) {
       LoggerService.log('❌ Error in getAllConfigurations: $e');
      _handleError("Failed to load configurations: $e");
    }
  }

  void _handleError(String message) {
    isLoading = false;
    update([configurationListKey]);
    ToastServices.error("Error", message);
    
  
    DateTimeConversion.resetToDefault();
    _currentDateFormat = 'yyyy-MM-dd';
  }

 
  String _convertApiFormatToDart(String apiFormat) {
    String dartFormat = apiFormat;
    
   
    final conversions = {
      'YYYY': 'yyyy',  
      'YY': 'yy',      
      'DD': 'dd',      
      'MM': 'MM',      
      'mm': 'MM',      
      'dd': 'dd',      
      'D': 'd',        
      'M': 'M',        
    };

    conversions.forEach((apiPattern, dartPattern) {
      dartFormat = dartFormat.replaceAll(apiPattern, dartPattern);
    });

     LoggerService.log('📝 Format conversion: $apiFormat -> $dartFormat');
    return dartFormat;
  }

  /// Get a specific configuration by type
  ConfigurationData? getConfigurationByType(String type) {
    if (_configurationsModel?.data == null) return null;
    
    try {
      return _configurationsModel!.data!.firstWhere(
        (item) => item.type?.toUpperCase() == type.toUpperCase(),
        orElse: () => ConfigurationData(),
      );
    } catch (e) {
       LoggerService.log('Error getting configuration by type: $e');
      return null;
    }
  }

  /// Get currency configuration
  String? getCurrency() {
    final currencyConfig = getConfigurationByType('CURRENCY');
    return currencyConfig?.value ?? 'USD'; // Default to USD
  }

  
  void refreshDateFormat() {
    final dateFormatConfig = getConfigurationByType('DATEFORMAT');
    if (dateFormatConfig?.value != null) {
      final dartFormat = _convertApiFormatToDart(dateFormatConfig!.value!);
      DateTimeConversion.dateFormat = dartFormat;
      _currentDateFormat = dartFormat;
      update([configurationListKey]);
       LoggerService.log('🔄 Date format manually refreshed to: $dartFormat');
    }
  }
}