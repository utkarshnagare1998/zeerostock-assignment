import 'dart:async';

import 'package:get/get.dart';

class LeaveRequestController extends GetxController {
  // widget rebuild key
  final String leaveRequestShimmerKey = 'leaveRequestShimmerKey';

  bool isLoading = true;

  @override
  void onInit() {
    super.onInit();
    Timer(const Duration(seconds: 2), () {
      isLoading = false;
      update([leaveRequestShimmerKey]);
    });
  }
}
