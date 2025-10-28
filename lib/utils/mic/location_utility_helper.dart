import 'package:geolocator/geolocator.dart';
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';

import '../logger_service.dart';
import '../networks/toast_services/toast_services.dart';
class LocationUtilityHelper {
  LocationUtilityHelper._internal();
  static final LocationUtilityHelper _instance = LocationUtilityHelper._internal();
  factory LocationUtilityHelper() => _instance;

  Future<Position?> getCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        final bool isRemote = GetStorage().read(LocalStorageKeyStrings.isRemoteLocation) == true;
        if (!isRemote) {
          ToastServices.error("Error", "Location services are disabled.");
        }
        return null;
      }
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          ToastServices.error("Error", "Location permission denied.");
          return null;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        ToastServices.error(
          "Error",
          "Location permissions are permanently denied. Please enable from settings.",
        );
        return null;
      }

      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
    } catch (e) {
      LoggerService.log("Error in LocationService: $e");
      ToastServices.error("Error", "Failed to get location.");
      return null;
    }
  }
}
