import 'package:get/get.dart';

import '../../../utils/constants/local_storage_key_strings.dart';
import 'package:go_router/go_router.dart';

class ScannerController extends GetxController {
  void backScreenFunction() {
    Future.delayed(const Duration(seconds: 5), () {
      LocalStorageKeyStrings.appNavKey.currentContext?.pop();
    });
  }
}
