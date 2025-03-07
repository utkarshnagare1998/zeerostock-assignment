import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../utils/constants/app_colors.dart';
import '../controllers/splash_controller.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final SplashController splashController = Get.put(SplashController());
    splashController.navigateToOnboarding(context);

    return const Scaffold(
      backgroundColor: AppColors.parentBgColor,
      body: Center(
        child: Text("Welcome to OfficeBook"),
      )
    );
  }
}
