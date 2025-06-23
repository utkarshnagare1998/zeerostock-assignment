// controller/fee_card_controller.dart

import 'package:get/get.dart';

class FeeCardController extends GetxController {
  var isExpanded = false.obs;

  void toggleExpanded() {
    isExpanded.value = !isExpanded.value;
  }
}
