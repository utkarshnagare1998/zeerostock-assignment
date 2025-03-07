import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/navigation/route_manager.dart';
import 'package:go_router/go_router.dart';

class LoginController extends GetxController {
  // widget rebuild key
final String phoneValidationKey="phoneValidation";

  final TextEditingController phoneNumberEditingController =
      TextEditingController();
  final TextEditingController passwordTextEditingController =
      TextEditingController();

  var isPhoneValid = false;
  var autovalidateMode=false;
  var autovalidateModeOtp=false;


  void validatePhoneNumber() {
    isPhoneValid = true;
    update([phoneValidationKey]);
  }

  void submitForm() {
    if (isPhoneValid && passwordTextEditingController.text.isNotEmpty) {
      debugPrint("Phone Number: ${phoneNumberEditingController.text}");
      debugPrint("Password: ${passwordTextEditingController.text}");
      LocalStorageKeyStrings.appNavKey.currentContext?.go(AppRouter.group);
    } else {
      debugPrint("Please enter valid details.");
    }
  }
}
