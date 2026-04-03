// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import '../../bottom_nav_bar/bottom_nav_bar_controller.dart';
import '../../../utils/navigation/app_routes.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import 'package:get_storage/get_storage.dart';

class SplashController extends GetxController {
  void navigateToOnboarding(BuildContext context) {
    SchedulerBinding.instance.addPostFrameCallback((_) async {
      bool isForceUpdate = false;
      // Perform app version check
      try {
        if (Get.isRegistered<BottomNavBarController>()) {
          final bottomCtrl = Get.find<BottomNavBarController>();
          isForceUpdate = await bottomCtrl.fetchAppVersion(context);
        }
      } catch (e) {
        LoggerService.log("Error in splash version check: $e");
      }

      // If force update is required, don't navigate further
      if (isForceUpdate) return;

      Future.delayed(const Duration(milliseconds: 1000), () {
        final isLogin = GetStorage().read(LocalStorageKeyStrings.isLogin) ?? false;
        final accessToken = GetStorage().read(LocalStorageKeyStrings.accessToken);
        
        if (isLogin) {
          context.go(AppRoutes.dashboardScreen);
        } else if (accessToken != null && accessToken.toString().isNotEmpty) {
          context.go(AppRoutes.group);
        } else {
          context.go(AppRoutes.firstScreen);
        }
      });
    });
  }
}
