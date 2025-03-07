import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:get/get.dart';

class SplashController extends GetxController {
  void navigateToOnboarding(BuildContext context) {
    SchedulerBinding.instance.addPostFrameCallback((_) {
      // Future.delayed(const Duration(milliseconds: 1000), () {
      //   context.go(AppRouter.signinscreen);
      // });
    });
  }
}
