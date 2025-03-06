import 'package:flutter/material.dart';
import 'package:get/get.dart';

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
      print("Phone Number: ${phoneNumberEditingController.text}");
      print("Password: ${passwordTextEditingController.text}");
    } else {
      print("Please enter valid details.");
    }
  }
}
