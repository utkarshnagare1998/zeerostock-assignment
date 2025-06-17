// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/features/trip/view/current_trip_screen.dart';
import 'package:office_book_app/features/trip/view/recent_trip_screen.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/logger_service.dart';
import '../controller/current_trip_controller.dart';
import '../controller/trip_controller.dart';

class TripMainScreen extends StatefulWidget {
  const TripMainScreen({super.key});

  @override
  State<TripMainScreen> createState() => _TripMainScreenState();
}

class _TripMainScreenState extends State<TripMainScreen> {
  late TripController tripController;

  @override
  void initState() {
    super.initState();

    // Initialize TripController with lazyPut if not already registered
    if (!Get.isRegistered<TripController>()) {
      Get.lazyPut<TripController>(() => TripController(), fenix: true);
    }
    tripController = Get.find<TripController>();

    LoggerService.log("TripMainScreen initialized");
  }

  void _initializeCurrentTripController() {
    if (!Get.isRegistered<CurrentTripController>()) {
      Get.lazyPut<CurrentTripController>(
        () => CurrentTripController(),
        fenix: true, // Allows recreation if deleted and needed again
      );
      LoggerService.log("CurrentTripController lazy initialized");
    }
  }

  void _cleanupCurrentTripController() {
    if (Get.isRegistered<CurrentTripController>()) {
      Get.delete<CurrentTripController>();
      LoggerService.log("CurrentTripController cleaned up");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: GetBuilder<TripController>(
        id: tripController.updateMainUiLayoutWidgetKey,
        builder: (controller) {
          final tripId =
              GetStorage().read(LocalStorageKeyStrings.tripsId.toString());
          final hasActiveTrip =
              tripId != null && tripId.isNotEmpty && tripId != 'null';

          LoggerService.log(
              "TripMainScreen rebuilding - TripID: $tripId, HasActiveTrip: $hasActiveTrip");

          if (hasActiveTrip) {
            // Lazy initialize CurrentTripController for active trip
            _initializeCurrentTripController();

            // Show CurrentTripScreen directly
            return const CurrentTripScreen();
          } else {
            // Clean up CurrentTripController when no active trip
            _cleanupCurrentTripController();

            // Show RecentTripScreen directly
            return const RecentTripScreen();
          }
        },
      ),
    );
  }

  @override
  void dispose() {
    LoggerService.log("TripMainScreen disposed");
    Get.delete<TripController>();
    Get.delete<CurrentTripController>();
    // Don't delete TripController here as it might be used elsewhere
    // Controllers will be cleaned up by GetX when no longer needed
    super.dispose();
  }
}
