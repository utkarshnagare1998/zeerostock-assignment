import 'dart:async';

import 'package:dio/dio.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/utils/background_service_helper.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import 'package:office_book_app/utils/logger_service.dart';

import 'networks/end_point.dart';

class BackgroundLocationManger {
  GetStorage? _storage;
  bool _isStorageInitialized = false;

  // Stores failed locations
  final List<Map<String, dynamic>> _pendingLocations = [];

  // Prevent concurrent API calls
  bool _isSending = false;

  // Stream subscription
  StreamSubscription<Position>? _locationSubscription;
  
  // Timer for direct location updates (fallback)
  Timer? _directLocationTimer;

  // Initialize storage safely
  Future<void> _initializeStorage() async {
    if (_isStorageInitialized && _storage != null) {
      return;
    }

    try {
      LoggerService.log("🔧 Initializing GetStorage in background service...");
      await GetStorage.init();
      _storage = GetStorage();
      _isStorageInitialized = true;
      LoggerService.log("✅ GetStorage initialized successfully");
    } catch (e) {
      LoggerService.log("❌ Failed to initialize GetStorage: $e");
      _isStorageInitialized = false;
    }
  }

  // Safe storage read with fallback
  T? _readFromStorage<T>(String key, {T? defaultValue}) {
    if (!_isStorageInitialized || _storage == null) {
      LoggerService.log("⚠️ Storage not initialized, returning default for key: $key");
      return defaultValue;
    }

    try {
      return _storage!.read(key) ?? defaultValue;
    } catch (e) {
      LoggerService.log("❌ Error reading from storage key '$key': $e");
      return defaultValue;
    }
  }

  void startListening() {
    LoggerService.log("Starting location listening...");
    _initializeStorage().then((_) {
      _startBackgroundServiceHelper();
      _startDirectLocationListening();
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
          LoggerService.log("⚠️ BackgroundServiceHelper: Received null position");
          return;
        }
        LoggerService.log("📍 BackgroundServiceHelper: New position received: Lat=${position.latitude}, Lng=${position.longitude}");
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

  void _startDirectLocationListening() {
    
    // Timer to get location every 30 seconds as fallback
    _directLocationTimer = Timer.periodic(const Duration(seconds: 30), (timer) async {
      try {
        LocationPermission permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.denied) {
          permission = await Geolocator.requestPermission();
        }
        
        if (permission == LocationPermission.deniedForever ||
            permission == LocationPermission.denied) {
          LoggerService.log("❌ Location permissions denied");
          return;
        }

        // Get current location
        bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
        LoggerService.log("Location service enabled: $serviceEnabled");
        
        if (!serviceEnabled) {
          LoggerService.log("Location services are disabled");
          return;
        }

        LoggerService.log("📍 Getting current position directly...");
        Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
          timeLimit: const Duration(seconds: 10),
        );

        LoggerService.log("📍 Direct location: Lat=${position.latitude}, Lng=${position.longitude}");
        await _addLocationToQueue(position.latitude, position.longitude, "DirectAccess");
        
      } catch (e) {
        LoggerService.log("❌ Error in direct location access: $e");
      }
    });
  }

  Future<void> _addLocationToQueue(double lat, double lng, String source) async {
    final locationData = {
      "coordinates": {"lat": lat, "lng": lng},
      "timestamp": DateTime.now().toIso8601String(),
      "source": source,
    };
    
    _pendingLocations.add(locationData);
    LoggerService.log("📍 [$source] Location added to queue: Lat=$lat, Lng=$lng");
    LoggerService.log("📊 Queue size: ${_pendingLocations.length}");
    
    // Optional: Send immediately on location update (uncomment if needed)
    // await _sendLocations();
  }

  Future<void> forceSendLocations() async {
    LoggerService.log("🔄 Force sending locations. Queue size: ${_pendingLocations.length}");
    await _initializeStorage();
    
    // if (_pendingLocations.isEmpty) {
    //   LoggerService.log("ℹ️ No pending locations to send");
    //   await _addLocationToQueue(12.9716, 77.5946, "TestLocation");
    // }

    await _sendLocations();
  }

  final Dio _dio = Dio();

  Future<void> _sendLocations() async {
    if (_isSending) {
      LoggerService.log("⏳ Already sending locations, skipping...");
      return;
    }

    if (_pendingLocations.isEmpty) {
      LoggerService.log("ℹ️ No locations to send");
      return;
    }

    await _initializeStorage();
    
    if (!_isStorageInitialized || _storage == null) {
      LoggerService.log("❌ Storage not initialized, cannot send locations");
      return;
    }

    _isSending = true;
    LoggerService.log("📤 Starting to send ${_pendingLocations.length} locations");

    try {
      String clientId = _readFromStorage<String>(LocalStorageKeyStrings.clientId.toString()) ?? "";
      final tripId = _readFromStorage(LocalStorageKeyStrings.tripsId.toString());
      final token = _readFromStorage<String>(LocalStorageKeyStrings.accessToken.toString()) ?? "";

      LoggerService.log("🔍 Storage Check:");
      LoggerService.log("   Storage Initialized: $_isStorageInitialized");
      LoggerService.log("   ClientId: ${clientId.isNotEmpty ? clientId : 'EMPTY'}");
      LoggerService.log("   TripId: ${tripId ?? 'NULL'}");
      LoggerService.log("   Token: ${token.isNotEmpty ? '${token.substring(0, 20)}...' : 'EMPTY'}");

      if (clientId.isEmpty || tripId == null) {
        LoggerService.log("Missing clientId or tripId. Cannot send locations.");
        return;
      }

      if (token.isEmpty) {
        LoggerService.log(" Missing access token. Cannot send locations.");
        return;
      }

      // Prepare locations data
      final List<Map<String, dynamic>> locationsToSend = _pendingLocations.map((loc) {
        return {
          "coordinates": {
            "lat": loc["coordinates"]["lat"],
            "lng": loc["coordinates"]["lng"],
          }
        };
      }).toList();

      // Build URL
      final url = "https://dt1wp7hrm9.execute-api.ap-south-1.amazonaws.com${EndPoint.updateActiveTripLocationUrl}$clientId/trip/$tripId";
      final response = await _dio.post(
        url,
        data: locationsToSend,
        options: Options(
          headers: {
            "Content-Type": "application/json",
            "Authorization": "Bearer $token",
            "Accept-Encoding": "gzip",
            "user-agent": "dio",
          },
          sendTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(seconds: 30),
        ),
      );

      if (response.statusCode == 201 && response.data["success"] == true) {
        LoggerService.log("✅ SUCCESS: Locations sent successfully");
        _pendingLocations.clear();
      } else {
        LoggerService.log("❌ API FAILURE: Unexpected response");
        LoggerService.log("📊 Got: Status ${response.statusCode} with data: ${response.data}");
      }
      
    } catch (e) {
      LoggerService.log("❌ === ERROR SENDING LOCATIONS ===");
      // Handle specific error types
    } finally {
      _isSending = false;
      LoggerService.log("🏁 Send locations process completed");
    }
  }

  // Get current location count in queue
  int getPendingLocationCount() {
    return _pendingLocations.length;
  }

  // Clear all pending locations (use with caution)
  void clearPendingLocations() {
    _pendingLocations.clear();
    LoggerService.log("🗑️ All pending locations cleared");
  }

  // Get latest location from queue
  Map<String, dynamic>? getLatestLocation() {
    if (_pendingLocations.isNotEmpty) {
      return _pendingLocations.last;
    }
    return null;
  }

  void stopListening() {
    _locationSubscription?.cancel();
    _locationSubscription = null;
    
    _directLocationTimer?.cancel();
    _directLocationTimer = null;
    
    LoggerService.log("🛑 Location listening stopped");
  }

  bool get isListening => _locationSubscription != null || _directLocationTimer != null;

  // void addTestLocation(double lat, double lng) {
  //   _pendingLocations.add({
  //     "coordinates": {"lat": lat, "lng": lng},
  //     "timestamp": DateTime.now().toIso8601String(),
  //     "source": "Manual Test"
  //   });
  //   LoggerService.log("🧪 Test location added. Queue size: ${_pendingLocations.length}");
  // }

  Map<String, dynamic> getDebugInfo() {
    return {
      "isListening": isListening,
      "pendingLocationCount": getPendingLocationCount(),
      "isSending": _isSending,
      "hasSubscription": _locationSubscription != null,
      "hasTimer": _directLocationTimer != null,
      "storageInitialized": _isStorageInitialized,
    };
  }
}