import 'dart:io';
import 'dart:async';

import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:geolocator/geolocator.dart';
import 'package:office_book_app/environment_config/app_loader.dart';
import 'package:office_book_app/utils/logger_service.dart';

class BackgroundServiceHelper {
  static bool _isInitialized = false;

  Future<void> initializeService() async {
    try {
      if (_isInitialized) {
        LoggerService.log("Background service already initialized");
        return;
      }      
      
      final service = FlutterBackgroundService();
      if (Platform.isIOS) {
        await _setupIOSLocationSettings();
      }
      const AndroidNotificationChannel channel = AndroidNotificationChannel(
        'my_foreground',
        'MY FOREGROUND SERVICE',
        description: 'This channel is used for location tracking.',
        importance: Importance.low,
      );

      final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
          FlutterLocalNotificationsPlugin();

      if (Platform.isIOS || Platform.isAndroid) {
        await flutterLocalNotificationsPlugin.initialize(
          const InitializationSettings(
            iOS: DarwinInitializationSettings(
              requestAlertPermission: true,
              requestBadgePermission: true,
              requestSoundPermission: true,
            ),
            android: AndroidInitializationSettings('ic_bg_service_small'),
          ),
        );
      }

      if (Platform.isAndroid) {
        await flutterLocalNotificationsPlugin
            .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>()
            ?.createNotificationChannel(channel);
      }

      await service.configure(
        androidConfiguration: AndroidConfiguration(
          onStart: onStart,
          autoStart: false,
          isForegroundMode: true,
          notificationChannelId: 'my_foreground',
          initialNotificationTitle: 'Location Tracking',
          initialNotificationContent: 'Initializing location tracking...',
          foregroundServiceNotificationId: 888,
        ),
        iosConfiguration: IosConfiguration(
          autoStart: false,
          onForeground: onStart,
          onBackground: onIosBackground,
        ),
      );

      _isInitialized = true;
      LoggerService.log("Background service initialized successfully");
      
    } catch (e) {
      LoggerService.error("Failed to initialize background service: $e");
      rethrow;
    }
  }

  Future<void> _setupIOSLocationSettings() async {
    if (!Platform.isIOS) return;
    
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      
      if (permission == LocationPermission.whileInUse) {
        LoggerService.log("iOS: Requesting 'always' location permission");
        permission = await Geolocator.requestPermission();
      }
      
      LoggerService.log("iOS: Location permission status: $permission");
    } catch (e) {
      LoggerService.error("iOS location setup error: $e");
    }
  }

  // iOS-optimized location settings
  LocationSettings get _iOSLocationSettings => Platform.isIOS 
    ? AppleSettings(
        accuracy: LocationAccuracy.high,
        activityType: ActivityType.automotiveNavigation, 
        distanceFilter: 10,
        pauseLocationUpdatesAutomatically: false,
        showBackgroundLocationIndicator: true,
      )
    : const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10,
        timeLimit: Duration(seconds: 10),
      );

  Future<void> startService() async {
    try {
      LoggerService.log("Starting background service...");
      
      final service = FlutterBackgroundService();
      if (!_isInitialized) {
        await initializeService();
      }
      bool isRunning = await service.isRunning();
      if (isRunning) {
        LoggerService.log("Background service is already running");
        return;
      }    
      bool hasPermission = await _requestLocationPermissions();
      if (!hasPermission) {
        throw Exception("Location permissions required");
      }
      bool started = await service.startService();
      
      if (started) {
        LoggerService.log("Background service started successfully");
        if (Platform.isIOS) {
          await Future.delayed(const Duration(seconds: 2));
        } else {
          await Future.delayed(const Duration(milliseconds: 300));
        }
        bool verified = await service.isRunning();
        if (verified) {
          LoggerService.log("Background service verified running");
        } else {
          LoggerService.log("Background service started but verification failed");
        }
      } else {
        throw Exception("Failed to start background service");
      }
    } catch (e) {
      LoggerService.error("Error in startService: $e");
      rethrow;
    }
  }

  Future<void> stopService() async {
    try {
      LoggerService.log("Stopping background service...");
      
      final service = FlutterBackgroundService();
      bool isRunning = await service.isRunning();

      if (!isRunning) {
        LoggerService.log("Background service is not running");
        return;
      }
      service.invoke("stopService");
      
      int waitTime = Platform.isIOS ? 1000 : 500;
      await Future.delayed(Duration(milliseconds: waitTime));
      
      bool stillRunning = await service.isRunning();
      if (!stillRunning) {
        LoggerService.log("Background service stopped successfully");
      } else {
        LoggerService.log("Background service may still be running");
      }
      
    } catch (e) {
      LoggerService.error("Error in stopService: $e");
      rethrow;
    }
  }

  Future<bool> isServiceRunning() async {
    try {
      final service = FlutterBackgroundService();
      bool isRunning = await service.isRunning();
      return isRunning;
    } catch (e) {
      LoggerService.error("Error checking service status: $e");
      return false;
    }
  }

  Future<bool> _requestLocationPermissions() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          LoggerService.log("Location permissions denied by user");
          return false;
        }
      }
      if (permission == LocationPermission.deniedForever) {
        LoggerService.log("Location permissions permanently denied");
        return false;
      }
      // iOS specific: Check if we have 'always' permission for background
      if (Platform.isIOS && permission == LocationPermission.whileInUse) {
        LoggerService.log("iOS: Only 'While In Use' permission. Background tracking may be limited.");
      }
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        LoggerService.log("Location services are disabled");
        return false;
      }

      LoggerService.log("Location permissions granted: $permission");
      return true;
      
    } catch (e) {
      LoggerService.error("Error requesting location permissions: $e");
      return false;
    }
  }

  Future<Position?> getCurrentLocation() async {
    try {
      bool hasPermission = await _requestLocationPermissions();
      if (!hasPermission) return null;
      
      Position position = await Geolocator.getCurrentPosition(
        locationSettings: _iOSLocationSettings,
      );
      
      LoggerService.log("Current location: ${position.latitude}, ${position.longitude}");
      return position;
      
    } catch (e) {
      LoggerService.error("Error getting current location: $e");
      return null;
    }
  }

  Stream<Position> get locationStream {
    return Geolocator.getPositionStream(locationSettings: _iOSLocationSettings);
  }

  Future<Map<String, bool>> getSystemHealthStatus() async {
    try {
      Map<String, bool> status = {
        'serviceInitialized': _isInitialized,
        'serviceRunning': await isServiceRunning(),
        'locationPermissionGranted': false,
        'locationServicesEnabled': false,
        'isIOS': Platform.isIOS,
        'hasAlwaysPermission': false,
      };

      LocationPermission permission = await Geolocator.checkPermission();
      status['locationPermissionGranted'] = permission == LocationPermission.always || 
                                           permission == LocationPermission.whileInUse;
      
      status['hasAlwaysPermission'] = permission == LocationPermission.always;
      status['locationServicesEnabled'] = await Geolocator.isLocationServiceEnabled();

      LoggerService.log("🏥 System Health Status: $status");
      return status;
      
    } catch (e) {
      LoggerService.error("Error checking system health: $e");
      return {
        'serviceInitialized': false,
        'serviceRunning': false,
        'locationPermissionGranted': false,
        'locationServicesEnabled': false,
        'isIOS': Platform.isIOS,
        'hasAlwaysPermission': false,
      };
    }
  }

  Future<String> getDiagnosticInfo() async {
    try {
      final health = await getSystemHealthStatus();
      final buffer = StringBuffer();
      buffer.writeln("=== Background Service Diagnostics ===");
      buffer.writeln("Platform: ${Platform.operatingSystem}");
      buffer.writeln("Service Initialized: ${health['serviceInitialized']}");
      buffer.writeln("Service Running: ${health['serviceRunning']}");
      buffer.writeln("Location Permission: ${health['locationPermissionGranted']}");
      buffer.writeln("Location Services: ${health['locationServicesEnabled']}");
      
      if (Platform.isIOS) {
        buffer.writeln("iOS Always Permission: ${health['hasAlwaysPermission']}");
      }
      
      buffer.writeln("Timestamp: ${DateTime.now()}");
      
      String diagnostics = buffer.toString();
      LoggerService.log(diagnostics);
      return diagnostics;
      
    } catch (e) {
      String error = "Error generating diagnostics: $e";
      LoggerService.error(error);
      return error;
    }
  }
}