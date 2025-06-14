import 'dart:async';

import 'package:location/location.dart';

class LocationTrackerService {
  static final _instance = LocationTrackerService._internal();
  LocationTrackerService._internal();
  factory LocationTrackerService() {
    return _instance;
  }

  static final Location _location = Location();
  static Timer? _trackingTimer;
  static StreamSubscription<LocationData>? _locationSubscription;

  static bool _isTracking = false;

  static bool get isTracking => _isTracking;

  /// Initializes permissions and settings
  static Future<bool> initialize() async {
    bool serviceEnabled = await _location.serviceEnabled();
    if (!serviceEnabled) {
      serviceEnabled = await _location.requestService();
      if (!serviceEnabled) return false;
    }

    PermissionStatus permissionGranted = await _location.hasPermission();
    if (permissionGranted == PermissionStatus.denied) {
      permissionGranted = await _location.requestPermission();
      if (permissionGranted != PermissionStatus.granted) return false;
    }

    await _location.changeSettings(
      accuracy: LocationAccuracy.high,
      interval: 60000,
      distanceFilter: 0,
    );

    return true;
  }

  /// Start tracking
  static Future<void> startTracking(
      Function(double lat, double lon) onLocationUpdate) async {
    if (_isTracking) return;

    bool ready = await initialize();
    if (!ready) return;

    final initialLoc = await _location.getLocation();
    if (initialLoc.latitude != null && initialLoc.longitude != null) {
      onLocationUpdate(initialLoc.latitude!, initialLoc.longitude!);
    }

    _trackingTimer = Timer.periodic(const Duration(seconds: 60), (_) async {
      final locationData = await _location.getLocation();
      if (locationData.latitude != null && locationData.longitude != null) {
        onLocationUpdate(locationData.latitude!, locationData.longitude!);
      }
    });

    _locationSubscription?.cancel();
    // _locationSubscription = _location.onLocationChanged.listen((locationData) {
    //   if (locationData.latitude != null && locationData.longitude != null) {
    //     onLocationUpdate(locationData.latitude!, locationData.longitude!);
    //   }
    // });
    _isTracking = true;
  }

  /// Stop tracking
  static void stopTracking() {
    _trackingTimer?.cancel();
    _locationSubscription?.cancel();
    _trackingTimer = null;
    _locationSubscription = null;
    _isTracking = false;
  }
}
