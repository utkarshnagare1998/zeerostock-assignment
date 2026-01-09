// ignore_for_file: use_build_context_synchronously

import 'dart:io';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:go_router/go_router.dart';

import '../constants/local_storage_key_strings.dart';
import '../logger_service.dart';
import '../navigation/app_routes.dart';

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
        "Navigating to appointments screen. Hit here to handle the message. Message data: ${message.data}");

    // Extract title and visitorId
    String? title = message.notification?.title;

    String? splashId = message.data['splashId'];
    String? loginId = message.data['loginId'];
    String? loginFieldsId = message.data['loginFieldsId'];
    String? firstScreenId = message.data['firstScreenId'];
    String? groupId = message.data['groupId'];
    String? leaveId = message.data['leaveId']; //
    String? leaveRequestId = message.data['leaveRequestId'];
    String? leaveApplyScreenId = message.data['leaveApplyScreenId'];
    String? leaveTypeId = message.data['leaveTypeId']; //
    String? dashboardScreenId = message.data['dashboardScreenId'];
    String? regularizationRequestScreenId =
        message.data['regularizationRequestScreenId'];
    String? profileScreenId = message.data['profileScreenId'];
    String? feesDetailsScreenId = message.data['feesDetailsScreenId'];
    String? editProfileScreenId = message.data['editProfileScreenId'];
    String? feesDetailsComponentsScreenId =
        message.data['feesDetailsComponentsScreenId'];
    String? certificateScreenId = message.data['certificateScreenId'];
    String? feesComponentsScreenId = message.data['feesComponentsScreenId'];
    String? feesPaymentScreenId = message.data['feesPaymentScreenId'];
    String? accountDeleteScreenId = message.data['accountDeleteScreenId'];
    String? libraryScreenId = message.data['libraryScreenId'];
    String? gatePassScreenId = message.data['gatePassScreenId'];
    String? crateGatePassScreenId = message.data['crateGatePassScreenId'];
    String? gatepassRequestScreenId = message.data['gatepassRequestScreenId'];
    String? permissioinDeniedScreenId =
        message.data['permissioinDeniedScreenId'];
    String? currentTripScreenId = message.data['currentTripScreenId'];
    String? recentTripScreenId = message.data['recentTripScreenId'];
    String? tripMainScreenId = message.data['tripMainScreenId'];
    String? documentScreenId = message.data['documentScreenId'];
    String? hostelFessId = message.data['hostelFessId'];
    String? hostelFeesDetailsScreenId =
        message.data['hostelFeesDetailsScreenId'];
    String? assigmentScreenId = message.data['assigmentScreenId'];
    String? noticeBoardScreenId = message.data['noticeBoardScreenId'];
    String? forgotPasswordScreenId = message.data['forgotPasswordScreenId'];
    String? syllabusScreenId = message.data['syllabusScreenId'];
    String? timeTableScreenId = message.data['timeTableScreenId'];
    String? assetManagmentScreenId = message.data['assetManagmentScreenId'];
    String? assignAssetScreenId = message.data['assignAssetScreenId'];
    String? addAssetRequiestScreenId = message.data['addAssetRequiestScreenId'];
    String? addAllocationScreenId = message.data['addAllocationScreenId'];
    String? addCheckoutScreenId = message.data['addCheckoutScreenId'];
    String? holidayCalendarScreenId = message.data['holidayCalendarScreenId'];
    String? payrollScreenId = message.data['payrollScreenId'];
    String? tripDetailsScreenId = message.data['tripDetailsScreenId'];
    String? checkoutDetailsScreenId = message.data['checkoutDetailsScreenId'];
    String? assetRequestDetailsScreenId =
        message.data['assetRequestDetailsScreenId'];
    String? assetRequestDetailWithTabsScreenId =
        message.data['assetRequestDetailWithTabsScreenId'];
    String? hostelAttendanceScreenId = message.data['hostelAttendanceScreenId'];
    String? notificationScreenId = message.data['notificationScreenId'];
    String? scannerScreenId = message.data['scannerScreenId'];
    String? scannerDataShowScreenId = message.data['scannerDataShowScreenId'];
    String? hostelAttendanceDetailScreenId = message.data['hostelAttendanceDetailScreenId'];

    await Future.delayed(Duration.zero, () {
      if (title != null) {
        switch (title) {
          case AppRoutes.splash:
            LocalStorageKeyStrings.appNavKey.currentContext
                ?.push(AppRoutes.splash);
            break;
          case AppRoutes.leave:
            if (leaveId != null && leaveId.isNotEmpty) {
              LoggerService.log(
                  "Navigating to leave approval with ID: $leaveId");
              LocalStorageKeyStrings.appNavKey.currentContext
                  ?.push("${AppRoutes.leave}/$leaveId");
            } else {
              if (kDebugMode) {
                LoggerService.log("Leave ID is null or invalid.");
              }
            }
            break;
          case AppRoutes.leaveRequest:
            if (leaveRequestId != null && leaveRequestId.isNotEmpty) {
              LoggerService.log(
                  "Navigating to leave request with ID: $leaveRequestId");
              LocalStorageKeyStrings.appNavKey.currentContext
                  ?.push("${AppRoutes.leaveRequest}/$leaveRequestId");
            } else {
              if (kDebugMode) {
                LoggerService.log("Leave Request ID is null or invalid.");
              }
            }
          case AppRoutes.leaveApplyScreen:
            if (leaveApplyScreenId != null && leaveApplyScreenId.isNotEmpty) {
              LoggerService.log(
                  "Navigating to leave apply screen with ID: $leaveApplyScreenId");
              LocalStorageKeyStrings.appNavKey.currentContext
                  ?.push("${AppRoutes.leaveApplyScreen}/$leaveApplyScreenId");
            } else {
              if (kDebugMode) {
                LoggerService.log("Leave Apply Screen ID is null or invalid.");
              }
            }
          case AppRoutes.leaveTypeScreen:
            if (leaveTypeId != null && leaveTypeId.isNotEmpty) {
              LoggerService.log(
                  "Navigating to leave type screen with ID: $leaveTypeId");
              LocalStorageKeyStrings.appNavKey.currentContext
                  ?.push("${AppRoutes.leaveTypeScreen}/$leaveTypeId");
            } else {
              if (kDebugMode) {
                LoggerService.log("Leave Type ID is null or invalid.");
              }
            }
          case AppRoutes.login:
            if (loginId != null && loginId.isNotEmpty) {
              LoggerService.log("Navigating to login screen with ID: $loginId");
              LocalStorageKeyStrings.appNavKey.currentContext
                  ?.push("${AppRoutes.login}/$loginId");
            } else {
              if (kDebugMode) {
                LoggerService.log("Login ID is null or invalid.");
              }
            }
          case AppRoutes.loginFields:
            if (loginFieldsId != null && loginFieldsId.isNotEmpty) {
              LoggerService.log(
                  "Navigating to login fields screen with ID: $loginFieldsId");
              LocalStorageKeyStrings.appNavKey.currentContext
                  ?.push("${AppRoutes.loginFields}/$loginFieldsId");
            } else {
              if (kDebugMode) {
                LoggerService.log("Login Fields ID is null or invalid.");
              }
            }
          case AppRoutes.firstScreen:
            if (firstScreenId != null && firstScreenId.isNotEmpty) {
              LoggerService.log(
                  "Navigating to first screen with ID: $firstScreenId");
              LocalStorageKeyStrings.appNavKey.currentContext
                  ?.push("${AppRoutes.firstScreen}/$firstScreenId");
            } else {
              if (kDebugMode) {
                LoggerService.log("First Screen ID is null or invalid.");
              }
            }
          case AppRoutes.group:
            if (groupId != null && groupId.isNotEmpty) {
              LoggerService.log("Navigating to group screen with ID: $groupId");
              LocalStorageKeyStrings.appNavKey.currentContext
                  ?.push("${AppRoutes.group}/$groupId");
            } else {
              if (kDebugMode) {
                LoggerService.log("Group ID is null or invalid.");
              }
            }

          case AppRoutes.dashboardScreen:
            if (dashboardScreenId != null && dashboardScreenId.isNotEmpty) {
              LoggerService.log(
                  "Navigating to dashboard screen with ID: $dashboardScreenId");
              LocalStorageKeyStrings.appNavKey.currentContext
                  ?.push("${AppRoutes.dashboardScreen}/$dashboardScreenId");
            } else {
              if (kDebugMode) {
                LoggerService.log("Dashboard Screen ID is null or invalid.");
              }
            }

          case AppRoutes.regularizationRequestScreen:
            if (regularizationRequestScreenId != null &&
                regularizationRequestScreenId.isNotEmpty) {
              LoggerService.log(
                  "Navigating to regularization request screen with ID: $regularizationRequestScreenId");
              LocalStorageKeyStrings.appNavKey.currentContext?.push(
                  "${AppRoutes.regularizationRequestScreen}/$regularizationRequestScreenId");
            } else {
              if (kDebugMode) {
                LoggerService.log(
                    "Regularization Request Screen ID is null or invalid.");
              }
            }

          case AppRoutes.profileScreen:
            if (profileScreenId != null && profileScreenId.isNotEmpty) {
              LoggerService.log(
                  "Navigating to profile screen with ID: $profileScreenId");
              LocalStorageKeyStrings.appNavKey.currentContext
                  ?.push("${AppRoutes.profileScreen}/$profileScreenId");
            } else {
              if (kDebugMode) {
                LoggerService.log("Profile Screen ID is null or invalid.");
              }
            }
          case AppRoutes.feesDetailsScreen:
            if (feesDetailsScreenId != null && feesDetailsScreenId.isNotEmpty) {
              LoggerService.log(
                  "Navigating to fees details screen with ID: $feesDetailsScreenId");
              LocalStorageKeyStrings.appNavKey.currentContext
                  ?.push("${AppRoutes.feesDetailsScreen}/$feesDetailsScreenId");
            } else {
              if (kDebugMode) {
                LoggerService.log("Fees Details Screen ID is null or invalid.");
              }
            }
          case AppRoutes.editProfileScreen:
            if (editProfileScreenId != null && editProfileScreenId.isNotEmpty) {
              LoggerService.log(
                  "Navigating to edit profile screen with ID: $editProfileScreenId");
              LocalStorageKeyStrings.appNavKey.currentContext
                  ?.push("${AppRoutes.editProfileScreen}/$editProfileScreenId");
            } else {
              if (kDebugMode) {
                LoggerService.log("Edit Profile Screen ID is null or invalid.");
              }
            }
          case AppRoutes.feesDetailsComponentsScreen:
            if (feesDetailsComponentsScreenId != null &&
                feesDetailsComponentsScreenId.isNotEmpty) {
              LoggerService.log(
                  "Navigating to fees details components screen with ID: $feesDetailsComponentsScreenId");
              LocalStorageKeyStrings.appNavKey.currentContext?.push(
                  "${AppRoutes.feesDetailsComponentsScreen}/$feesDetailsComponentsScreenId");
            } else {
              if (kDebugMode) {
                LoggerService.log(
                    "Fees Details Components Screen ID is null or invalid.");
              }
            }
          case AppRoutes.certificateScreen:
            if (certificateScreenId != null && certificateScreenId.isNotEmpty) {
              LoggerService.log(
                  "Navigating to certificate screen with ID: $certificateScreenId");
              LocalStorageKeyStrings.appNavKey.currentContext
                  ?.push("${AppRoutes.certificateScreen}/$certificateScreenId");
            } else {
              if (kDebugMode) {
                LoggerService.log("Certificate Screen ID is null or invalid.");
              }
            }
          case AppRoutes.feesComponentsScreen:
            if (feesComponentsScreenId != null &&
                feesComponentsScreenId.isNotEmpty) {
              LoggerService.log(
                  "Navigating to fees components screen with ID: $feesComponentsScreenId");
              LocalStorageKeyStrings.appNavKey.currentContext?.push(
                  "${AppRoutes.feesComponentsScreen}/$feesComponentsScreenId");
            } else {
              if (kDebugMode) {
                LoggerService.log(
                    "Fees Components Screen ID is null or invalid.");
              }
            }

          case AppRoutes.feesPaymentScreen:
            if (feesPaymentScreenId != null && feesPaymentScreenId.isNotEmpty) {
              LoggerService.log(
                  "Navigating to fees payment screen with ID: $feesPaymentScreenId");
              LocalStorageKeyStrings.appNavKey.currentContext
                  ?.push("${AppRoutes.feesPaymentScreen}/$feesPaymentScreenId");
            } else {
              if (kDebugMode) {
                LoggerService.log("Fees Payment Screen ID is null or invalid.");
              }
            }
          case AppRoutes.accountDeleteScreen:
            if (accountDeleteScreenId != null &&
                accountDeleteScreenId.isNotEmpty) {
              LoggerService.log(
                  "Navigating to account delete screen with ID: $accountDeleteScreenId");
              LocalStorageKeyStrings.appNavKey.currentContext?.push(
                  "${AppRoutes.accountDeleteScreen}/$accountDeleteScreenId");
            } else {
              if (kDebugMode) {
                LoggerService.log(
                    "Account Delete Screen ID is null or invalid.");
              }
            }
          case AppRoutes.libraryScreen:
            if (libraryScreenId != null && libraryScreenId.isNotEmpty) {
              LoggerService.log(
                  "Navigating to library screen with ID: $libraryScreenId");
              LocalStorageKeyStrings.appNavKey.currentContext
                  ?.push("${AppRoutes.libraryScreen}/$libraryScreenId");
            } else {
              if (kDebugMode) {
                LoggerService.log("Library Screen ID is null or invalid.");
              }
            }
          case AppRoutes.gatePassScreen:
            if (gatePassScreenId != null && gatePassScreenId.isNotEmpty) {
              LoggerService.log(
                  "Navigating to gate pass screen with ID: $gatePassScreenId");
              LocalStorageKeyStrings.appNavKey.currentContext
                  ?.push("${AppRoutes.gatePassScreen}/$gatePassScreenId");
            } else {
              if (kDebugMode) {
                LoggerService.log("Gate Pass Screen ID is null or invalid.");
              }
            }
          case AppRoutes.crateGatePassScreen:
            if (crateGatePassScreenId != null &&
                crateGatePassScreenId.isNotEmpty) {
              LoggerService.log(
                  "Navigating to crate gate pass screen with ID: $crateGatePassScreenId");
              LocalStorageKeyStrings.appNavKey.currentContext?.push(
                  "${AppRoutes.crateGatePassScreen}/$crateGatePassScreenId");
            } else {
              if (kDebugMode) {
                LoggerService.log(
                    "Crate Gate Pass Screen ID is null or invalid.");
              }
            }
          case AppRoutes.gatepassRequestScreen:
            if (gatepassRequestScreenId != null &&
                gatepassRequestScreenId.isNotEmpty) {
              LoggerService.log(
                  "Navigating to gatepass request screen with ID: $gatepassRequestScreenId");
              LocalStorageKeyStrings.appNavKey.currentContext?.push(
                  "${AppRoutes.gatepassRequestScreen}/$gatepassRequestScreenId");
            } else {
              if (kDebugMode) {
                LoggerService.log(
                    "Gatepass Request Screen ID is null or invalid.");
              }
            }
          case AppRoutes.permissioinDeniedScreen:
            if (permissioinDeniedScreenId != null &&
                permissioinDeniedScreenId.isNotEmpty) {
              LoggerService.log(
                  "Navigating to permission denied screen with ID: $permissioinDeniedScreenId");
              LocalStorageKeyStrings.appNavKey.currentContext?.push(
                  "${AppRoutes.permissioinDeniedScreen}/$permissioinDeniedScreenId");
            } else {
              if (kDebugMode) {
                LoggerService.log(
                    "Permission Denied Screen ID is null or invalid.");
              }
            }
          case AppRoutes.currentTripScreen:
            if (currentTripScreenId != null && currentTripScreenId.isNotEmpty) {
              LoggerService.log(
                  "Navigating to current trip screen with ID: $currentTripScreenId");
              LocalStorageKeyStrings.appNavKey.currentContext
                  ?.push("${AppRoutes.currentTripScreen}/$currentTripScreenId");
            } else {
              if (kDebugMode) {
                LoggerService.log("Current Trip Screen ID is null or invalid.");
              }
            }
          case AppRoutes.recentTripScreen:
            if (recentTripScreenId != null && recentTripScreenId.isNotEmpty) {
              LoggerService.log(
                  "Navigating to recent trip screen with ID: $recentTripScreenId");
              LocalStorageKeyStrings.appNavKey.currentContext
                  ?.push("${AppRoutes.recentTripScreen}/$recentTripScreenId");
            } else {
              if (kDebugMode) {
                LoggerService.log("Recent Trip Screen ID is null or invalid.");
              }
            }
          case AppRoutes.tripMainScreen:
            if (tripMainScreenId != null && tripMainScreenId.isNotEmpty) {
              LoggerService.log(
                  "Navigating to trip main screen with ID: $tripMainScreenId");
              LocalStorageKeyStrings.appNavKey.currentContext
                  ?.push("${AppRoutes.tripMainScreen}/$tripMainScreenId");
            } else {
              if (kDebugMode) {
                LoggerService.log("Trip Main Screen ID is null or invalid.");
              }
            }
          case AppRoutes.documentScreen:
            if (documentScreenId != null && documentScreenId.isNotEmpty) {
              LoggerService.log(
                  "Navigating to document screen with ID: $documentScreenId");
              LocalStorageKeyStrings.appNavKey.currentContext
                  ?.push("${AppRoutes.documentScreen}/$documentScreenId");
            } else {
              if (kDebugMode) {
                LoggerService.log("Document Screen ID is null or invalid.");
              }
            }
          case AppRoutes.hostelFess:
            if (hostelFessId != null && hostelFessId.isNotEmpty) {
              LoggerService.log(
                  "Navigating to hostel fees screen with ID: $hostelFessId");
              LocalStorageKeyStrings.appNavKey.currentContext
                  ?.push("${AppRoutes.hostelFess}/$hostelFessId");
            } else {
              if (kDebugMode) {
                LoggerService.log("Hostel Fees  ID is null or invalid.");
              }
            }
          case AppRoutes.hostelFeesDetailsScreen:
            if (hostelFeesDetailsScreenId != null &&
                hostelFeesDetailsScreenId.isNotEmpty) {
              LoggerService.log(
                  "Navigating to hostel fees details screen with ID: $hostelFeesDetailsScreenId");
              LocalStorageKeyStrings.appNavKey.currentContext?.push(
                  "${AppRoutes.hostelFeesDetailsScreen}/$hostelFeesDetailsScreenId");
            } else {
              if (kDebugMode) {
                LoggerService.log(
                    "Hostel Fees Details Screen ID is null or invalid.");
              }
            }
          case AppRoutes.assigmentScreen:
            if (assigmentScreenId != null && assigmentScreenId.isNotEmpty) {
              LoggerService.log(
                  "Navigating to assignment screen with ID: $assigmentScreenId");
              LocalStorageKeyStrings.appNavKey.currentContext
                  ?.push("${AppRoutes.assigmentScreen}/$assigmentScreenId");
            } else {
              if (kDebugMode) {
                LoggerService.log("Assignment Screen ID is null or invalid.");
              }
            }
          case AppRoutes.noticeBoardScreen:
            if (noticeBoardScreenId != null && noticeBoardScreenId.isNotEmpty) {
              LoggerService.log(
                  "Navigating to notice board screen with ID: $noticeBoardScreenId");
              LocalStorageKeyStrings.appNavKey.currentContext
                  ?.push("${AppRoutes.noticeBoardScreen}/$noticeBoardScreenId");
            } else {
              if (kDebugMode) {
                LoggerService.log("Notice Board Screen ID is null or invalid.");
              }
            }
          case AppRoutes.forgotPasswordScreen:
            if (forgotPasswordScreenId != null &&
                forgotPasswordScreenId.isNotEmpty) {
              LoggerService.log(
                  "Navigating to forgot password screen with ID: $forgotPasswordScreenId");
              LocalStorageKeyStrings.appNavKey.currentContext?.push(
                  "${AppRoutes.forgotPasswordScreen}/$forgotPasswordScreenId");
            } else {
              if (kDebugMode) {
                LoggerService.log(
                    "Forgot Password Screen ID is null or invalid.");
              }
            }
          case AppRoutes.syllabusScreen:
            if (syllabusScreenId != null && syllabusScreenId.isNotEmpty) {
              LoggerService.log(
                  "Navigating to syllabus screen with ID: $syllabusScreenId");
              LocalStorageKeyStrings.appNavKey.currentContext
                  ?.push("${AppRoutes.syllabusScreen}/$syllabusScreenId");
            } else {
              if (kDebugMode) {
                LoggerService.log("Syllabus Screen ID is null or invalid.");
              }
            }
          case AppRoutes.timeTableScreen:
            if (timeTableScreenId != null && timeTableScreenId.isNotEmpty) {
              LoggerService.log(
                  "Navigating to time table screen with ID: $timeTableScreenId");
              LocalStorageKeyStrings.appNavKey.currentContext
                  ?.push("${AppRoutes.timeTableScreen}/$timeTableScreenId");
            } else {
              if (kDebugMode) {
                LoggerService.log("Time Table Screen ID is null or invalid.");
              }
            }
          case AppRoutes.assetManagmentScreen:
            if (assetManagmentScreenId != null &&
                assetManagmentScreenId.isNotEmpty) {
              LoggerService.log(
                  "Navigating to asset management screen with ID: $assetManagmentScreenId");
              LocalStorageKeyStrings.appNavKey.currentContext?.push(
                  "${AppRoutes.assetManagmentScreen}/$assetManagmentScreenId");
            } else {
              if (kDebugMode) {
                LoggerService.log(
                    "Asset Management Screen ID is null or invalid.");
              }
            }
          case AppRoutes.assignAssetScreen:
            if (assignAssetScreenId != null && assignAssetScreenId.isNotEmpty) {
              LoggerService.log(
                  "Navigating to assign asset screen with ID: $assignAssetScreenId");
              LocalStorageKeyStrings.appNavKey.currentContext
                  ?.push("${AppRoutes.assignAssetScreen}/$assignAssetScreenId");
            } else {
              if (kDebugMode) {
                LoggerService.log("Assign Asset Screen ID is null or invalid.");
              }
            }
          case AppRoutes.addAssetRequiestScreen:
            if (addAssetRequiestScreenId != null &&
                addAssetRequiestScreenId.isNotEmpty) {
              LoggerService.log(
                  "Navigating to add asset request screen with ID: $addAssetRequiestScreenId");
              LocalStorageKeyStrings.appNavKey.currentContext?.push(
                  "${AppRoutes.addAssetRequiestScreen}/$addAssetRequiestScreenId");
            } else {
              if (kDebugMode) {
                LoggerService.log(
                    "Add Asset Request Screen ID is null or invalid.");
              }
            }
          case AppRoutes.addAllocationScreen:
            if (addAllocationScreenId != null &&
                addAllocationScreenId.isNotEmpty) {
              LoggerService.log(
                  "Navigating to add allocation screen with ID: $addAllocationScreenId");
              LocalStorageKeyStrings.appNavKey.currentContext?.push(
                  "${AppRoutes.addAllocationScreen}/$addAllocationScreenId");
            } else {
              if (kDebugMode) {
                LoggerService.log(
                    "Add Allocation Screen ID is null or invalid.");
              }
            }
          case AppRoutes.addCheckoutScreen:
            if (addCheckoutScreenId != null && addCheckoutScreenId.isNotEmpty) {
              LoggerService.log(
                  "Navigating to add checkout screen with ID: $addCheckoutScreenId");
              LocalStorageKeyStrings.appNavKey.currentContext
                  ?.push("${AppRoutes.addCheckoutScreen}/$addCheckoutScreenId");
            } else {
              if (kDebugMode) {
                LoggerService.log("Add Checkout Screen ID is null or invalid.");
              }
            }
          case AppRoutes.holidayCalendarScreen:
            if (holidayCalendarScreenId != null &&
                holidayCalendarScreenId.isNotEmpty) {
              LoggerService.log(
                  "Navigating to holiday calendar screen with ID: $holidayCalendarScreenId");
              LocalStorageKeyStrings.appNavKey.currentContext?.push(
                  "${AppRoutes.holidayCalendarScreen}/$holidayCalendarScreenId");
            } else {
              if (kDebugMode) {
                LoggerService.log(
                    "Holiday Calendar Screen ID is null or invalid.");
              }
            }
          case AppRoutes.payrollScreen:
            if (payrollScreenId != null && payrollScreenId.isNotEmpty) {
              LoggerService.log(
                  "Navigating to payroll screen with ID: $payrollScreenId");
              LocalStorageKeyStrings.appNavKey.currentContext
                  ?.push("${AppRoutes.payrollScreen}/$payrollScreenId");
            } else {
              if (kDebugMode) {
                LoggerService.log("Payroll Screen ID is null or invalid.");
              }
            }
          case AppRoutes.tripDetailsScreen:
            if (tripDetailsScreenId != null && tripDetailsScreenId.isNotEmpty) {
              LoggerService.log(
                  "Navigating to trip details screen with ID: $tripDetailsScreenId");
              LocalStorageKeyStrings.appNavKey.currentContext
                  ?.push("${AppRoutes.tripDetailsScreen}/$tripDetailsScreenId");
            } else {
              if (kDebugMode) {
                LoggerService.log("Trip Details Screen ID is null or invalid.");
              }
            }
          case AppRoutes.checkoutDetailsScreen:
            if (checkoutDetailsScreenId != null &&
                checkoutDetailsScreenId.isNotEmpty) {
              LoggerService.log(
                  "Navigating to checkout details screen with ID: $checkoutDetailsScreenId");
              LocalStorageKeyStrings.appNavKey.currentContext?.push(
                  "${AppRoutes.checkoutDetailsScreen}/$checkoutDetailsScreenId");
            } else {
              if (kDebugMode) {
                LoggerService.log(
                    "Checkout Details Screen ID is null or invalid.");
              }
            }
          case AppRoutes.assetRequestDetailsScreen:
            if (assetRequestDetailsScreenId != null &&
                assetRequestDetailsScreenId.isNotEmpty) {
              LoggerService.log(
                  "Navigating to asset request details screen with ID: $assetRequestDetailsScreenId");
              LocalStorageKeyStrings.appNavKey.currentContext?.push(
                  "${AppRoutes.assetRequestDetailsScreen}/$assetRequestDetailsScreenId");
            } else {
              if (kDebugMode) {
                LoggerService.log(
                    "Asset Request Details Screen ID is null or invalid.");
              }
            }
          case AppRoutes.assetRequestDetailWithTabsScreen:
            if (assetRequestDetailWithTabsScreenId != null &&
                assetRequestDetailWithTabsScreenId.isNotEmpty) {
              LoggerService.log(
                  "Navigating to asset request detail with tabs screen with ID: $assetRequestDetailWithTabsScreenId");
              LocalStorageKeyStrings.appNavKey.currentContext?.push(
                  "${AppRoutes.assetRequestDetailWithTabsScreen}/$assetRequestDetailWithTabsScreenId");
            } else {
              if (kDebugMode) {
                LoggerService.log(
                    "Asset Request Detail With Tabs Screen ID is null or invalid.");
              }
            }
          case AppRoutes.hostelAttendanceScreen:
            if (hostelAttendanceScreenId != null &&
                hostelAttendanceScreenId.isNotEmpty) {
              LoggerService.log(
                  "Navigating to hostel attendance screen with ID: $hostelAttendanceScreenId");
              LocalStorageKeyStrings.appNavKey.currentContext?.push(
                  "${AppRoutes.hostelAttendanceScreen}/$hostelAttendanceScreenId");
            } else {
              if (kDebugMode) {
                LoggerService.log(
                    "Hostel Attendance Screen ID is null or invalid.");
              }
            }
          case AppRoutes.notificationScreen:
            if (notificationScreenId != null &&
                notificationScreenId.isNotEmpty) {
              LoggerService.log(
                  "Navigating to notification screen with ID: $notificationScreenId");
              LocalStorageKeyStrings.appNavKey.currentContext?.push(
                  "${AppRoutes.notificationScreen}/$notificationScreenId");
            } else {
              if (kDebugMode) {
                LoggerService.log("Notification Screen ID is null or invalid.");
              }
            }
          case AppRoutes.scannerScreen:
            if (scannerScreenId != null && scannerScreenId.isNotEmpty) {
              LoggerService.log(
                  "Navigating to scanner screen with ID: $scannerScreenId");
              LocalStorageKeyStrings.appNavKey.currentContext
                  ?.push("${AppRoutes.scannerScreen}/$scannerScreenId");
            } else {
              if (kDebugMode) {
                LoggerService.log("Scanner Screen ID is null or invalid.");
              }
            }
          case AppRoutes.scnnerDataShowScreen:
            if (scannerDataShowScreenId != null &&
                scannerDataShowScreenId.isNotEmpty) {
              LoggerService.log(
                  "Navigating to scanner data show screen with ID: $scannerDataShowScreenId");
              LocalStorageKeyStrings.appNavKey.currentContext?.push(
                  "${AppRoutes.scnnerDataShowScreen}/$scannerDataShowScreenId");
            } else {
              if (kDebugMode) {
                LoggerService.log(
                    "Scanner Data Show Screen ID is null or invalid.");
              }
            }

          case AppRoutes.splash:
            if (splashId != null && splashId.isNotEmpty) {
              LoggerService.log(
                  "Navigating to splash screen with ID: $splashId");
              LocalStorageKeyStrings.appNavKey.currentContext
                  ?.push("${AppRoutes.splash}/$splashId");
            } else {
              if (kDebugMode) {
                LoggerService.log("Splash Screen ID is null or invalid.");
              }
            }
             case AppRoutes.hostelAttendanceDetailScreen:
            if (hostelAttendanceDetailScreenId != null &&
                hostelAttendanceDetailScreenId.isNotEmpty) {
              LoggerService.log(
                  "Navigating to hostel attendance detail screen with ID: $hostelAttendanceDetailScreenId");
              LocalStorageKeyStrings.appNavKey.currentContext
                  ?.push("${AppRoutes.hostelAttendanceDetailScreen}/$hostelAttendanceDetailScreenId");
            } else {
              if (kDebugMode) {
                LoggerService.log("Hostel Attendance Detail Screen ID is null or invalid.");
              }
            }

          default:
            LocalStorageKeyStrings.appNavKey.currentContext
                ?.push(AppRoutes.defaultLocation);
            break;
        }
      } else {
        if (kDebugMode) {
          LoggerService.log("Title is null. Unable to navigate properly.");
        }
      }
    });
  }
}


