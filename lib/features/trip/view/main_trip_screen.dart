// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:go_router/go_router.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/navigation/app_routes.dart';
import '../controller/current_trip_controller.dart';
import '../controller/trip_controller.dart';

class TripMainScreen extends StatefulWidget {
  const TripMainScreen({super.key});

  @override
  State<TripMainScreen> createState() => _TripMainScreenState();
}

class _TripMainScreenState extends State<TripMainScreen> {
  bool _hasNavigated = false;

  @override
  void dispose() {
    Get.delete<TripController>();
    Get.delete<CurrentTripController>();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GetBuilder<TripController>(
        id: TripController().updateMainUiLayoutWidgetKey,
        builder: (controller) {
          final tripId = GetStorage().read(LocalStorageKeyStrings.tripsId.toString());

          if (!_hasNavigated) {
            _hasNavigated = true;
            Future.delayed(Duration.zero, () {
              final context = LocalStorageKeyStrings.appNavKey.currentContext!;
              if (tripId != null && tripId.toString().isNotEmpty) {
                context.push(AppRoutes.currentTripScreen);
              } else {
                context.push(AppRoutes.recentTripScreen);
              }
            });
          }

          return const Center(
            child: CircularProgressIndicator(color: AppColors.parentBgColor),
          );
        },
      ),
    );
  }
}
