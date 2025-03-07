import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:office_book_app/features/dashboard/controller/dashboard_controller.dart';
import 'package:office_book_app/features/dashboard/view/dashboard_screen.dart';
import 'package:office_book_app/features/first/view/first_screen.dart';
import 'package:office_book_app/features/group/controller/group_controller.dart';
import 'package:office_book_app/features/group/view/group_screen.dart';
import 'package:office_book_app/features/leave/controller/leave_controller.dart';
import 'package:office_book_app/features/leave/view/leave_screen.dart';
import 'package:office_book_app/features/login/controller/login_controller.dart';
import 'package:office_book_app/features/login/view/login_screen.dart';
import 'package:office_book_app/features/task/controller/task_controller.dart';
import 'package:office_book_app/features/task/view/task_screen.dart';
import 'package:office_book_app/features/task_view/controller/taskViewController.dart';
import 'package:office_book_app/features/task_view/view/taskView_screen.dart';
import 'package:office_book_app/features/visitor/controller/visitor_controller.dart';
import 'package:office_book_app/features/visitor/view/visitor_screen.dart';

import '../../features/bottom_nav_bar/bottom_nav_bar.dart';
import '../../features/bottom_nav_bar/bottom_nav_bar_controller.dart';
import '../../features/splash/view/splash_screen.dart';
import '../constants/local_storage_key_strings.dart';

class AppRouter {
  static const String defaultLocation = "/";
  static const String splash = '/splash';
  static const String login = '/login';
  static const String firstScreen = '/first';
  static const String bottomBar = '/bottom-bar';
  static const String group = '/group-screen';
  static const String dashboardScreen = '/dashboard-screen';
  static const String leave = '/leave-screen';
  static const String taskScreen = '/task-screen';
  static const String visitorScreen = '/visitor-screen';
  static const String taskview = '/taskview-screen';
  // Define routes
  static final GoRouter router = GoRouter(
    navigatorKey: LocalStorageKeyStrings.appNavKey,
    initialLocation: splash,
    routes: [
      
      GoRoute(
        path: taskview,
        builder: (context, state) {
          Get.put<Taskviewcontroller>(Taskviewcontroller(),
              permanent: true);
          return const TaskviewScreen();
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
        path: login,
        pageBuilder: (context, state) {
          Get.lazyPut<LoginController>(
            () => LoginController(),
          );
          return hcCustomTransitionPage(const LoginScreen());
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
          Get.lazyPut<DashboardController>(
            () => DashboardController(),
          );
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
        path: taskScreen,
        pageBuilder: (context, state) {
          Get.lazyPut<TaskController>(
            () => TaskController(),
          );
          return hcCustomTransitionPage(const TaskScreen());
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
        path: splash,
        pageBuilder: (context, state) =>
            hcCustomTransitionPage(const SplashScreen()),
      ),
      GoRoute(
        path: firstScreen,
        pageBuilder: (context, state) =>
            hcCustomTransitionPage(const FirstScreen()),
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
