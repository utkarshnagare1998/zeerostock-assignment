import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:go_router/go_router.dart';
import 'package:office_book_app/features/bottom_nav_bar/permission_denied_screen.dart';
import 'package:office_book_app/features/certificates/view/certificate_screen.dart';
import 'package:office_book_app/features/fees/controller/fees_payment_history_controller.dart';
import 'package:office_book_app/features/fees/view/fees_details_screen.dart';
import 'package:office_book_app/features/fees/view/fees_payment_history_screen.dart';
import 'package:office_book_app/features/hostel/getpass/controller/gatepass_request_controller.dart';
import 'package:office_book_app/features/hostel/getpass/view/create_gatepass_screen.dart';
import 'package:office_book_app/features/hostel/getpass/view/gate_pass_request_screen.dart';
import 'package:office_book_app/features/library/controller/library_controller.dart';
import 'package:office_book_app/features/library/view/library_screen.dart';
import 'package:office_book_app/features/login/view/login_fields.dart';
import 'package:office_book_app/features/trip/controller/current_trip_controller.dart';
import 'package:office_book_app/features/trip/view/current_trip_screen.dart';
import 'package:office_book_app/features/trip/view/recent_trip_screen.dart';

import '../../features/bottom_nav_bar/bottom_nav_bar.dart';
import '../../features/bottom_nav_bar/bottom_nav_bar_controller.dart';
import '../../features/certificates/controller/certificate_controller.dart';
import '../../features/dashboard/controller/attendance_regularization_controller.dart';
import '../../features/dashboard/controller/calendar_controller.dart';
import '../../features/dashboard/controller/dashboard_controller.dart';
import '../../features/dashboard/view/dashboard_screen.dart';
import '../../features/fees/controller/fees_details_controller.dart';
import '../../features/fees/view/fees_components_screen.dart';
import '../../features/fees/widgets/fees_components_screen.dart';
import '../../features/first/view/first_screen.dart';
import '../../features/group/controller/group_controller.dart';
import '../../features/group/view/group_screen.dart';
import '../../features/hostel/getpass/controller/getpass_controller.dart';
import '../../features/hostel/getpass/view/gatepass_screen.dart';
import '../../features/leave/controller/leave_controller.dart';
import '../../features/leave/view/leave_screen.dart';
import '../../features/leave/widget/apply_leave_widget.dart';
import '../../features/leave_request/controller/leave_request_controller.dart';
import '../../features/leave_request/view/leave_request_screen.dart';
import '../../features/library/model/book_model.dart';
import '../../features/library/view/book_details_screen.dart';
import '../../features/login/controller/login_controller.dart';
import '../../features/login/view/login_screen.dart';
import '../../features/notifications/screen/notification_screen.dart';
import '../../features/profile/controller/profile_controller.dart';
import '../../features/profile/view/delete_account_screen.dart';
import '../../features/profile/view/edit_profile_screen.dart';
import '../../features/profile/view/profile_screen.dart';
import '../../features/regulation_request/controller/regulation_controller.dart';
import '../../features/regulation_request/view/regulation_request_screen.dart';
import '../../features/scanner/controller/scanner_controller.dart';
import '../../features/scanner/view/scanner_data_show_screen.dart';
import '../../features/scanner/view/scanner_screen.dart';
import '../../features/splash/controllers/splash_controller.dart';
import '../../features/splash/view/splash_screen.dart';
import '../../features/task/controller/task_controller.dart';
import '../../features/task/controller/task_create_controller.dart';
import '../../features/task/view/task_create_screen.dart';
import '../../features/task/view/task_screen.dart';
import '../../features/task/widget/view_task_widget.dart';
import '../../features/trip/controller/trip_controller.dart';
import '../../features/trip/view/main_trip_screen.dart';
import '../../features/visitor/controller/image_upload_controller.dart';
import '../../features/visitor/controller/new_visitor_controller.dart';
import '../../features/visitor/controller/visitor_controller.dart';
import '../../features/visitor/view/new_visitor_screen.dart';
import '../../features/visitor/view/visitor_approval_screen.dart';
import '../../features/visitor/view/visitor_screen.dart';
import '../constants/local_storage_key_strings.dart';

class AppRouter {
  static const String defaultLocation = "/";
  static const String splash = '/splash';
  static const String login = '/login';
  static const String loginFields = '/login-fields';
  static const String firstScreen = '/first';
  static const String bottomBar = '/bottom-bar';
  static const String group = '/group-screen';
  static const String dashboardScreen = '/dashboard-screen';
  static const String leave = '/leave-screen';
  static const String taskScreen = '/task-screen';
  static const String visitorScreen = '/visitor-screen';
  static const String scannerScreen = '/scanner-screen';
  static const String scnnerDataShowScreen = '/scanner-data-show';
  static const String leaveApplyScreen = '/leave-apply-screen';
  static const String regularizationRequestScreen =
      '/regularization-request-screen';
  static const String visitorAddScreen = '/visitor-add-screen';
  static const String leaveRequest = '/leave-request';
  static const String profileScreen = '/profile-screen';
  static const String visiterApprovelScreen = "/visitor-approvel-screen";
  static const String viewTaskScreen = "/view-task-screen";
  static const String feesDetailsScreen = "/fees-details-screen";
  static const String notificationScreen = "/notification-screen";
  static const String taskCreateScreen = "/task-create-screen";
  static const String editProfileScreen = '/edit-profile';
  static const String feesDetailsComponentsScreen =
      '/fees-details-components-screen';
  static const String certificateScreen = '/certificate-screen';
  static const String feesComponentsScreen = '/fees-components-screen';
  static const String feesPaymentScreen = '/fees-payment-screen';
  static const String accountDeleteScreen = '/account-delete-screen';
  static const String libraryScreen = '/libarary-screen';
  static const String gatePassScreen = '/gatepass-screen';
  static const String crateGatePassScreen = '/create-gatepass';
  static const String gatepassRequestScreen = '/gatepass-reaquest-screen';
  static const String permissioinDeniedScreen = '/permission-denied-screen';
  static const String currentTripScreen = '/current-screen';
  static const String recentTripScreen = '/recent-trip-screen';
  static const String tripMainScreen = '/trip-main-screen';

  // Define routes
  static final GoRouter router = GoRouter(
    navigatorKey: LocalStorageKeyStrings.appNavKey,
    initialLocation: defaultLocation,
    routes: [
      GoRoute(
        path: defaultLocation,
        builder: (context, state) {
          ///If logged in and not onboarded
          bool isLogin =
              GetStorage().read(LocalStorageKeyStrings.isLogin) ?? false;
          if (isLogin) {
            Get.put<BottomNavBarController>(BottomNavBarController(),
                permanent: true);
            // Get.put<ImageUploadController>(ImageUploadController(),
            //     permanent: true);
            Get.lazyPut<DashboardController>(
              () => DashboardController(),
            );
            Get.lazyPut<AttendanceRegularizationController>(
              () => AttendanceRegularizationController(),
            );
            Get.lazyPut<CalendarController>(
              () => CalendarController(),
            );
            return const DashboardScreen();
          } else {
            Get.lazyPut<SplashController>(
              () => SplashController(),
            );
            return const SplashScreen();
          }
        },
      ),
      GoRoute(
        path: bottomBar,
        pageBuilder: (context, state) {
          Get.put<BottomNavBarController>(BottomNavBarController(),
              permanent: true);
          return hcCustomTransitionPage(const BottomNavBar());
        },
      ),
      GoRoute(
        path: feesDetailsScreen,
        pageBuilder: (context, state) {
          Get.lazyPut<FeesDetailsController>(
            () => FeesDetailsController(),
          );
          return hcCustomTransitionPage(const FeesDetailsScreen());
        },
      ),
      GoRoute(
        path: feesPaymentScreen,
        pageBuilder: (context, state) {
          Get.lazyPut<FeesPaymentHistoryController>(
            () => FeesPaymentHistoryController(),
          );
          return hcCustomTransitionPage(const FeesPaymentHistoryScreen());
        },
      ),
      GoRoute(
        path: certificateScreen,
        pageBuilder: (context, state) {
          Get.lazyPut<CertificatesController>(
            () => CertificatesController(),
          );

          return hcCustomTransitionPage(CertificateScreen());
        },
      ),
      GoRoute(
        path: login,
        pageBuilder: (context, state) {
          Get.lazyPut<LoginController>(
            () => LoginController(),
          );
          return hcCustomTransitionPage(const LoginScreen());
        },
      ),
      GoRoute(
        path: loginFields,
        pageBuilder: (context, state) {
          Get.lazyPut<LoginController>(
            () => LoginController(),
          );
          return hcCustomTransitionPage(const LoginFields());
        },
      ),
      GoRoute(
        path: group,
        pageBuilder: (context, state) {
          Get.lazyPut<GroupController>(
            () => GroupController(),
          );
          return hcCustomTransitionPage(const GroupScreen());
        },
      ),
      GoRoute(
        path: dashboardScreen,
        pageBuilder: (context, state) {
          Get.put<BottomNavBarController>(BottomNavBarController(),
              permanent: true);
          Get.lazyPut<ImageUploadController>(
            () => ImageUploadController(),
          );
          Get.lazyPut<DashboardController>(
            () => DashboardController(),
          );
          Get.lazyPut<AttendanceRegularizationController>(
            () => AttendanceRegularizationController(),
          );
          Get.lazyPut<CalendarController>(
            () => CalendarController(),
          );
          Get.lazyPut<ImageUploadController>(() => ImageUploadController());
          return hcCustomTransitionPage(const DashboardScreen());
        },
      ),
      GoRoute(
        path: leave,
        pageBuilder: (context, state) {
          Get.lazyPut<LeaveController>(
            () => LeaveController(),
          );
          return hcCustomTransitionPage(const LeaveScreen());
        },
      ),
      GoRoute(
        path: "${editProfileScreen}/:id",
        pageBuilder: (context, state) {
          Get.lazyPut<ProfileController>(
            () => ProfileController(),
          );
          Get.lazyPut<ImageUploadController>(
            () => ImageUploadController(),
          );
          return hcCustomTransitionPage(
              EditProfileScreen(uuid: state.pathParameters['id']!));
        },
      ),
      GoRoute(
        path: leaveRequest,
        pageBuilder: (context, state) {
          Get.lazyPut<LeaveRequestController>(
            () => LeaveRequestController(),
          );
          return hcCustomTransitionPage(const LeaveRequest());
        },
      ),
      GoRoute(
        path: libraryScreen,
        pageBuilder: (context, state) {
          Get.lazyPut<LibraryController>(
            () => LibraryController(),
          );
          return hcCustomTransitionPage(const LibraryScreen());
        },
      ),
      GoRoute(
        path: '/book-details',
        pageBuilder: (context, state) {
          final book = state.extra as Book;
          return hcCustomTransitionPage(BookDetailsScreen());
        },
      ),
      GoRoute(
        path: profileScreen,
        pageBuilder: (context, state) {
          Get.lazyPut<ProfileController>(() => ProfileController());
          Get.lazyPut<ImageUploadController>(
            () => ImageUploadController(),
          );
          return hcCustomTransitionPage(const ProfileScreen());
        },
      ),
      GoRoute(
        path: "${visiterApprovelScreen}/:id",
        pageBuilder: (context, state) {
          Get.lazyPut<VisitorController>(() => VisitorController());
          return hcCustomTransitionPage(VisitorApprovalScreen(
            visitorId: state.pathParameters['id']!,
          ));
        },
      ),
      GoRoute(
        path: leaveApplyScreen,
        pageBuilder: (context, state) {
          return hcCustomTransitionPage(const ApplyLeaveWidget());
        },
      ),
      GoRoute(
        path: AppRouter.feesDetailsComponentsScreen,
        pageBuilder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;

          final String templateId = extra?['templateId'];
          final String? templateName = extra?['templateName'];

          return hcCustomTransitionPage(
            FeeComponentsWidget(
              templateId: templateId,
              templateName: templateName,
            ),
          );
        },
      ),
      GoRoute(
        path: AppRouter.feesComponentsScreen,
        pageBuilder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          final templateId = extra?['templateId'] ?? "";
          final templateName = extra?['templateName'] ?? "Unknown Template";

          return hcCustomTransitionPage(
            FeeComponentsScreen(
              templateId: templateId,
              templateName: templateName,
            ),
          );
        },
      ),
      GoRoute(
        path: taskScreen,
        pageBuilder: (context, state) {
          Get.lazyPut<TaskController>(
            () => TaskController(),
          );
          return hcCustomTransitionPage(const TaskScreen());
        },
      ),
      GoRoute(
        path: recentTripScreen,
        pageBuilder: (context, state) {
          Get.lazyPut<TripController>(
            () => TripController(),
          );
          return hcCustomTransitionPage(const RecentTripScreen());
        },
      ),
      GoRoute(
        path: taskCreateScreen,
        pageBuilder: (context, state) {
          Get.lazyPut<TaskCreateController>(
            () => TaskCreateController(),
          );
          Get.lazyPut<CalendarController>(() => CalendarController());
          return hcCustomTransitionPage(const TaskCreateScreen());
        },
      ),
      GoRoute(
        path: currentTripScreen,
        pageBuilder: (context, state) {
          Get.lazyPut<TripController>(
            () => TripController(),
          );
          Get.lazyPut<CurrentTripController>(
            () => CurrentTripController(),
          );
          return hcCustomTransitionPage(const CurrentTripScreen());
        },
      ),
      GoRoute(
        path: tripMainScreen,
        pageBuilder: (context, state) {
          Get.lazyPut<TripController>(
            () => TripController(),
          );
          return hcCustomTransitionPage(const TripMainScreen());
        },
      ),
      GoRoute(
        path: visitorScreen,
        pageBuilder: (context, state) {
          Get.lazyPut<VisitorController>(
            () => VisitorController(),
          );
          return hcCustomTransitionPage(const VisitorScreen());
        },
      ),
      GoRoute(
        path: scnnerDataShowScreen,
        name: AppRouter.scnnerDataShowScreen,
        pageBuilder: (context, state) {
          final Map<String, dynamic> imageData =
              state.extra as Map<String, dynamic>;
          return hcCustomTransitionPage(
            ScannerDataShowScreen(imageData: imageData),
          );
        },
      ),
      GoRoute(
        path: scannerScreen,
        pageBuilder: (context, state) {
          Get.lazyPut<ScannerController>(
            () => ScannerController(),
          );
          return hcCustomTransitionPage(const ScannerScreen());
        },
      ),
      GoRoute(
        path: regularizationRequestScreen,
        pageBuilder: (context, state) {
          Get.lazyPut<RegulationController>(() => RegulationController());
          return hcCustomTransitionPage(
            const RegulationRequestScreen(),
          );
        },
      ),
      GoRoute(
        path: visitorAddScreen,
        pageBuilder: (context, state) {
          Get.lazyPut<NewVisitorController>(() => NewVisitorController());
          Get.lazyPut<ImageUploadController>(() => ImageUploadController());
          return hcCustomTransitionPage(
            const NewVisitorScreen(),
          );
        },
      ),
      GoRoute(
          path: splash,
          pageBuilder: (context, state) {
            Get.lazyPut<SplashController>(
              () => SplashController(),
            );
            return hcCustomTransitionPage(const SplashScreen());
          }),
      GoRoute(
        path: firstScreen,
        pageBuilder: (context, state) =>
            hcCustomTransitionPage(const FirstScreen()),
      ),
      GoRoute(
        path: viewTaskScreen,
        pageBuilder: (context, state) =>
            hcCustomTransitionPage(const ViewTaskWidget()),
      ),
      GoRoute(
        path: notificationScreen,
        pageBuilder: (context, state) =>
            hcCustomTransitionPage(const NotificationScreen()),
      ),
      GoRoute(
        path: accountDeleteScreen,
        pageBuilder: (context, state) =>
            hcCustomTransitionPage(DeleteAccountScreen()),
      ),

      // hostel model
      GoRoute(
          path: gatePassScreen,
          pageBuilder: (context, state) {
            Get.lazyPut<GatepassController>(() => GatepassController());
            return hcCustomTransitionPage(GatepassScreen());
          }),
      GoRoute(
          path: crateGatePassScreen,
          pageBuilder: (context, state) {
            Get.lazyPut<GatepassController>(() => GatepassController());
            return hcCustomTransitionPage(CreateGatepassScreen());
          }),
      GoRoute(
          path: gatepassRequestScreen,
          pageBuilder: (context, state) {
            Get.lazyPut<GatepassRequestController>(
                () => GatepassRequestController());
            return hcCustomTransitionPage(GatePassRequestScreen());
          }),
      GoRoute(
        path: permissioinDeniedScreen,
        name: 'noPermissionScreen',
        builder: (context, state) => NoPermissionScreen(
          title: 'Access Restricted',
          message:
              'You have limited access to this application. Your current permissions only allow basic functionality.',
          featureName: 'Application Features',
          icon: Icons.security,
          onBackPressed: () => defaultLocation,
        ),
      ),
    ],
  );
}

CustomTransitionPage<dynamic> hcCustomTransitionPage(Widget widget) {
  return CustomTransitionPage(
    child: widget,
    transitionDuration: const Duration(milliseconds: 300),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(opacity: animation, child: child);
    },
  );
}
