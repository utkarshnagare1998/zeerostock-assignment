import 'package:flutter/foundation.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'dart:io' show Platform;
import 'package:geolocator/geolocator.dart';

class DeviceHelper {
  static final _instance = DeviceHelper._internal();
  DeviceHelper._internal();
  factory DeviceHelper() {
    return _instance;
  }

  Future<String?> getDeviceId() async {
    final DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();

    if (kIsWeb) {
      final webInfo = await deviceInfo.webBrowserInfo;
      return webInfo.userAgent; 
    } else {
      try {
        if (Platform.isAndroid) {
          final androidInfo = await deviceInfo.androidInfo;
          return androidInfo.id;
        } else if (Platform.isIOS) {
          final iosInfo = await deviceInfo.iosInfo;
          return iosInfo.identifierForVendor;
        }
      } catch (e) {
        return 'Unknown';
      }
    }

    return null;
  }
  String getDeviceType() {
    if (kIsWeb) return "WEB";
    try {
      if (Platform.isAndroid) return "ANDROID";
      if (Platform.isIOS) return "IOS";
    } catch (e) {
      return "UNKNOWN";
    }
    return "UNKNOWN";
  }

  Future<Position?> getLocation() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) return null;
      }
      if (permission == LocationPermission.deniedForever) return null;
      return await Geolocator.getCurrentPosition();
    } catch (e) {
      return null;
    }
  }
  Future<Map<String, dynamic>> generateAvailabilityPayload(String userId, int availability) async {
    String? deviceId = await getDeviceId();
    String deviceType = getDeviceType(); 
    Position? position = await getLocation();

    return {
      "user_id": userId,
      "user_availability": availability,
      "device_type": deviceType,
      "device_id": deviceId ?? "unknown",
      "latitude": position?.latitude ?? 0.0,
      "longitude": position?.longitude ?? 0.0,
    };
  }
}
