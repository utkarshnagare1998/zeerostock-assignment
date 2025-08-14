import 'dart:async';
import 'package:flutter/services.dart';
import 'package:get_storage/get_storage.dart';
import 'package:location/location.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import 'package:office_book_app/utils/networks/end_point.dart';
import '../../../utils/logger_service.dart';

class BackgroundLocationService {
  static final _instance = BackgroundLocationService._internal();
  BackgroundLocationService._internal();
  factory BackgroundLocationService() {
    return _instance;
  }

  static const MethodChannel _methodChannel = 
      MethodChannel('com.yourapp.background_location');
  
  static final Location _location = Location();
  static bool _isTracking = false;
  static Function(double lat, double lon)? _onLocationUpdate;

  static bool get isTracking => _isTracking;

  /// Initialize permissions and setup method channel
  static Future<bool> initialize() async {
    try {
      // Setup method channel listener
      _methodChannel.setMethodCallHandler(_handleMethodCall);
      
      // Check location permissions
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
        interval: 60000, // 1 minute
        distanceFilter: 0, // Track all location changes
      );

      // Initialize native background service
      await _methodChannel.invokeMethod('initialize');
      
      return true;
    } catch (e) {
      LoggerService.log("Error initializing background location service: $e");
      return false;
    }
  }

  /// Handle method calls from native side
  static Future<void> _handleMethodCall(MethodCall call) async {
    switch (call.method) {
      case 'onLocationUpdate':
        final double lat = call.arguments['latitude'];
        final double lon = call.arguments['longitude'];
        final bool isSimulator = call.arguments['isSimulator'] ?? false;
        
        LoggerService.log("Background location update: $lat, $lon ${isSimulator ? '(Simulator)' : '(Real Device)'}");
        _onLocationUpdate?.call(lat, lon);
        break;
      case 'onServiceStopped':
        LoggerService.log("Background service stopped");
        _isTracking = false;
        break;
    }
  }

  /// Start background location tracking with trip data
  static Future<bool> startBackgroundTrackingWithTripData({
    required Function(double lat, double lon) onLocationUpdate,
    required String clientId,
    required String tripId,
    String? baseUrl
  }) async {
      // Handle default baseUrl inside the method
  baseUrl ??= "https://${EndPoint.appBaseUrl}";

    if (_isTracking) {
      LoggerService.log("Background tracking already active");
      return true;
    }

    _onLocationUpdate = onLocationUpdate;
    
    bool ready = await initialize();
    if (!ready) {
      LoggerService.log("Failed to initialize background location service");
      return false;
    }

    try {
      // Get initial location
      final initialLoc = await _location.getLocation();
      if (initialLoc.latitude != null && initialLoc.longitude != null) {
        onLocationUpdate(initialLoc.latitude!, initialLoc.longitude!);
      }

      // Get token from local storage
      final token = GetStorage().read(LocalStorageKeyStrings.accessToken);
      
      // Validate required parameters
      if (clientId.isEmpty || tripId.isEmpty) {
        LoggerService.log("Error: Missing required trip data - clientId: $clientId, tripId: $tripId");
        return false;
      }
      
      // Validate token
      if (token == null || token.toString().isEmpty) {
        LoggerService.log("Warning: No access token found in local storage");
      }

      LoggerService.log("Starting background service with trip data:");
      LoggerService.log("- Client ID: $clientId");
      LoggerService.log("- Trip ID: $tripId");
      LoggerService.log("- Base URL: $baseUrl");
      LoggerService.log("- Token exists: ${token != null && token.toString().isNotEmpty}");

      // Start native background service with trip data including token
      final bool success = await _methodChannel.invokeMethod('startBackgroundTrackingWithTripData', {
        'clientId': clientId,
        'tripId': tripId,
        'baseUrl': baseUrl,
        'authToken': token?.toString(),
      });
      
      if (success) {
        _isTracking = true;
        LoggerService.log("Background location tracking with trip data started successfully");
        return true;
      } else {
        LoggerService.log("Failed to start background location tracking with trip data");
        return false;
      }
      
    } catch (e) {
      LoggerService.log("Error starting background tracking with trip data: $e");
      return false;
    }
  }

  /// Update trip data in running service
  static Future<void> updateTripData({
    required String clientId,
    required String tripId,
    String? baseUrl,
  }) async {
    try {
      // Get the latest token from storage
      final token = GetStorage().read(LocalStorageKeyStrings.accessToken);
      
      await _methodChannel.invokeMethod('updateTripData', {
        'clientId': clientId,
        'tripId': tripId,
        'baseUrl': baseUrl ?? "https://${EndPoint.appBaseUrl}",
        'authToken': token?.toString(),
      });
      LoggerService.log("Trip data updated in background service with fresh token");
    } catch (e) {
      LoggerService.log("Error updating trip data: $e");
    }
  }

  /// Clear trip data (stop API calls but keep location tracking)
  static Future<void> clearTripData() async {
    try {
      await _methodChannel.invokeMethod('clearTripData');
      LoggerService.log("Trip data cleared from background service - API calls will stop");
    } catch (e) {
      LoggerService.log("Error clearing trip data: $e");
    }
  }

  /// Stop background location tracking completely
  static Future<void> stopBackgroundTracking() async {
    if (!_isTracking) return;

    try {
      await _methodChannel.invokeMethod('stopBackgroundTracking');
      _isTracking = false;
      _onLocationUpdate = null;
      LoggerService.log("Background location tracking stopped completely");
    } catch (e) {
      LoggerService.log("Error stopping background tracking: $e");
    }
  }

  /// Check if background service is running
  static Future<bool> isBackgroundServiceRunning() async {
    try {
      return await _methodChannel.invokeMethod('isServiceRunning');
    } catch (e) {
      LoggerService.log("Error checking service status: $e");
      return false;
    }
  }

  /// Force refresh of auth token in service
  static Future<void> refreshAuthToken() async {
    try {
      // final token = GetStorage().read(LocalStorageKeyStrings.accessToken);
      final clientId = GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      final tripId = GetStorage().read(LocalStorageKeyStrings.tripsId.toString());
      
      if (clientId != null && tripId != null) {
        await updateTripData(
          clientId: clientId,
          tripId: tripId,
        );
        LoggerService.log("Auth token refreshed in background service");
      }
    } catch (e) {
      LoggerService.log("Error refreshing auth token: $e");
    }
  }
}

// Updated LocationTrackerService to use background service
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

  /// Initialize permissions and settings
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
      distanceFilter: 0, // Track all location changes
    );

    return true;
  }

  /// Start tracking with background support and trip data
  static Future<bool> startTrackingWithTripData({
    required Function(double lat, double lon) onLocationUpdate,
    required String clientId,
    required String tripId,
    String? baseUrl,
  }) async {
      baseUrl ??= "https://${EndPoint.appBaseUrl}";
    
    if (_isTracking) {
      LoggerService.log("Location tracking already active");
      return true;
    }

    LoggerService.log("Starting location tracking with trip data:");
    LoggerService.log("- Client ID: $clientId");
    LoggerService.log("- Trip ID: $tripId");
    LoggerService.log("- Base URL: $baseUrl");

    // Start background location service with trip data
    final backgroundSuccess = await BackgroundLocationService.startBackgroundTrackingWithTripData(
      onLocationUpdate: onLocationUpdate,
      clientId: clientId,
      tripId: tripId,
      baseUrl: baseUrl,
    );
    
    if (!backgroundSuccess) {
      LoggerService.log("Failed to start background location tracking");
      return false;
    }
    
    // Also start foreground tracking for when app is active
    bool ready = await initialize();
    if (!ready) {
      LoggerService.log("Failed to initialize foreground location tracking");
      return false;
    }

    try {
      // Get initial location
      final initialLoc = await _location.getLocation();
      if (initialLoc.latitude != null && initialLoc.longitude != null) {
        onLocationUpdate(initialLoc.latitude!, initialLoc.longitude!);
      }

      // Periodic timer for foreground updates (backup to background service)
      _trackingTimer = Timer.periodic(const Duration(seconds: 60), (_) async {
        try {
          final locationData = await _location.getLocation();
          if (locationData.latitude != null && locationData.longitude != null) {
            onLocationUpdate(locationData.latitude!, locationData.longitude!);
          }
        } catch (e) {
          LoggerService.log("Error getting foreground location: $e");
        }
      });

      _isTracking = true;
      LoggerService.log("Location tracking started successfully with background support");
      return true;
      
    } catch (e) {
      LoggerService.log("Error starting foreground location tracking: $e");
      return false;
    }
  }

  /// Update trip data in both foreground and background services
  static Future<void> updateTripData({
    required String clientId,
    required String tripId,
    String? baseUrl,
  }) async {
    await BackgroundLocationService.updateTripData(
      clientId: clientId,
      tripId: tripId,
      baseUrl: baseUrl,
    );
  }

  /// Stop tracking and clear background API calls
  static Future<void> stopTracking() async {
    LoggerService.log("Stopping all location tracking...");
    
    // Stop background service
    await BackgroundLocationService.stopBackgroundTracking();
    
    // Stop foreground tracking
    _trackingTimer?.cancel();
    _locationSubscription?.cancel();
    _trackingTimer = null;
    _locationSubscription = null;
    _isTracking = false;
    
    LoggerService.log("All location tracking stopped and background API calls cleared");
  }

  /// Clear trip data (stops API calls but keeps location tracking active)
  static Future<void> clearTripData() async {
    await BackgroundLocationService.clearTripData();
  }

  /// Check if background service is running
  static Future<bool> isBackgroundServiceRunning() async {
    return await BackgroundLocationService.isBackgroundServiceRunning();
  }

  /// Refresh auth token in background service
  static Future<void> refreshAuthToken() async {
    await BackgroundLocationService.refreshAuthToken();
  }
}