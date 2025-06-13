import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/navigation/route_manager.dart';
import 'package:go_router/go_router.dart';

import '../../../utils/constants/local_storage_key_strings.dart';

class TripMainScreen extends StatefulWidget {
  const TripMainScreen({Key? key}) : super(key: key);

  @override
  State<TripMainScreen> createState() => _TripMainScreenState();
}

class _TripMainScreenState extends State<TripMainScreen> {
  @override
  void initState() {
    super.initState();
    _checkTripStatusAndRedirect();
  }

  void _checkTripStatusAndRedirect() {
    Future.delayed(Duration.zero, () {
      final tripId =
          GetStorage().read(LocalStorageKeyStrings.tripsId.toString());

      if (tripId != null && tripId.toString().isNotEmpty) {
        LocalStorageKeyStrings.appNavKey.currentContext!
            .push(AppRouter.currentTripScreen);
      } else {
        LocalStorageKeyStrings.appNavKey.currentContext!
            .push(AppRouter.recentTripScreen);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator(color: AppColors.parentBgColor,)),
    );
  }
}
