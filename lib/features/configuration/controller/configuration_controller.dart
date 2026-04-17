

import 'package:get/get.dart';
import '../../../utils/date_conversion.dart';
import '../../../utils/logger_service.dart';
import 'package:get_storage/get_storage.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/dependency_locator.dart';
import '../repo/configuration_repo.dart';
import '../model/configuration_model.dart';
import '../model/hrms_configuration_response_model.dart';

class ConfigurationController extends GetxController {
  final String configurationListKey = 'configurationListKey';
  static const String hrmsConfigurationKey = 'hrmsConfigurationKey';

  bool isLoading = true;
  ConfigurationsModel? _configurationsModel;
  ConfigurationsModel? get configurationsModel => _configurationsModel;

  bool isHrmsConfigLoading = false;
  HrmsConfigurationResponseModel? hrmsConfigurationData;


  String _currentDateFormat = 'dd-MM-yyyy';
  String get currentDateFormat => _currentDateFormat;

final IConfigurationRepo configurationRepo = getIt<IConfigurationRepo>();

  @override
  void onInit() {
    super.onInit();
    initializeConfiguration();
    LoggerService.log('ConfigurationController initialized');
  }

 
  Future<void> initializeConfiguration() async {
    await getAllConfigurations();
    await fetchHrmsConfiguration();
  }

  Future<void> refreshData() async {
    await getAllConfigurations();
  }

  Future<void> loadNextPage() async {
    if (_configurationsModel?.hasNextPage == true) {
      final nextPage = (_configurationsModel?.currentPage ?? 0) + 1;
      await getAllConfigurations(page: nextPage);
    }
  }

  Future<void> loadPreviousPage() async {
    if (_configurationsModel?.hasPreviousPage == true) {
      final previousPage = (_configurationsModel?.currentPage ?? 1) - 1;
      if (previousPage > 0) {
        await getAllConfigurations(page: previousPage);
      }
    }
  }

  Future<void> loadPage(int page) async {
    await getAllConfigurations(page: page);
  }

  Future<void> getAllConfigurations({int page = 1, int limit = 100}) async {
    try {
      isLoading = true;
      update([configurationListKey]);

      String? clientId = GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      
      

       LoggerService.log('🔄 Fetching configurations for client: $clientId (page: $page, limit: $limit)');
      _configurationsModel = await configurationRepo.getAllConfigurations(
        clientId: clientId.toString(),
        page: page,
        limit: limit,
      );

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

  Future<void> fetchHrmsConfiguration({int page = 1, int limit = 10}) async {
    try {
      final clientId = GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      final  userId = GetStorage().read(LocalStorageKeyStrings.loggedInUserId.toString());

      isHrmsConfigLoading = true;
      update([hrmsConfigurationKey]);

      hrmsConfigurationData = await configurationRepo.getHrmsConfiguration(
        clientId: clientId,
        userId: userId,
        page: page,
        limit: limit,
      );

    } catch (e) {
      LoggerService.log(' Error in fetchHrmsConfiguration: $e');
    } finally {
      isHrmsConfigLoading = false;
      update([hrmsConfigurationKey]);
    }
  }
}



