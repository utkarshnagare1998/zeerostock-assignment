import 'dart:async';

import 'package:get/state_manager.dart';

class RegulationController  extends GetxController{
    // widget rebuild key
  final regulationRequestShimmerKey = 'leaveRequestShimmerKey';
  
  bool isLoading = true;

  @override
  void onInit() {
    super.onInit();
    Timer(const Duration(seconds: 2), () {
      isLoading = false;
      update([regulationRequestShimmerKey]);
    });
  }

}