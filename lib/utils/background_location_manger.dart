import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/utils/background_service_helper.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import 'package:office_book_app/utils/logger_service.dart';

import 'networks/end_point.dart';

class BackgroundLocationManager {
  GetStorage? _storage;
  bool _isStorageInitialized = false;
  final List<Map<String, dynamic>> _pendingLocations = [];
  bool _isSending = false;
  StreamSubscription<Position>? _locationSubscription;
  Timer? _directLocationTimer;
  StreamSubscription<Position>? _significantLocationSubscription;

  // Initialize storage safely
  Future<void> _initializeStorage() async {
    if (_isStorageInitialized && _storage != null) {
      return;
    }
    try {
      LoggerService.log("Initializing GetStorage in background service...");
      await GetStorage.init();
      _storage = GetStorage();
      _isStorageInitialized = true;
      LoggerService.log("GetStorage initialized successfully");
    } catch (e) {
      LoggerService.log("Failed to initialize GetStorage: $e");
      _isStorageInitialized = false;
    }
  }

  // Safe storage read with fallback
  T? _readFromStorage<T>(String key, {T? defaultValue}) {
    if (!_isStorageInitialized || _storage == null) {
      LoggerService.log("Storage not initialized, returning default for key: $key");
      return defaultValue;
    }

    try {
      return _storage!.read(key) ?? defaultValue;
    } catch (e) {
      LoggerService.log("Error reading from storage key '$key': $e");
      return defaultValue;
    }
  }

  void startListening() {
    LoggerService.log("Starting location listening...");
    _initializeStorage().then((_) {
      _startBackgroundServiceHelper();
      _startDirectLocationListening();
      
      // iOS-specific: Start significant location changes
      if (Platform.isIOS) {
        _startSignificantLocationChanges();
      }
      
      LoggerService.log("Location listener setup complete");
    }).catchError((e) {
      LoggerService.log("Error in startListening: $e");
    });
  }

  void _startBackgroundServiceHelper() {
    try {
      final BackgroundServiceHelper locationHelper = BackgroundServiceHelper();
      _locationSubscription = locationHelper.locationStream.listen((position) async {
        if (position == null) {
          LoggerService.log("BackgroundServiceHelper: Received null position");
          return;
        }
        LoggerService.log("BackgroundServiceHelper: New position received: Lat=${position.latitude}, Lng=${position.longitude}");
        await _addLocationToQueue(position.latitude, position.longitude, "BackgroundServiceHelper");
      }, onError: (error) {
        LoggerService.log("BackgroundServiceHelper Location stream error: $error");
      }, onDone: () {
        LoggerService.log("BackgroundServiceHelper Location stream completed");
      });

      Timer(const Duration(seconds: 10), () {
        if (_pendingLocations.isEmpty) {
          LoggerService.log("No locations received from BackgroundServiceHelper after 10 seconds");
        }
      });
      
    } catch (e) {
      LoggerService.log("Error setting up BackgroundServiceHelper: $e");
    }
  }

  // iOS-specific: Use significant location changes for better background persistence
  void _startSignificantLocationChanges() {
    if (!Platform.isIOS) return;
    
    try {
      LoggerService.log("iOS: Starting significant location changes monitoring");
      
      final LocationSettings significantSettings = AppleSettings(
        accuracy: LocationAccuracy.reduced, // Use reduced accuracy to save battery
        activityType: ActivityType.automotiveNavigation,
        distanceFilter: 50, // Only trigger on significant movements (50m+)
        pauseLocationUpdatesAutomatically: false,
        showBackgroundLocationIndicator: false, // Don't show blue bar constantly
      );

      _significantLocationSubscription = Geolocator.getPositionStream(
        locationSettings: significantSettings
      ).listen((position) async {
        await _addLocationToQueue(position.latitude, position.longitude, "iOS-SignificantLocation");
      }, onError: (error) {
        LoggerService.log("iOS Significant Location stream error: $error");
      });
    } catch (e) {
      LoggerService.log("Error setting up iOS significant location changes: $e");
    }
  }

  void _startDirectLocationListening() {
    Duration timerInterval = Platform.isIOS 
        ? const Duration(minutes: 2)
        : const Duration(seconds: 30);
    
    _directLocationTimer = Timer.periodic(timerInterval, (timer) async {
      try {
        LocationPermission permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.denied || 
            permission == LocationPermission.deniedForever) {
          timer.cancel();
          return;
        }

        bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
        if (!serviceEnabled) {
          LoggerService.log("Location services are disabled");
          return;
        }

        LoggerService.log("Getting current position directly... (Timer: ${timer.tick})");
        
        LocationSettings settings = Platform.isIOS
            ? AppleSettings(
                accuracy: LocationAccuracy.high,
                activityType: ActivityType.automotiveNavigation,
                distanceFilter: 10,
                pauseLocationUpdatesAutomatically: false,
                showBackgroundLocationIndicator: true,
              )
            : const LocationSettings(
                accuracy: LocationAccuracy.high,
                timeLimit:  Duration(seconds: 10),
              );

        Position position = await Geolocator.getCurrentPosition(
          locationSettings: settings,
        ).timeout(
          const Duration(seconds: 15),
          onTimeout: () {
            throw TimeoutException('Location request timed out', const Duration(seconds: 15));
          },
        );

        LoggerService.log("Direct location: Lat=${position.latitude}, Lng=${position.longitude}");
        await _addLocationToQueue(position.latitude, position.longitude, "DirectAccess");
        
      } catch (e) {
        LoggerService.log("Error in direct location access: $e");
        if (e is TimeoutException && Platform.isIOS) {
          LoggerService.log("iOS: Location timeout, this is normal in background");
        }
      }
    });
  }

  Future<void> _addLocationToQueue(double lat, double lng, String source) async {
    final locationData = {
      "coordinates": {"lat": lat, "lng": lng},
      "timestamp": DateTime.now().toIso8601String(),
      "source": source,
      "platform": Platform.operatingSystem,
    };
    
    _pendingLocations.add(locationData);
    LoggerService.log("[$source] Location added to queue: Lat=$lat, Lng=$lng");
    LoggerService.log("Queue size: ${_pendingLocations.length}");
    
    if (Platform.isIOS && _pendingLocations.length >= 3) {
      LoggerService.log("iOS: Auto-sending locations (queue size: ${_pendingLocations.length})");
      await _sendLocations();
    }
  }

  Future<void> forceSendLocations() async {
    LoggerService.log("Force sending locations. Queue size: ${_pendingLocations.length}");
    await _initializeStorage();
    await _sendLocations();
  }

  final Dio _dio = Dio();

  Future<void> _sendLocations() async {
    if (_isSending) {
      LoggerService.log("Already sending locations, skipping...");
      return;
    }

    if (_pendingLocations.isEmpty) {
      LoggerService.log("No locations to send");
      return;
    }

    await _initializeStorage();
    
    if (!_isStorageInitialized || _storage == null) {
      LoggerService.log("Storage not initialized, cannot send locations");
      return;
    }

    _isSending = true;
    LoggerService.log("Starting to send ${_pendingLocations.length} locations");

    try {
      String clientId = _readFromStorage<String>(LocalStorageKeyStrings.clientId.toString()) ?? "";
      final tripId = _readFromStorage(LocalStorageKeyStrings.tripsId.toString());
      final token = _readFromStorage<String>(LocalStorageKeyStrings.accessToken.toString()) ?? "";
      if (clientId.isEmpty || tripId == null) {
        LoggerService.log("Missing clientId or tripId. Cannot send locations.");
        return;
      }

      if (token.isEmpty) {
        LoggerService.log("Missing access token. Cannot send locations.");
        return;
      }

      // Prepare locations data with platform info
      final List<Map<String, dynamic>> locationsToSend = _pendingLocations.map((loc) {
        return {
          "coordinates": {
            "lat": loc["coordinates"]["lat"],
            "lng": loc["coordinates"]["lng"],
          },
          "timestamp": loc["timestamp"],
          "source": loc["source"],
          "platform": loc["platform"] ?? Platform.operatingSystem,
        };
      }).toList();

      // Build URL
      final url = "https://vjlbumzku2.execute-api.ap-south-1.amazonaws.com${EndPoint.updateActiveTripLocationUrl}$clientId/trip/$tripId";
      
      
      final response = await _dio.post(
        url,
        data: locationsToSend,
        options: Options(
          headers: {
            "Content-Type": "application/json",
            "Authorization": "Bearer $token",
            "Accept-Encoding": "gzip",
            "user-agent": "dio-${Platform.operatingSystem}",
          },
          sendTimeout:const Duration(seconds: 30),
          receiveTimeout:const  Duration(seconds: 30),
        ),
      );

      if (response.statusCode == 201 && response.data["success"] == true) {
        LoggerService.log("SUCCESS: ${_pendingLocations.length} locations sent successfully");
        _pendingLocations.clear();
      } else {
        LoggerService.log("API FAILURE: Unexpected response");
      }
      
    } catch (e) {
      LoggerService.log("=== ERROR SENDING LOCATIONS ===");
      
      if (Platform.isIOS && _pendingLocations.length > 50) {
        LoggerService.log("iOS: Clearing old locations to prevent memory issues");
        _pendingLocations.removeRange(0, _pendingLocations.length ~/ 2);
      }
    } finally {
      _isSending = false;
      LoggerService.log("Send locations process completed");
    }
  }

  void stopListening() {
    _locationSubscription?.cancel();
    _locationSubscription = null;
    
    _directLocationTimer?.cancel();
    _directLocationTimer = null;
    
    _significantLocationSubscription?.cancel();
    _significantLocationSubscription = null;
    
    LoggerService.log("All location listening stopped");
  }

  bool get isListening => _locationSubscription != null || 
                         _directLocationTimer != null || 
                         _significantLocationSubscription != null;

  int getPendingLocationCount() {
    return _pendingLocations.length;
  }

  void clearPendingLocations() {
    _pendingLocations.clear();
    LoggerService.log("All pending locations cleared");
  }

  Map<String, dynamic>? getLatestLocation() {
    if (_pendingLocations.isNotEmpty) {
      return _pendingLocations.last;
    }
    return null;
  }

  Map<String, dynamic> getDebugInfo() {
    return {
      "platform": Platform.operatingSystem,
      "isListening": isListening,
      "pendingLocationCount": getPendingLocationCount(),
      "isSending": _isSending,
      "hasSubscription": _locationSubscription != null,
      "hasTimer": _directLocationTimer != null,
      "hasSignificantLocationSubscription": _significantLocationSubscription != null,
      "storageInitialized": _isStorageInitialized,
      "isIOS": Platform.isIOS,
    };
  }
}