import 'dart:io';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import 'package:office_book_app/utils/navigation/route_manager.dart';
import 'package:go_router/go_router.dart';

import '../../environment_config/app_loader.dart';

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
      print('NotificationService already initialized, skipping initialization');
      return;
    }

    // Initialize the service
    await requestNotificationPermission();
    await getDeviceToken();
    firebaseInit(context);
    setupInteractMessage(context);
    _isInitialized = true;
    print('NotificationService initialized successfully');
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
        print('user granted permission');
      }
    } else if (settings.authorizationStatus ==
        AuthorizationStatus.provisional) {
      if (kDebugMode) {
        print('user granted provisional permission');
      }
    } else {
      //appsetting.AppSettings.openNotificationSettings();
      if (kDebugMode) {
        print('user denied permission');
      }
    }
  }

  //Fetch FCM Token
  Future<String?> getDeviceToken() async {
    // Request permission
    NotificationSettings settings = await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    // Ensure permissions are granted
    if (settings.authorizationStatus != AuthorizationStatus.authorized) {
      print("User denied notifications permission.");
      return null;
    }

    // Retrieve FCM token
    String? token = await messaging.getToken();
    if (token == null) {
      print("FCM Token is null.");
      return null;
    }

    print("FCM Token => $token");
    return token;
  }

  //function to initialise flutter local notification plugin to show notifications for android when app is active
  void initLocalNotifications(
      BuildContext context, RemoteMessage message) async {
    var androidInitializationSettings =
        const AndroidInitializationSettings('@mipmap/launcher_icon');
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
      RemoteNotification? notification = message.notification;
      AndroidNotification? android = message.notification!.android;
   
      if (kDebugMode) {
        print("notifications title:${notification!.title}");
        print("notifications body:${notification.body}");
        print('count:${android?.count}');
        print('data:${message.data.toString()}');
      }
      // Play custom sound
      if (message.notification?.title == "Visitor") {
        playCustomSoundForVisitor();
      }
      if (Platform.isIOS) {
        forgroundMessage();
      }

      if (Platform.isAndroid) {
        initLocalNotifications(context, message);
        showNotification(message);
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
  //   print(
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
  //         //       print("Visitor ID is null or invalid.");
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
  //         print("Navigator context is null. Unable to navigate.");
  //       }
  //     }
  //   });
  // }
  Future<void> handleMessage(
  BuildContext context,
  RemoteMessage message,
) async {
  stopCustomSound();
  print(
      "Navigating to appointments screen. Hit here to handle the message. Message data: ${message.data}");
  
  // Extract title and visitorId
  String? title = message.notification?.title;
  String? visitorId = message.data['visitorId'];
  
  print("Title: $title, VisitorId: $visitorId"); // Debug print
  
  await Future.delayed(Duration.zero, () {
    if (title != null) {
      switch (title) {
        case 'Splash':
          LocalStorageKeyStrings.appNavKey.currentContext
              ?.push(AppRouter.splash);
          break;
        case 'Visitor':
          if (visitorId != null && visitorId.isNotEmpty) {
            print("Navigating to visitor approval with ID: $visitorId"); // Debug print
            LocalStorageKeyStrings.appNavKey.currentContext
                ?.push("${AppRouter.visiterApprovelScreen}/$visitorId");
          } else {
            if (kDebugMode) {
              print("Visitor ID is null or invalid.");
            }
          }
          break;
        default:
          LocalStorageKeyStrings.appNavKey.currentContext
              ?.push(AppRouter.defaultLocation);
          break;
      }
    } else {
      if (kDebugMode) {
        print("Title is null. Unable to navigate properly.");
      }
    }
  });
}
}
