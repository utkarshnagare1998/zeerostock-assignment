
import 'package:get/get.dart';
import 'package:office_book_app/utils/date_conversion.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import 'package:get_storage/get_storage.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../repo/configuration_repo.dart';
import '../model/configuration_model.dart';


class ConfigurationController extends GetxController {
  final String configurationListKey = 'configurationListKey';

  static ConfigurationController to() {
    if (!Get.isRegistered<ConfigurationController>()) {
      Get.lazyPut<ConfigurationController>(() => ConfigurationController());
    }
    return Get.find<ConfigurationController>();
  }

  bool isLoading = true;
  ConfigurationsModel? _configurationsModel;
  ConfigurationsModel? get configurationsModel => _configurationsModel;

  final ConfigurationRepo configurationRepo = ConfigurationRepo();

  @override
  void onInit() {
    super.onInit();
    getAllConfigurations();
  }

  Future<void> refreshData() async {
    await getAllConfigurations();
  }

  Future<void> getAllConfigurations() async {
    try {
      isLoading = true;
      update([configurationListKey]);

      String? clientId = GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      _configurationsModel = await configurationRepo.getAllConfigurations(clientId: clientId.toString());

      // 🔥 Set API DATEFORMAT to DateTimeConversion
      final formatEntry = _configurationsModel?.data?.firstWhere(
        (item) => item['type'] == 'DATEFORMAT',
        orElse: () => {},
      );
      final apiFormat = formatEntry?['value'];

      if (apiFormat != null && apiFormat.isNotEmpty) {
        final dartFormat = _convertApiFormatToDart(apiFormat);
        DateTimeConversion.dateFormat = dartFormat;
      }

      isLoading = false;
      update([configurationListKey]);
    } catch (e) {
      isLoading = false;
      update([configurationListKey]);
      ToastServices.error("Error", "Something went wrong. Please try again later!");
    }
  }

  /// 🔥 Helper to convert API format like 'YYYY/MM/DD' to Dart's 'yyyy/MM/dd'
  String _convertApiFormatToDart(String apiFormat) {
    return apiFormat
        .replaceAll('YYYY', 'yyyy')
        .replaceAll('YY', 'yy')
        .replaceAll('DD', 'dd')
        .replaceAll('MM', 'MM');
  }
}
