import 'dart:async';
import 'dart:developer';
import 'dart:ui';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get_storage/get_storage.dart';
import 'package:just_audio/just_audio.dart';
import 'package:office_book_app/firebase_options.dart';
import 'package:vibration/vibration.dart';

import '../utils/constants/app_colors.dart';
import '../utils/deep_links/deep_link_handler.dart';
import '../utils/dependency_locator.dart';
// import '../utils/mic/deeplink_handler.dart';
import '../utils/logger_service.dart';
import '../utils/mic/network_connectivity_service.dart';
import '../utils/navigation/route_manager.dart';
import '../utils/notification_service/get_server_key.dart';
import '../utils/notification_service/notification_service.dart';
import 'environment_config.dart';

@pragma('vm:entry-point')
Future<void> _firebaseBackgroundHandler(RemoteMessage message) async {
  // Initialize Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Play custom sound
  if (message.notification?.title == "Visitor") {
    playCustomSoundForVisitor();
  }

  // Print message details for debugging
  log("Background message received: ${message.messageId}");
  log("Background message data: ${message.data}");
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
    await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform);
    FirebaseMessaging.onBackgroundMessage(_firebaseBackgroundHandler);
    initDependencyLocator();
    // await DeepLinkHandler.initDeepLinks();
    await DeepLinkHandler().init();
    await getIt.allReady();
  // ignore: empty_catches
  } catch (e) {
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
    // Initialize notification service only if not already initialized
    _notificationService.initialize(context);
    // Initialize network connectivity monitoring
    _networkService.initialize(context);
    // Get server token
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
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: const TextScaler.linear(1.0),
        ),
        child: child!,
      ),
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
        // Add this to remove padding at the bottom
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

  // Property to track if custom sound is playing
  bool isCustomSoundPlaying = false;
  Timer? _soundTimer;
  final AudioPlayer _audioPlayer = AudioPlayer();

  // Play custom sound for visitor notification
  Future<void> playCustomSoundForVisitor() async {
    if (isCustomSoundPlaying) {
      return;
    }

    isCustomSoundPlaying = true;

    try {
      // Start vibration
      if (await Vibration.hasVibrator() ?? false) {
        Vibration.vibrate(
            pattern: [500, 1000], repeat: 0); // Continuous vibration pattern
      }
      // Play custom sound
      await _audioPlayer.setAsset('assets/sounds/visitor_sound.mp3');
      await _audioPlayer.setLoopMode(LoopMode.all); // Loop the sound
      await _audioPlayer.play();

      // Set timer to stop sound after 30 seconds
      // ignore: prefer_const_constructors
      _soundTimer = Timer(Duration(seconds: 30), () {
        stopCustomSound();
      });

      LoggerService.log("Playing custom visitor sound for 30 seconds");
    } catch (e) {
      LoggerService.log("Error playing custom sound: $e");
      isCustomSoundPlaying = false;
      Vibration.cancel(); // Cancel vibration in case of error
    }
  }


// Stop the custom sound
  void stopCustomSound() {
    if (isCustomSoundPlaying) {
      _audioPlayer.stop();
      Vibration.cancel();
      _soundTimer?.cancel();
      _soundTimer = null;
      isCustomSoundPlaying = false;
      LoggerService.log("Custom sound stopped");
    }
  }
  // Call this method when app is closed or visitor is handled
  void dispose() {
    stopCustomSound();
    _audioPlayer.dispose();
  }
