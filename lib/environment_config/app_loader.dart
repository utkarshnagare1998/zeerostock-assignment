import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/firebase_options.dart';
import 'package:office_book_app/utils/background_location_manger.dart';
import 'package:office_book_app/utils/background_service_helper.dart';

import '../utils/constants/app_colors.dart';
import '../utils/deep_links/deep_link_handler.dart';
import '../utils/dependency_locator.dart';
import '../utils/logger_service.dart';
import '../utils/mic/network_connectivity_service.dart';
import '../utils/navigation/route_manager.dart';
import '../utils/notification_service/get_server_key.dart';
import '../utils/notification_service/notification_service.dart';
import '../utils/notification_service/toaster_web_notification_toaster.dart';
import 'environment_config.dart';

import 'package:geolocator/geolocator.dart';


@pragma('vm:entry-point')
Future<bool> onIosBackground(ServiceInstance service) async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  return true;
}

@pragma('vm:entry-point')
void onStart(ServiceInstance service) async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();

  LoggerService.log("🚀 === BACKGROUND SERVICE STARTING ===");

  // Local instances
  final backgroundLocationManager = BackgroundLocationManger();
  Timer? apiTimer;

  // Local notifications setup
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  if (service is AndroidServiceInstance) {
    service.on('setAsForeground').listen((event) {
      LoggerService.log("📱 Switching to foreground service");
      service.setAsForegroundService();
    });

    service.on('setAsBackground').listen((event) {
      LoggerService.log("📱 Switching to background service");
      service.setAsBackgroundService();
    });
  }

  service.on('stopService').listen((event) {
    LoggerService.log("🛑 Stop service requested");
    backgroundLocationManager.stopListening();
    apiTimer?.cancel();
    service.stopSelf();
  });

  // Start Location Manager
  await Future.delayed(const Duration(seconds: 2));
  backgroundLocationManager.startListening();
  LoggerService.log("✅ Background Location Manager started");

  // Periodic API calls
  apiTimer = Timer.periodic(const Duration(minutes: 2), (timer) async {
    LoggerService.log("⏰ Timer tick: ${timer.tick}");
    await backgroundLocationManager.forceSendLocations();
  });

  // Listen for UI location updates
  final locationHelper = BackgroundServiceHelper();
  locationHelper.locationStream.listen((position) async {
    LoggerService.log(
        '📍 Updated location: Lat=${position.latitude}, Lng=${position.longitude}');

    // Device info
    final deviceInfo = DeviceInfoPlugin();
    String? device;
    try {
      if (Platform.isAndroid) {
        final androidInfo = await deviceInfo.androidInfo;
        device = androidInfo.model;
      } else if (Platform.isIOS) {
        final iosInfo = await deviceInfo.iosInfo;
        device = iosInfo.model;
      }
    } catch (e) {
      device = "Unknown";
    }

    // Send message back to main isolate
    service.invoke(
      'update',
      {
        "current_date": DateTime.now().toString(),
        "device": device,
        "location": {"lat": position.latitude, "lng": position.longitude},
      },
    );

    // Show foreground notification
    if (service is AndroidServiceInstance && await service.isForegroundService()) {
      flutterLocalNotificationsPlugin.show(
        888,
        'Location Service',
        'Lat=${position.latitude.toStringAsFixed(6)}, '
        'Lng=${position.longitude.toStringAsFixed(6)}',
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'my_foreground',
            'MY FOREGROUND SERVICE',
            channelDescription: 'Tracks location in background',
            icon: 'ic_bg_service_small',
            ongoing: true,
          ),
        ),
      );

      // Update system foreground notification
      service.setForegroundNotificationInfo(
        title: "Bus Trip Tracker",
        content:
            "Last update: ${DateTime.now().toString().substring(11, 19)}",
      );
    }
  });

  LoggerService.log("✅ === BACKGROUND SERVICE SETUP COMPLETE ===");
}

// @pragma('vm:entry-point')
// void onStart(ServiceInstance service) async {
//   WidgetsFlutterBinding.ensureInitialized();
//   DartPluginRegistrant.ensureInitialized();

//   LoggerService.log("🚀 === BACKGROUND SERVICE STARTING ===");

//   // Local instances (NOT global)
//   final backgroundLocationManager = BackgroundLocationManger();
//   Timer? apiTimer;

//   // Stop service
//   service.on('stopService').listen((event) {
//     LoggerService.log("🛑 Stop service requested");
//     backgroundLocationManager.stopListening();
//     apiTimer?.cancel();
//     service.stopSelf();
//   });

//   // Start Location Manager
//   await Future.delayed(const Duration(seconds: 2));
//   backgroundLocationManager.startListening();
//   LoggerService.log("✅ Background Location Manager started");

//   // Periodic API calls
//   apiTimer = Timer.periodic(const Duration(minutes: 2), (timer) async {
//     LoggerService.log("⏰ Timer tick: ${timer.tick}");
//     await backgroundLocationManager.forceSendLocations();
//   });

//   // Listen for UI location updates
//   final locationHelper = BackgroundServiceHelper();
//   locationHelper.locationStream.listen((position) {
//     LoggerService.log('📍 UI Location Update: ${position.latitude}, ${position.longitude}');
//     service.invoke('update', {
//       "current_date": DateTime.now().toString(),
//       "location": {"lat": position.latitude, "lng": position.longitude},
//     });
//   });

//   LoggerService.log("✅ === BACKGROUND SERVICE SETUP COMPLETE ===");
// }


// @pragma('vm:entry-point')
// void onStart(ServiceInstance service) async {
//     LoggerService.log("🚀 === BACKGROUND SERVICE STARTING ===");

//     WidgetsFlutterBinding.ensureInitialized();
//     DartPluginRegistrant.ensureInitialized();

//   // 2️⃣ Local notifications setup
//   final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
//       FlutterLocalNotificationsPlugin();

//   if (service is AndroidServiceInstance) {
//     service.on('setAsForeground').listen((event) {
//       service.setAsForegroundService();
//     });

//     service.on('setAsBackground').listen((event) {
//       service.setAsBackgroundService();
//     });
//   }

//   service.on('stopService').listen((event) {
//     service.stopSelf();
//   });
 
//     final BackgroundServiceHelper locationHelper = BackgroundServiceHelper();
//   locationHelper.locationStream.listen((Position position) async {
//     print('📍 Updated location: Lat=${position.latitude}, Lng=${position.longitude}');

//     // Device info
//     final deviceInfo = DeviceInfoPlugin();
//     String? device;
//     if (Platform.isAndroid) {
//       final androidInfo = await deviceInfo.androidInfo;
//       device = androidInfo.model;
//     } else if (Platform.isIOS) {
//       final iosInfo = await deviceInfo.iosInfo;
//       device = iosInfo.model;
//     }

//     // Send message back to main isolate
//     service.invoke(
//       'update',
//       {
//         "current_date": DateTime.now().toString(),
//         "device": device,
//         "location": {"lat": position.latitude, "lng": position.longitude},
//       },
//     );

//     if (service is AndroidServiceInstance && await service.isForegroundService()) {
//       flutterLocalNotificationsPlugin.show(
//         888,
//         'Location Service',
//         'Lat=${position.latitude}, Lng=${position.longitude}',
//         const NotificationDetails(
//           android: AndroidNotificationDetails(
//             'my_foreground',
//             'MY FOREGROUND SERVICE',
//             icon: 'ic_bg_service_small',
//             ongoing: true,
//           ),
//         ),
//       );

//       service.setForegroundNotificationInfo(
//         title: "Bus Trip Tracker",
//         content: "Last update: ${DateTime.now()}",

//       );
//     }
//   });
// }





@pragma('vm:entry-point')
Future<void> _firebaseBackgroundHandler(RemoteMessage message) async {
  // Initialize Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  if (message.notification?.title == "Visitor") {
    // playCustomSoundForVisitor();
  }

  // Print message details for debugging
  LoggerService.log("Background message received: ${message.messageId}");
  LoggerService.log("Background message data: ${message.data}");
}

class AppLoader {
  void loadApp(String path) async {
    await dotEnv.load(fileName: path);
    WidgetsFlutterBinding.ensureInitialized();
    await _preInit();
    runApp(const MyApp());
  }
}

Future<void> _preInit() async {
  try {
    await GetStorage.init();
    // Set system UI overlay style to transparent
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        systemNavigationBarColor: AppColors.backgroundColor,
        systemNavigationBarDividerColor: AppColors.transparent,
      ),
    );
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

    await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform);
    FirebaseMessaging.onBackgroundMessage(_firebaseBackgroundHandler);
    initDependencyLocator();
    await DeepLinkHandler().init();
    await getIt.allReady();
  } catch (e) {
    LoggerService.log("Error in _preInit: $e");
  }
}

// for remove scroll indicator
class NoThumbScrollBehavior extends ScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.stylus,
        PointerDeviceKind.trackpad,
      };
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final NotificationService _notificationService = NotificationService();
  final GetServerKey _getServerKey = GetServerKey();
  final NetworkConnectivityService _networkService = NetworkConnectivityService();

  @override
  void initState() {
    super.initState();
    BackgroundServiceHelper().initializeService();
    _notificationService.initialize(context);
    _networkService.initialize(context);
    getServiceToken();
  }

  @override
  void dispose() {
    _networkService.dispose();
    super.dispose();
  }

  Future<void> getServiceToken() async {
    String serverToken = await _getServerKey.getServerKeyToken();
    LoggerService.log("Server Token => $serverToken");
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      scrollBehavior: NoThumbScrollBehavior().copyWith(scrollbars: false),
      
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: const TextScaler.linear(1.0),
          ),
          child: Overlay(
            key: WebToastNotificationService.overlayKey,
            initialEntries: [
              OverlayEntry(
                builder: (context) => child ?? const SizedBox.shrink(),
              ),
            ],
          ),
        );
      },
      
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.transparent),
        useMaterial3: true,
        splashColor: AppColors.transparent,
        highlightColor: AppColors.transparent,
        bottomNavigationBarTheme:
            const BottomNavigationBarThemeData(elevation: 8.0),
        bottomSheetTheme: const BottomSheetThemeData(
          backgroundColor: AppColors.buttonBackgroundColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(26.0),
            ),
          ),
        ),
        scaffoldBackgroundColor: Colors.transparent,
      ),
      routerDelegate: AppRouter.router.routerDelegate,
      routeInformationParser: AppRouter.router.routeInformationParser,
      routeInformationProvider: AppRouter.router.routeInformationProvider,
    );
  }

  void subscribe() {
    _notificationService.messaging.subscribeToTopic('Admin');
  }
}