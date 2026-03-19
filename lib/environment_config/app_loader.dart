import 'dart:async';
import 'dart:ui';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/environment_config/security/security_status_model.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';
import 'package:safe_device/safe_device.dart';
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
import 'security/security_warning_screen.dart';

// Constants for storage keys
const String securityCheckComplete = 'appSecurityCheckComplete';
const String isJailbroken = 'appIsJailBroken';
const String isMockLocation = 'appIsMockLocation';
const String isDeveloperMode = 'appIsDeveloperMode';
const String securityFailed = 'appSecurityFailed';

// Background service entry point
@pragma('vm:entry-point')
Future<bool> onIosBackground(ServiceInstance service) async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  return true;
}

// Background service initialization
@pragma('vm:entry-point')
void onStart(ServiceInstance service) async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();

  LoggerService.log("🚀 === BACKGROUND SERVICE STARTING ===");

  final backgroundLocationManager = BackgroundLocationManager();
  Timer? apiTimer;

  final FlutterLocalNotificationsPlugin notificationsPlugin =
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

  await Future.delayed(const Duration(seconds: 2));
  backgroundLocationManager.startListening();
  LoggerService.log(" Background Location Manager started");

  apiTimer = Timer.periodic(const Duration(minutes: 2), (timer) async {
    LoggerService.log(" Timer tick: ${timer.tick}");
    if (service is AndroidServiceInstance &&
        await service.isForegroundService()) {
      notificationsPlugin.show(
        888,
        'Bus Trip Tracker',
        'Bus tracking active',
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'my_foreground',
            'MY FOREGROUND SERVICE',
            icon: 'ic_bg_service_small',
            ongoing: true,
          ),
        ),
      );
      service.setForegroundNotificationInfo(
        title: "Bus Trip Tracker",
        content:
            "Your bus trip is active, Last updated at: ${DateTime.now()}",
      );
    }
    await backgroundLocationManager.forceSendLocations();
  });

  LoggerService.log("✅ === BACKGROUND SERVICE SETUP COMPLETE ===");
}

// Firebase background message handler
@pragma('vm:entry-point')
Future<void> _firebaseBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  LoggerService.log("Background message received: ${message.messageId}");
  LoggerService.log("Background message data: ${message.data}");
}

// App loader class
class AppLoader {
  void loadApp(String path) async {
    await dotEnv.load(fileName: path);
    WidgetsFlutterBinding.ensureInitialized();
    await _preInit();
    GetStorage().write('api_base_url', EnvironmentConfiguration.baseUrlApi);
    runApp(const MyApp());
  }
}

// Pre-initialization setup
Future<void> _preInit() async {
  await GetStorage.init();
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
    options: DefaultFirebaseOptions.currentPlatform,
  );

  FirebaseMessaging.onBackgroundMessage(_firebaseBackgroundHandler);

  // await FirebaseCrashlytics.instance
  //     .setCrashlyticsCollectionEnabled(kReleaseMode);

  // if (kReleaseMode) {
  //   FlutterError.onError = FirebaseCrashlytics.instance
  //       .recordFlutterFatalError;

  //   PlatformDispatcher.instance.onError = (error, stack) {
  //     FirebaseCrashlytics.instance
  //         .recordError(error, stack, fatal: true);
  //     return true;
  //   };
  // }
  initDependencyLocator();
  await DeepLinkHandler().init();
  await getIt.allReady();
}

// Custom scroll behavior
class NoThumbScrollBehavior extends ScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.stylus,
        PointerDeviceKind.trackpad,
      };
}

// Main app widget
class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final NotificationService _notificationService = NotificationService();
  final GetServerKey _getServerKey = GetServerKey();
  final NetworkConnectivityService _networkService =
      NetworkConnectivityService();
  final GetStorage _storage = GetStorage();

  late SecurityStatus _securityStatus;

  @override
  void initState() {
    super.initState();
    _securityStatus = SecurityStatus();
    _performSecurityChecks();
  }

  Future<void> _performSecurityChecks() async {
    try {
      final LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        await Geolocator.requestPermission();
      }

      _securityStatus.isJailBroken = await SafeDevice.isJailBroken ?? false;
      _securityStatus.isMockLocation = await SafeDevice.isMockLocation ?? false;
      _securityStatus.isDeveloperMode =
          await SafeDevice.isDevelopmentModeEnable ?? false;
      _logSecurityChecks();

      if (_securityStatus.isFailed) {
        _saveSecurityFailure();
      } else {
        _initializeServices();
        _storage.write(securityFailed, false);
      }
      setState(() {
        _securityStatus.checksComplete = true;
      });
    } catch (e) {
      LoggerService.log(" Security check failed: $e");
      setState(() {
        _securityStatus.checksComplete = true;
      });
    }
  }

  void _logSecurityChecks() {
    LoggerService.log(" Device Security Check:");
    LoggerService.log("   Jailbroken/Rooted: ${_securityStatus.isJailBroken}");
    LoggerService.log("   Mock Location: ${_securityStatus.isMockLocation}");
    LoggerService.log("   Developer Mode: ${_securityStatus.isDeveloperMode}");
  }

  void _saveSecurityFailure() {
    _storage.write(securityFailed, true);
    _storage.write(isJailbroken, _securityStatus.isJailBroken);
    _storage.write(isMockLocation, _securityStatus.isMockLocation);
    _storage.write(isDeveloperMode, _securityStatus.isDeveloperMode);
  }

  void _initializeServices() {
    BackgroundServiceHelper().initializeService();
    _notificationService.initialize(context);
    _networkService.initialize(context);
    _getServiceToken();
  }

  Future<void> _getServiceToken() async {
    final String serverToken = await _getServerKey.getServerKeyToken();
    LoggerService.log("Server Token => $serverToken");
  }

  @override
  void dispose() {
    _networkService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_securityStatus.checksComplete) {
      return _buildLoadingScreen();
    }

    if (_securityStatus.isFailed) {
      return _buildSecurityWarningScreen();
    }

    return _buildMainApp();
  }

  Widget _buildLoadingScreen() {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: AppColors.backgroundColor,
        body:  Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
             const CircularProgressIndicator(color: AppColors.white,),
              16.height,
              Text('Verifying device security...',style: AppTextStyle.mediumNormalText.copyWith( color: AppColors.white,fontSize: 22)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSecurityWarningScreen() {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: AppColors.backgroundColor,
        body: SecurityWarningScreen(
          securityStatus: _securityStatus,
        ),
      ),
    );
  }

  Widget _buildMainApp() {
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