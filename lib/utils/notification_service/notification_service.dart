// ignore_for_file: use_build_context_synchronously

import 'dart:io';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

import '../../features/bottom_nav_bar/bottom_nav_bar_controller.dart';
import '../constants/local_storage_key_strings.dart';
import '../logger_service.dart';
import '../navigation/app_routes.dart';

import '../navigation/route_manager.dart';
import 'toaster_web_notification_toaster.dart';


class NotificationService {
  // Singleton instance
  static final NotificationService _instance = NotificationService._internal();

  // Factory constructor to return the same instance
  factory NotificationService() {
    return _instance;
  }

  // Private constructor
  NotificationService._internal();

  // Flag to track if service is initialized
  bool _isInitialized = false;

  //initialising firebase message plugin
  final FirebaseMessaging messaging = FirebaseMessaging.instance;
  //initialising firebase message plugin
  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  // Initialize the service only once
  Future<void> initialize(BuildContext context) async {
    if (_isInitialized) {
      LoggerService.log('NotificationService already initialized, skipping initialization');
      return;
    }

    // Initialize the service
    await requestNotificationPermission();
    await getDeviceToken();
    firebaseInit(context);
    setupInteractMessage(context);
    _isInitialized = true;
    LoggerService.log('NotificationService initialized successfully');
  }

  // Check if service is initialized
  bool get isInitialized => _isInitialized;

  //send notification request
  Future<void> requestNotificationPermission() async {
    NotificationSettings settings = await messaging.requestPermission(
      alert: true,
      announcement: true,
      badge: true,
      carPlay: true,
      criticalAlert: true,
      provisional: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      if (kDebugMode) {
        LoggerService.log('user granted permission');
      }
    } else if (settings.authorizationStatus ==
        AuthorizationStatus.provisional) {
      if (kDebugMode) {
        LoggerService.log('user granted provisional permission');
      }
    } else {
      //appsetting.AppSettings.openNotificationSettings();
      if (kDebugMode) {
        LoggerService.log('user denied permission');
      }
    }
  }

  //Fetch FCM Token
  Future<String?> getDeviceToken() async {
    NotificationSettings settings = await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus != AuthorizationStatus.authorized) {
      LoggerService.log("User denied notifications permission.");
      return null;
    }

    String? token;
    if (kIsWeb) {
      token = await messaging.getToken(
        vapidKey:
            "BH73M1PiGUn3PhZeNScELKI80zAM4_j6KIjax1phAoa3cjC6a3f86Ev4qQ4GmiRbdqtPehFN5yb8IvT7kBTTrg8", // required for web
      );
    } else {
      token = await messaging.getToken();
    }

    if (token == null) {
      LoggerService.log("FCM Token is null.");
      return null;
    }

    LoggerService.log("FCM Token => $token");
    return token;
  }

  //function to initialise flutter local notification plugin to show notifications for android when app is active
  void initLocalNotifications(
      BuildContext context, RemoteMessage message) async {
    // var androidInitializationSettings =
    //     const AndroidInitializationSettings('@mipmap/launcher_icon');
    var androidInitializationSettings = const AndroidInitializationSettings(
        '@mipmap/ic_launcher'); // Changed from launcher_icon

    var iosInitializationSettings = const DarwinInitializationSettings();

    var initializationSetting = InitializationSettings(
        android: androidInitializationSettings, iOS: iosInitializationSettings);

    await _flutterLocalNotificationsPlugin.initialize(initializationSetting,
        onDidReceiveNotificationResponse: (payload) {
      // handle interaction when app is active for android
      handleMessage(context, message);
    });
  }

  void firebaseInit(BuildContext context) {
    FirebaseMessaging.onMessage.listen((message) {
      if (kIsWeb) {
        String? title = message.notification?.title ?? message.data['title'];
        String? body = message.notification?.body ?? message.data['body'];
        final context = LocalStorageKeyStrings.appNavKey.currentContext;
        WebToastNotificationService.showNotificationToast(
          title: title!,
          body: body!,
          iconUrl: '/icons/Icon-192.png',
          duration: const Duration(seconds: 6),
          onTap: () {
            handleMessage(context!, message);
          },
          onClose: () {
            LoggerService.log("Web notification closed");
          },
        );
      } else {
        RemoteNotification? notification = message.notification;

        if (Platform.isIOS) {
          forgroundMessage();
        }
        if (Platform.isAndroid) {
          initLocalNotifications(context, message);
          showNotification(message);
        }
      }
    });
  }

  //handle tap on notification when app is in background or terminated
  Future<void> setupInteractMessage(BuildContext context) async {
    //when app ins background
    FirebaseMessaging.onMessageOpenedApp.listen((event) {
      handleMessage(context, event);
    });
    // Handle terminated state
    FirebaseMessaging.instance
        .getInitialMessage()
        .then((RemoteMessage? message) {
      if (message != null && message.data.isNotEmpty) {
        handleMessage(context, message);
      }
    });
  }

  // function to show visible notification when app is active
  Future<void> showNotification(RemoteMessage message) async {
    AndroidNotificationChannel channel = AndroidNotificationChannel(
      message.notification!.android!.channelId.toString(),
      message.notification!.android!.channelId.toString(),
      importance: Importance.max,
      showBadge: true,
      playSound: true,
      // sound: const RawResourceAndroidNotificationSound('jetsons_doorbell'),
    );

    AndroidNotificationDetails androidNotificationDetails =
        AndroidNotificationDetails(
            channel.id.toString(), channel.name.toString(),
            channelDescription: 'your channel description',
            importance: Importance.high,
            priority: Priority.high,
            playSound: true,
            ticker: 'ticker',
            sound: channel.sound
            //     sound: RawResourceAndroidNotificationSound('jetsons_doorbell')
            //  icon: largeIconPath
            );

    const DarwinNotificationDetails darwinNotificationDetails =
        DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    NotificationDetails notificationDetails = NotificationDetails(
        android: androidNotificationDetails, iOS: darwinNotificationDetails);

    Future.delayed(Duration.zero, () {
      _flutterLocalNotificationsPlugin.show(
        0,
        message.notification!.title.toString(),
        message.notification!.body.toString(),
        notificationDetails,
        payload: 'my_data',
      );
    });
  }

  Future forgroundMessage() async {
    await FirebaseMessaging.instance
        .setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );
  }

  // Future<void> handleMessage(
  //   BuildContext context,
  //   RemoteMessage message,
  // ) async {
  //   stopCustomSound();
  //   LoggerService.log(
  //       "Navigating to appointments screen. Hit here to handle the message. Message data: ${message.data}");
  //   // Extract title and visitorId (only if it exists in the data)
  //   String? title = message.notification?.title;
  //   String visitorId = title == 'Visitor' ? message.data['visitorId'] : null;
  //   await Future.delayed(Duration.zero, () {
  //     if (title != null) {
  //       switch (title) {
  //         case 'Splash':
  //           LocalStorageKeyStrings.appNavKey.currentContext
  //               ?.push(AppRouter.splash);
  //           break;
  //         case 'Visitor':
  //           LocalStorageKeyStrings.appNavKey.currentContext
  //               ?.push("${AppRouter.visiterApprovelScreen}/$visitorId");
  //         // case 'Visitor':
  //         //   if (visitorId != null) {
  //         //     navigatorContext.go(
  //         //       Routes.visitorRequest,
  //         //       extra: {"visitorId": visitorId},
  //         //     );
  //         //   } else {
  //         //     if (kDebugMode) {
  //         //       LoggerService.log("Visitor ID is null or invalid.");
  //         //     }
  //         //   }
  //         //   break;
  //         // case 'Attendance':
  //         //   navigatorContext.go(Routes.bottomScreen);
  //         //   break;
  //         // case 'Regularization Request':
  //         //   navigatorContext.go(Routes.attendanceRequest);
  //         //   break;
  //         // case 'Task':
  //         //   navigatorContext.go(Routes.bottomScreen);
  //         //   _bottomnavbar.changeTabIndex(2);
  //         //   break;
  //         // case 'Leave Request':
  //         //   navigatorContext.go(Routes.leaveaprovalScreen);
  //         //   break;
  //         // case 'Leave Status':
  //         //   navigatorContext.go(Routes.bottomScreen);
  //         //   _bottomnavbar.changeTabIndex(1);
  //         //   break;
  //         default:
  //           LocalStorageKeyStrings.appNavKey.currentContext
  //               ?.push(AppRouter.defaultLocation);
  //           break;
  //       }
  //     } else {
  //       if (kDebugMode) {
  //         LoggerService.log("Navigator context is null. Unable to navigate.");
  //       }
  //     }
  //   });
  // }
  Future<void> handleMessage(
    BuildContext context,
    RemoteMessage message,
  ) async {
    // stopCustomSound();
    LoggerService.log(
        "Handling notification message. Message data: ${message.data}");

    // We will use AppRouter.router directly to avoid "No GoRouter found in context" errors
    // but we still log if the context might be available for other purposes.
    final navContext = context ?? LocalStorageKeyStrings.appNavKey.currentContext;
    if (navContext == null) {
      LoggerService.log("Note: Navigator context is null, but we will attempt to use global router.");
    }

    // Extract title from notification or data payload
    String? title = message.notification?.title ?? message.data['title'];
    
    // Support for direct route string in data
    String? customRoute = message.data['route'] ?? message.data['screen'];
    String? leaveRequestId =
        message.data['leave_request_id'];

    await Future.delayed(Duration.zero, () {
      // If a custom route is provided in data, prioritize it
      // if (customRoute != null && customRoute.isNotEmpty) {
      //   String route = customRoute.toString().trim();
      //   // Ensure route starts with / if it's meant to be an absolute path
      //   if (!route.startsWith('/') && !route.contains('://')) {
      //     route = '/$route';
      //   }
      //   LoggerService.log("Navigating to custom route: $route");
      //   AppRouter.router.push(route);
      //   return;
      // }

      if (customRoute != null) {
        final bottomNavController = Get.find<BottomNavBarController>();
        switch (customRoute) {
          case AppRoutes.splash:
            navContext?.push(AppRoutes.splash);
            break;
          case "leave-details-screen":
            bottomNavController.navigateToTabByRoute(AppRoutes.leave);
            break;
          case "compensatory-off-details-screen":
            bottomNavController.navigateToTabByRoute(AppRoutes.leave);
            break;
          case "leave-requests":
            if (leaveRequestId != null) {
              AppRouter.router.push(
                '/leave-workflow',
                extra: leaveRequestId,
              );
            }
            break;
          case AppRoutes.leaveApplyScreen:
            bottomNavController.navigateToTabByRoute(AppRoutes.leaveApplyScreen);
            break;

          case AppRoutes.leaveTypeScreen:
            bottomNavController.navigateToTabByRoute(AppRoutes.leaveTypeScreen);
            break;

          case "dashboard-screen":
            bottomNavController.navigateToTabByRoute(AppRoutes.dashboardScreen);
            break;
          case "regularization-request-screen":
            navContext?.push(AppRoutes.regularizationRequestScreen);
            break;
          case "compensatory-off-request-screen":
            navContext?.push(AppRoutes.regularizationRequestScreen);
            break;
          case "certificate-screen":
            bottomNavController.navigateToTabByRoute(AppRoutes.certificateScreen);
            break;
          case "payment-screen":
            bottomNavController.navigateToTabByRoute(AppRoutes.feesPaymentScreen);
            break;
          case AppRoutes.accountDeleteScreen:
            navContext?.push(AppRoutes.accountDeleteScreen);
            break;
          case "libarary-screen":
            bottomNavController.navigateToTabByRoute(AppRoutes.libraryScreen);
            break;
          case "gatepass-screen":
            bottomNavController.navigateToTabByRoute(AppRoutes.gatePassScreen);
            break;
          case "gatepass-reaquest-screen":
            navContext?.push(AppRoutes.gatepassRequestScreen);
            break;
          case AppRoutes.currentTripScreen:
            navContext?.push(AppRoutes.currentTripScreen);
            break;
          case AppRoutes.recentTripScreen:
            navContext?.push(AppRoutes.recentTripScreen);
            break;
          case "trip-main-screen":
            bottomNavController.navigateToTabByRoute(AppRoutes.tripMainScreen);
            break;
          case "document-screen":
            bottomNavController.navigateToTabByRoute(AppRoutes.documentScreen);
            break;
          case "hostel-fess-screen":
            bottomNavController.navigateToTabByRoute(AppRoutes.hostelFess);
            break;
          case AppRoutes.hostelFeesDetailsScreen:
            bottomNavController.navigateToTabByRoute(AppRoutes.hostelFeesDetailsScreen);
            break;
          case "fees-details-screen":
            bottomNavController.navigateToTabByRoute(AppRoutes.feesDetailsScreen);
            break;
          case "assignment-details-screen":
          // Navigate to assignment screen tab Id 
            bottomNavController.navigateToTabByRoute(AppRoutes.assigmentScreen);
            break;
          case AppRoutes.noticeBoardScreen:
            bottomNavController.navigateToTabByRoute(AppRoutes.noticeBoardScreen);
            break;
          case AppRoutes.forgotPasswordScreen:
            navContext?.push(AppRoutes.forgotPasswordScreen);
            break;
          case AppRoutes.syllabusScreen:
            bottomNavController.navigateToTabByRoute(AppRoutes.syllabusScreen);
            break;
          case AppRoutes.timeTableScreen:
            bottomNavController.navigateToTabByRoute(AppRoutes.timeTableScreen);
            break;
          case AppRoutes.assetManagmentScreen:
            bottomNavController.navigateToTabByRoute(AppRoutes.assetManagmentScreen);
            break;

          case AppRoutes.assignAssetScreen:
            navContext?.push(AppRoutes.assignAssetScreen);
            break;

          case AppRoutes.addAssetRequiestScreen:
            navContext?.push(AppRoutes.addAssetRequiestScreen);
            break;

          case AppRoutes.addAllocationScreen:
            navContext?.push(AppRoutes.addAllocationScreen);
            break;

          case AppRoutes.addCheckoutScreen:
            navContext?.push(AppRoutes.addCheckoutScreen);
            break;

          case AppRoutes.holidayCalendarScreen:
            navContext?.push(AppRoutes.holidayCalendarScreen);
            break;

          case AppRoutes.payrollScreen:
            bottomNavController.navigateToTabByRoute(AppRoutes.payrollScreen);
            break;
          case "trip-details-screen":
            bottomNavController.navigateToTabByRoute(AppRoutes.tripDetailsScreen);
            break;
          case AppRoutes.checkoutDetailsScreen:
            navContext?.push(AppRoutes.checkoutDetailsScreen);
            break;

          case AppRoutes.assetRequestDetailsScreen:
            navContext?.push(AppRoutes.assetRequestDetailsScreen);
            break;

          case AppRoutes.assetRequestDetailWithTabsScreen:
            navContext?.push(AppRoutes.assetRequestDetailWithTabsScreen);
            break;
          case AppRoutes.hostelAttendanceScreen:
            bottomNavController.navigateToTabByRoute(AppRoutes.hostelAttendanceScreen);
            break;
          case AppRoutes.hostelAttendanceDetailScreen:
            bottomNavController.navigateToTabByRoute(AppRoutes.hostelAttendanceDetailScreen);
            break;

          default:
            LoggerService.log("No specific route found for title: $title. Navigating to default.");
            navContext?.push(AppRoutes.defaultLocation);
            break;
        }

      } else {
        if (kDebugMode) {
          LoggerService.log("Title and Route are null. Unable to navigate properly.");
        }
      }
    });
  }
}


