import 'dart:async';
import 'package:get/get.dart';

class GroupController extends GetxController {
  static const String grupShimmerKey = 'calendarShimmerKey';  

  bool isLoading = true;

  @override
  void onInit() {
    super.onInit();
    Timer(const Duration(seconds: 3), () {
      isLoading = false;
      update([grupShimmerKey]); 
    });
  }
}
